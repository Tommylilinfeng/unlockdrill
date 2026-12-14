import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'vite';

// Exercise the installed app's actual bridge and progress logic without any live credentials.
const fakeAuth = {
  name: 'fake-mobile-auth', enforce: 'pre',
  resolveId: id => id === './account' ? '\0fake-mobile-auth' : null,
  load: id => id === '\0fake-mobile-auth' ? [
    'export const currentAccount = () => globalThis.owner;',
    'export const supabase = () => globalThis.server;',
    'export const signUp = async () => ({ok:true, account:null});',
    'export const signIn = async () => ({ok:true, account:globalThis.owner});',
    'export const signOut = async () => {}, requestPasswordReset = async () => ({});',
  ].join('\n') : null,
};
const vite = await createServer({ plugins: [fakeAuth], server: { middlewareMode: true, hmr: false }, appType: 'custom', logLevel: 'silent' });
globalThis.window = {};
await vite.ssrLoadModule('/src/lib/iosServices.ts');
const service = globalThis.window.unlockDrillService;
await vite.close();
delete globalThis.window;

function setup(t) {
  const log = { reads: 0, writes: 0 };
  globalThis.owner = { id: 'a', email: 'sample@example.invalid' };
  globalThis.localStorage = { getItem: () => null };
  globalThis.server = {
    auth: { getSession: async () => ({ data: { session: { user: globalThis.owner } } }) },
    from: () => ({
      select: () => ({ eq: () => ({ maybeSingle: async () => {
        log.reads++;
        return { data: { data: { native: { days: 3 } } } };
      } }) }),
      upsert: async () => { log.writes++; return {}; },
    }),
  };
  t.after(() => { delete globalThis.owner; delete globalThis.localStorage; delete globalThis.server; });
  return log;
}

test('a native login only reads the journal, without syncing an empty web profile', async t => {
  const log = setup(t);
  assert.equal((await service.state()).userID, 'a');
  assert.equal((await service.authenticate(false, '', '')).account.id, 'a');
  assert.deepEqual(log, { reads: 0, writes: 0 });
  assert.deepEqual(await service.loadJournal('a'), { ok: true, journal: { days: 3 } });
  assert.deepEqual(log, { reads: 1, writes: 0 });
});

test('confirm-email signup and an obsolete owner never fetch or change progress', async t => {
  const log = setup(t);
  assert.equal((await service.authenticate(true, '', '')).account, null);
  assert.equal((await service.loadJournal('b')).ok, false);
  assert.equal((await service.saveJournal({ days: 2 }, 'b')).ok, false);
  assert.deepEqual(log, { reads: 0, writes: 0 });
});

test('a failed session check or sign-out is not a signed-out state', async t => {
  setup(t);
  const error = new Error('offline');
  globalThis.server.auth.getSession = async () => ({ data: { session: null }, error });
  globalThis.server.auth.signOut = async () => ({ error });
  await assert.rejects(service.state(), /offline/);
  assert.equal(await service.logout(), false);
});
