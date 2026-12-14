// The installed app uses the same WKWebView origin as the earlier Capacitor build.
// SwiftUI owns the visible screens. Only account operations and legacy data cross here.
import { currentAccount, requestPasswordReset, signIn, signOut, signUp, supabase } from './account';
import { adoptGuestProgress, loadProgress, mergeAccountData, readAccountData, syncProgress } from './progress';

function stored(key: string) {
  try { return localStorage.getItem(key); } catch { return null; }
}
function parsed(key: string) {
  try { return JSON.parse(stored(key) ?? 'null'); } catch { return null; }
}

// Bound read-only restoration. A timeout is never treated as an empty journal.
async function restore<T>(pending: Promise<T>): Promise<T> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([pending, new Promise<never>((_, reject) => {
      timer = setTimeout(() => reject(new Error('Restore timed out.')), 8000);
    })]);
  } finally {
    clearTimeout(timer);
  }
}

const service = {
  async state() {
    const client = supabase();
    const result = client ? await restore(client.auth.getSession()) : null;
    if (result?.error) throw result.error;
    const session = result?.data.session ?? null;
    return {
      configured: Boolean(client),
      email: session?.user.email ?? null,
      userID: session?.user.id ?? null,
      plan: parsed('unlockdrill.fieldClub.plan.v1'),
      old: ['Math', 'Reading and Writing'].map(subject => ({
        subject, score: stored('unlockdrill.lastLesson.' + subject),
        checkpoint: parsed('unlockdrill.savedLesson.v1.' + subject),
      })),
    };
  },
  async authenticate(register: boolean, email: string, password: string) {
    const result = register ? await signUp('', email, password) : await signIn(email, password);
    if (result.ok && result.account) {
      adoptGuestProgress(result.account.email);
      // Native history has its own restore. Only migrate existing web work, off the login path.
      const local = loadProgress();
      if (local.answers.length || local.diagnostic || local.referral) void syncProgress().catch(() => {});
    }
    return result;
  },
  /** The native journal lives under `native` in the account's user_progress row. */
  async loadJournal(owner: string) {
    if (!owner || currentAccount()?.id !== owner) return { ok: false, journal: null };
    try {
      return { ok: true, journal: await restore(readAccountData('native')) };
    } catch {
      return { ok: false, journal: null };
    }
  },
  async saveJournal(journal: unknown, owner: string) {
    if (!owner || currentAccount()?.id !== owner) return { ok: false };
    return { ok: await mergeAccountData({ native: journal }) };
  },
  /** App Store 5.1.1(v): deletion starts in the app. Needs public.delete_own_account() from supabase/schema.sql. */
  async deleteAccount() {
    const client = supabase();
    if (!client) return { ok: false, error: 'Online accounts are unavailable on this build.' };
    const { error } = await client.rpc('delete_own_account');
    if (error) return { ok: false, error: 'Couldn’t delete your account. Try again in a moment.' };
    await signOut();
    return { ok: true };
  },
  async resetPassword(email: string) {
    return requestPasswordReset(email);
  },
  async logout() {
    const client = supabase();
    if (!client) return false;
    const { error } = await client.auth.signOut({ scope: 'local' });
    return !error && currentAccount() === null;
  },
};
Object.assign(window, { unlockDrillService: service });
