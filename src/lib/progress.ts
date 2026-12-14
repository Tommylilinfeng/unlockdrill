import type { Question } from './questions';
import { currentAccount, supabase } from './account';

/**
 * On-device practice history for the profile preview: answers, optional mistake tags, diagnostic results.
 * Kept in localStorage; when signed in it is also synced to the user's row in public.user_progress.
 */

/**
 * Accounts, the profile, the diagnostic and mistake tags are on wherever sign-in can work: any build with
 * Supabase configured (production gets the keys from the deploy workflow), plus local dev for layout work.
 */
export const ACCOUNTS = import.meta.env.DEV || Boolean(import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_ANON_KEY);

export type MistakeTag = 'careless' | 'concept' | 'time';
export const MISTAKE_TAGS: { key: MistakeTag; label: string }[] = [
  { key: 'careless', label: 'Careless' },
  { key: 'concept', label: 'Concept' },
  { key: 'time', label: 'Time' },
];

export interface AnswerRecord {
  questionId: string;
  section: string;
  topic: string;
  correct: boolean;
  at: number;
  source: 'practice' | 'diagnostic';
  tag?: MistakeTag;
}

export interface DiagnosticResult { at: number; total: number; correct: number; missedTopics: string[] }

export interface Progress { answers: AnswerRecord[]; diagnostic: DiagnosticResult | null; referral: string | null }

const BASE_KEY = 'unlockdrill.progress.v1';
/** Each preview account gets its own history; signed out uses the guest one. */
const keyFor = (email: string | null) => email ? `${BASE_KEY}:${email}` : BASE_KEY;
const key = () => keyFor(currentAccount()?.email ?? null);
const EMPTY: Progress = { answers: [], diagnostic: null, referral: null };
const WEEK = 7 * 24 * 60 * 60 * 1000;

export function loadProgress(): Progress {
  try {
    const raw = localStorage.getItem(key());
    return raw ? { ...EMPTY, ...(JSON.parse(raw) as Partial<Progress>) } : { ...EMPTY };
  } catch { return { ...EMPTY }; }
}

export function saveProgress(p: Progress): void {
  try { localStorage.setItem(key(), JSON.stringify(p)); } catch { /* private mode: run stateless */ }
  schedulePush();
}

let pushTimer: number | undefined;
function schedulePush(): void {
  const owner = currentAccount()?.id;
  if (!owner) return;
  window.clearTimeout(pushTimer);
  pushTimer = window.setTimeout(() => {
    if (currentAccount()?.id === owner) void pushProgress();
  }, 600);
}

async function pushProgress(): Promise<void> {
  await mergeAccountData(loadProgress() as unknown as Record<string, unknown>);
}

let writes: Promise<unknown> = Promise.resolve();

/**
 * Merges top-level keys into the account's `data` row. The website writes its Progress keys and the
 * iPhone app writes `native`, so each read-merge-write keeps the other's keys. Writes run one at a time.
 */
export function mergeAccountData(patch: Record<string, unknown>): Promise<boolean> {
  const a = currentAccount();
  const run = writes.then(async () => {
    const sb = supabase();
    if (!a || !sb || currentAccount()?.id !== a.id) return false;
    const { data, error } = await sb.from('user_progress').select('data').eq('user_id', a.id).maybeSingle();
    if (error || currentAccount()?.id !== a.id) return false;
    const merged = { ...((data?.data ?? {}) as Record<string, unknown>), ...patch };
    const saved = await sb.from('user_progress').upsert({ user_id: a.id, name: a.name || null, data: merged, updated_at: new Date().toISOString() });
    return !saved.error;
  });
  writes = run.catch(() => false);
  return run;
}

/** Reads one top-level key from the account's `data` row, or null when signed out or missing. */
/** Throws when the read fails, so callers never mistake "couldn't read" for "nothing saved" and overwrite it. */
export async function readAccountData(key: string): Promise<unknown> {
  const a = currentAccount();
  const sb = supabase();
  if (!a || !sb) throw new Error('Not signed in.');
  const { data, error } = await sb.from('user_progress').select('data').eq('user_id', a.id).maybeSingle();
  if (error) throw error;
  if (currentAccount()?.id !== a.id) throw new Error('The account changed during the read.');
  return ((data?.data ?? {}) as Record<string, unknown>)[key] ?? null;
}

