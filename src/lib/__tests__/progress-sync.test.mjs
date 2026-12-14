import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'vite';

// progress.ts reads the account and Supabase client from account.ts; swap in a fake row the tests control.
const fakeAccount = {
  name: 'fake-account',
  enforce: 'pre',
  resolveId: (id, importer) => id === './account' && importer?.endsWith('/progress.ts') ? '\0fake-account' : null,
  load: id => id === '\0fake-account'
    ? 'export const currentAccount = () => globalThis.fakeAccount; export const supabase = () => globalThis.fakeSupabase;'
    : null,
};
const vite = await createServer({ plugins: [fakeAccount], server: { middlewareMode: true, hmr: false }, appType: 'custom', logLevel: 'silent' });
const { mergeAccountData, readAccountData, saveProgress, syncProgress } = await vite.ssrLoadModule('/src/lib/progress.ts');
await vite.close();

/** A user_progress row behind a client whose reads and writes each take a turn, so unserialized writes would race. */
function account(t, data, { failReads = false } = {}) {
  const db = { data, upserts: 0 };
  const turn = () => new Promise(resolve => setImmediate(resolve));
  globalThis.fakeAccount = { id: 'u1', name: 'Sam', email: 'sam@example.test' };
  globalThis.fakeSupabase = {
    from: () => ({
      select: () => ({ eq: () => ({ maybeSingle: async () => {
        await turn();
        return failReads ? { data: null, error: new Error('offline') } : { data: { data: structuredClone(db.data) }, error: null };
      } }) }),
      upsert: async row => { await turn(); db.upserts++; db.data = row.data; return { error: null }; },
    }),
  };
  globalThis.localStorage = { getItem: () => null, setItem: () => {} };
  t.after(() => { for (const k of ['fakeAccount', 'fakeSupabase', 'localStorage']) delete globalThis[k]; });
  return db;
}

test('the website and the iPhone app each merge their own keys without dropping the other’s', async t => {
  const answers = [{ questionId: 'sat-m-001', correct: true, at: 1 }];
  const db = account(t, { answers, referral: 'abc123' });
  const native = { onboarded: true, finished: [{ ids: ['sat-rw-003', 'sat-rw-004'], picks: ['B', 'C'] }] };
  const results = await Promise.all([mergeAccountData({ native }), mergeAccountData({ diagnostic: { at: 2, total: 5, correct: 3, missedTopics: [] } })]);
  assert.deepEqual(results, [true, true]);
  assert.deepEqual(Object.keys(db.data).sort(), ['answers', 'diagnostic', 'native', 'referral']);
  assert.deepEqual(db.data.answers, answers);
  assert.deepEqual(await readAccountData('native'), native);
});

test('a failed account read never overwrites what is saved', async t => {
  const db = account(t, { native: { onboarded: true } }, { failReads: true });
  assert.equal(await mergeAccountData({ answers: [] }), false);
  await syncProgress();
  await assert.rejects(readAccountData('native'));
  assert.equal(db.upserts, 0);
  assert.deepEqual(db.data, { native: { onboarded: true } });
});

test('a queued journal write is bound to the original account', async t => {
  const db = account(t, {});
  const write = mergeAccountData({ native: { onboarded: true } });
  globalThis.fakeAccount = { id: 'u2', email: 'other@example.test' };
  assert.equal(await write, false);
  assert.equal(db.upserts, 0);
});

test('switching accounts while reading cannot move a journal or progress', async t => {
  const db = account(t, { native: { onboarded: true }, answers: [] });
  let stored = false;
  globalThis.localStorage.setItem = () => { stored = true; };
  const write = mergeAccountData({ answers: [] });
  const read = assert.rejects(readAccountData('native'));
  const sync = syncProgress();
  await Promise.resolve();
  globalThis.fakeAccount = null;
  await Promise.all([read, sync]);
  assert.equal(await write, false);
  assert.equal(stored, false);
  assert.equal(db.upserts, 0);
});

test('a pending debounced save cannot run under the next account', async t => {
  account(t, {});
  let flush;
  let reads = 0;
  globalThis.window = { clearTimeout() {}, setTimeout(fn) { flush = fn; return 1; } };
  globalThis.localStorage.getItem = () => { reads++; return null; };
  t.after(() => { delete globalThis.window; });
  saveProgress({ answers: [], referral: 'first', diagnostic: null });
  globalThis.fakeAccount = { id: 'u2', email: 'other@example.test' };
  flush();
  assert.equal(reads, 0);
});
