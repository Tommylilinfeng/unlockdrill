import test from 'node:test';
import assert from 'node:assert/strict';
import { act, createElement, StrictMode } from 'react';
import { JSDOM } from 'jsdom';
import { createServer } from 'vite';

async function setup(t, key = 'public-test-key', region = 'US', signupResult) {
  const dom = new JSDOM('<div id="app"></div>', { url: 'https://example.test/privacy' });
  Object.assign(globalThis, { window: dom.window, document: dom.window.document, localStorage: dom.window.localStorage, IS_REACT_ACT_ENVIRONMENT: true });
  window.scrollTo = () => {};
  const sent = [];
  t.mock.method(globalThis, 'fetch', async (url, init) => {
    sent.push({ url, ...init });
    throw new Error('blocked');
  });
  t.mock.method(console, 'debug', () => {});
  const { createRoot } = await import('react-dom/client');
  const vite = await createServer({
    envFile: false, server: { middlewareMode: true, hmr: false }, logLevel: 'silent',
    plugins: signupResult ? [{
      name: 'mock-registration',
      enforce: 'pre',
      resolveId: (id, importer) => (id === '../lib/account' && /\/(Join|SignIn)\.tsx$/.test(importer)) ||
        (id === './account' && importer?.endsWith('/progress.ts'))
        ? '\0mock-registration' : null,
      load: id => id === '\0mock-registration'
        ? `export const currentAccount = () => null; export const supabase = () => null; export const signUp = async () => (${JSON.stringify(signupResult)});` : null,
    }] : [],
    define: {
      'import.meta.env.VITE_AMPLITUDE_API_KEY': JSON.stringify(key),
      'import.meta.env.VITE_AMPLITUDE_REGION': JSON.stringify(region),
      'import.meta.env.VITE_SUPABASE_URL': JSON.stringify(signupResult ? 'https://example.test' : ''),
      'import.meta.env.VITE_SUPABASE_ANON_KEY': JSON.stringify(signupResult ? 'test' : ''),
    },
  });
  const amp = await vite.ssrLoadModule('/src/lib/amplitude.ts');
  const { default: App } = await vite.ssrLoadModule('/src/App.tsx');
  let root;
  t.after(async () => {
    if (root) await act(() => root.unmount());
    await vite.close();
    dom.window.close();
    for (const name of ['window', 'document', 'localStorage', 'IS_REACT_ACT_ENVIRONMENT']) delete globalThis[name];
  });
  async function open(path) {
    if (root) await act(() => root.unmount());
    window.history.replaceState(null, '', path);
    root = createRoot(document.querySelector('#app'));
    await act(() => root.render(createElement(StrictMode, null, createElement(App))));
  }
  const click = async selector => act(() => document.querySelector(selector).click());
  const events = () => sent.map(r => JSON.parse(r.body).events[0]);
  return { amp, open, sent, events, click };
}

test('missing key keeps Amplitude off', async t => {
  const { amp, sent } = await setup(t, '');
  assert.equal(amp.setAmplitudeEnabled(true), false);
  amp.recordAmplitude('sign_up');
  assert.equal(sent.length, 0);
});

test('opt-in, real lesson steps, privacy, blocked network and revocation', async t => {
  const { amp, open, sent, events, click } = await setup(t);
  amp.recordAmplitude('practice_shown');
  assert.equal(sent.length, 0);
  await open('/privacy');
  await click('[role=switch]');
  assert.equal(amp.amplitudeEnabled(), true);
  amp.recordAmplitude('unknown');
  await open('/lesson?choice=B#private');
  await click('.lesson-tile a');
  await click('a[href*="feedback"]');
  assert.deepEqual(events().map(e => e.event_type), ['lesson_home','lesson_question','lesson_feedback']);
  assert.equal(new Set(events().map(e => e.insert_id)).size, 3);
  for (const request of sent) {
    assert.equal(request.url, 'https://api2.amplitude.com/2/httpapi');
    assert.equal(request.referrerPolicy, 'no-referrer');
    assert.equal(request.credentials, 'omit');
    assert.doesNotMatch(request.body, /choice|careless|private|example.test|question_id|correct/);
  }
  await open('/privacy');
  await click('[role=switch]');
  amp.recordAmplitude('practice_answered');
  assert.equal(sent.length, 3);
  assert.ok(amp.setAmplitudeEnabled(true));
  amp.recordAmplitude('practice_skipped');
  assert.notEqual(events()[0].device_id, events().at(-1).device_id);
  Object.defineProperty(window, 'sessionStorage', { get() { throw Error('blocked'); } });
  assert.equal(amp.amplitudeEnabled(), false);
  amp.recordAmplitude('practice_shown');
  assert.equal(sent.length, 4);
});

test('EU practice excludes GA parameters and marks local runs as QA', async t => {
  const { amp, open, sent, events } = await setup(t, 'test-eu', 'EU');
  assert.ok(amp.setAmplitudeEnabled(true));
  await open('/q?demo=1&app=instagram');
  assert.equal(sent.length, 1);
  assert.equal(sent[0].url, 'https://api.eu.amplitude.com/2/httpapi');
  assert.deepEqual(events()[0].event_properties, { environment: 'qa' });
  assert.equal(events()[0].event_type, 'practice_shown');
  assert.doesNotMatch(sent[0].body, /instagram|question_id|app=|correct|demo/);
});

test('registration edits count once and failed signup never completes', async t => {
  const { amp, open, events } = await setup(t);
  assert.ok(amp.setAmplitudeEnabled(true));
  await open('/signin?mode=create');
  await editRegistration();
  await submitRegistration();
  assert.deepEqual(events().map(e => e.event_type), ['signup_started']);
  assert.doesNotMatch(JSON.stringify(events()), /test@example|password/);
});

async function editRegistration() {
  for (const [type, value] of [['email','test@example.org'],['password','not-a-password']]) {
    const element = document.querySelector('#si-' + type + ', input[type=' + type + ']');
    Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype,'value').set.call(element,value);
    await act(() => element.dispatchEvent(new window.Event('input', { bubbles: true })));
  }
}

async function submitRegistration() {
  await act(async () => {
    document.querySelector('form').dispatchEvent(new window.Event('submit', { bubbles: true, cancelable: true }));
  });
}

for (const route of ['/join?subject=math','/signin?mode=create&next=/lesson']) {
  for (const account of [null, { email: 'test@example.org', id: 'private-user' }]) {
    const outcome = account ? 'sign_up' : 'signup_pending';
    test(route + ' emits exactly one ' + outcome, async t => {
      const { amp, events, open, click } = await setup(t, 'test-key', 'US', { ok: true, account });
      assert.ok(amp.setAmplitudeEnabled(true));
      await open(route);
      if (route.startsWith('/join')) {
        await click('.fc-next');
        await click('.fc-pick');
        await click('.fc-next');
        await click('input[type=checkbox]');
        assert.deepEqual(events(), [], 'age confirmation alone is not a signup attempt');
      }
      await editRegistration();
      await submitRegistration();
      const signupEvents = events().filter(e => e.event_type.startsWith('sign'));
      assert.deepEqual(signupEvents.map(e => e.event_type), ['signup_started', outcome]);
      assert.doesNotMatch(JSON.stringify(events()), /test@example|private-user|password/);
    });
  }
}