/** Merges the account's saved progress into this device and pushes the result back. Safe to call on every profile visit. */
export async function syncProgress(): Promise<void> {
  const a = currentAccount();
  const sb = supabase();
  if (!a || !sb) return;
  const { data, error } = await sb.from('user_progress').select('data').eq('user_id', a.id).maybeSingle();
  // A failed read must not push this device's copy over the saved one.
  if (error || currentAccount()?.id !== a.id) return;
  const remote = (data?.data ?? null) as Partial<Progress> | null;
  const local = loadProgress();
  if (remote) {
    const seen = new Map<string, AnswerRecord>();
    for (const r of [...(remote.answers ?? []), ...local.answers]) seen.set(`${r.questionId}:${r.at}`, { ...seen.get(`${r.questionId}:${r.at}`), ...r });
    const answers = [...seen.values()].sort((x, y) => x.at - y.at).slice(-500);
    const diagnostic = [remote.diagnostic ?? null, local.diagnostic].filter(Boolean).sort((x, y) => y!.at - x!.at)[0] ?? null;
    try { localStorage.setItem(key(), JSON.stringify({ answers, diagnostic, referral: remote.referral ?? local.referral })); } catch { /* ignore */ }
  }
  await pushProgress();
}

export function recordAnswer(q: Question, correct: boolean, source: AnswerRecord['source'] = 'practice'): void {
  if (!ACCOUNTS) return;
  const p = loadProgress();
  const rec: AnswerRecord = { questionId: q.id, section: q.section, topic: q.topic, correct, at: Date.now(), source };
  saveProgress({ ...p, answers: [...p.answers, rec].slice(-500) });
}

/** Tags the most recent wrong answer to this question. Passing null clears it. */
export function tagMistake(questionId: string, tag: MistakeTag | null): void {
  const p = loadProgress();
  const i = p.answers.map(a => !a.correct && a.questionId === questionId).lastIndexOf(true);
  if (i < 0) return;
  const answers = [...p.answers];
  answers[i] = { ...answers[i], tag: tag ?? undefined };
  saveProgress({ ...p, answers });
}

export interface WeekSummary { answered: number; correct: number; topMissTopic: string | null; missesByTopic: [string, number][] }

export function weekSummary(p: Progress, now = Date.now()): WeekSummary {
  const week = p.answers.filter(a => now - a.at < WEEK);
  const misses = new Map<string, number>();
  for (const a of week) if (!a.correct) misses.set(a.topic, (misses.get(a.topic) ?? 0) + 1);
  const missesByTopic = [...misses.entries()].sort((a, b) => b[1] - a[1]);
  return { answered: week.length, correct: week.filter(a => a.correct).length, topMissTopic: missesByTopic[0]?.[0] ?? null, missesByTopic };
}

export function referralCode(): string {
  const p = loadProgress();
  if (p.referral) return p.referral;
  const code = Math.random().toString(36).slice(2, 8);
  saveProgress({ ...p, referral: code });
  return code;
}

/** Fills the profile with a believable week so the team can review the layout. Clearly labeled as sample data in the UI. */
export function loadSampleData(bank: Question[]): void {
  const now = Date.now();
  const tags: (MistakeTag | undefined)[] = ['concept', 'careless', undefined, 'time', 'concept'];
  let miss = 0;
  const answers: AnswerRecord[] = Array.from({ length: 12 }, (_, i) => {
    const q = bank[(i * 5) % bank.length];
    const correct = q.section === 'Math' ? i % 3 === 0 : i % 4 !== 0;
    return {
      questionId: q.id, section: q.section, topic: q.topic, correct, source: 'practice' as const,
      at: now - (12 - i) * 9 * 60 * 60 * 1000, tag: correct ? undefined : tags[miss++ % tags.length],
    };
  });
  saveProgress({ ...loadProgress(), answers });
}

export function clearProgress(): void {
  saveProgress({ ...EMPTY, referral: loadProgress().referral });
}

/** On first sign-in, carry over what was practiced as a guest so nothing is lost. */
export function adoptGuestProgress(email: string): void {
  try {
    const guest = localStorage.getItem(BASE_KEY);
    if (guest && !localStorage.getItem(keyFor(email))) {
      localStorage.setItem(keyFor(email), guest);
      localStorage.removeItem(BASE_KEY);
    }
  } catch { /* ignore */ }
}
