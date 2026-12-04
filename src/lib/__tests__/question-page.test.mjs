import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createElement, StrictMode, act } from 'react';
import { JSDOM, VirtualConsole } from 'jsdom';
import { createServer } from 'vite';

const [item] = JSON.parse(readFileSync(new URL('../../content/questions.sat.json', import.meta.url), 'utf8'));
const DAY = 24 * 60 * 60 * 1000;

/** One phone: a browser whose storage survives several opens of /q, like the Shortcuts automation reopening it. */
async function phone(t) {
  // Handing control back sets location to instagram://, which JSDOM reports instead of following.
  const exits = [];
  const virtualConsole = new VirtualConsole();
  virtualConsole.on('jsdomError', e => { if (/navigation/.test(e.message)) exits.push(e.message); });
  const dom = new JSDOM('<div id="root"></div>', { url: 'https://example.test/', virtualConsole });
  globalThis.window = dom.window;
  globalThis.document = dom.window.document;
  globalThis.localStorage = dom.window.localStorage;
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  window.scrollTo = () => {};
  const events = [];
  window.gtag = (kind, name) => { if (kind === 'event' && name.startsWith('practice_')) events.push(name.slice(9)); };
  t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 201 })); // never reach a real Supabase
  t.mock.method(console, 'debug', () => {});
  // Page timers wait for the test, which runs them by delay; Node's own timers keep working for Vite and the runner.
  const timers = new Map();
  let nextTimer = 1;
  window.setTimeout = (fn, ms) => { timers.set(nextTimer, { fn, ms }); return nextTimer++; };
  window.clearTimeout = id => { timers.delete(id); };
  const { createRoot } = await import('react-dom/client');
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom', logLevel: 'silent' });
  const { default: App } = await vite.ssrLoadModule('/src/App.tsx');
  let root;
  t.after(async () => {
    if (root) await act(() => root.unmount());
    await vite.close();
    dom.window.close();
    for (const k of ['IS_REACT_ACT_ENVIRONMENT', 'localStorage', 'document', 'window']) delete globalThis[k];
  });
  const buttons = () => [...document.querySelectorAll('button')].map(b => b.textContent);
  return {
    events, exits, buttons,
    async runTimers(ms) {
      for (const [id, timer] of timers) if (timer.ms === ms) { timers.delete(id); await act(() => timer.fn()); }
    },
    text: () => document.querySelector('main').textContent.replace(/\s+/g, ' '),
    settings: () => JSON.parse(localStorage.getItem('unlockdrill.settings.v1')),
    answers: () => JSON.parse(localStorage.getItem('unlockdrill.progress.v1') ?? '{"answers":[]}').answers,
    async open(path = '/q?app=instagram') {
      if (root) await act(() => root.unmount());
      window.history.replaceState(null, '', path);
      root = createRoot(document.querySelector('#root'));
      await act(() => root.render(createElement(StrictMode, null, createElement(App))));
    },
    async click(label) {
      const button = [...document.querySelectorAll('button')].find(b => b.textContent.startsWith(label));
      assert.ok(button, `Missing button: ${label} in ${buttons()}`);
      await act(() => button.click());
    },
    async choose(id, value) {
      const select = document.getElementById(id);
      await act(() => {
        Object.getOwnPropertyDescriptor(window.HTMLSelectElement.prototype, 'value').set.call(select, value);
        select.dispatchEvent(new window.Event('change', { bubbles: true }));
      });
    },
  };
}

test('an eligible open shows one question with skip and pause, and skipping returns without recording an answer', async t => {
  const p = await phone(t);
  await p.open();
  assert.ok(document.querySelector('h1.qc-prompt'));
  for (const label of ['Skip', 'Pause for an hour', 'Pause until tomorrow']) assert.ok(p.buttons().includes(label), label);
  const s = p.settings();
  assert.equal(s.opens, 1);
  assert.equal(s.app, 'instagram');
  assert.equal(s.seen.length, 1);
  await p.click('Skip');
  assert.equal(p.exits.length, 1);
  assert.deepEqual(p.answers(), []);
  assert.deepEqual(p.events, ['shown', 'skipped']);
});

test('a wrong answer still explains itself, is recorded as a miss, and leads back to the app', async t => {
  const p = await phone(t);
  await p.open(`/q?app=instagram&q=${item.id}`);
  const wrong = item.choices.find(c => c.key !== item.answer);
  await p.click(wrong.key + wrong.text);
  assert.ok(p.text().includes(`It’s ${item.answer}.`));
  assert.equal(document.querySelector('.qc-why').textContent, item.explanation);
  assert.deepEqual(p.answers().map(a => [a.questionId, a.correct]), [[item.id, false]]);
  await p.click('Back to Instagram');
  assert.equal(p.exits.length, 1);
  assert.deepEqual(p.events, ['shown', 'answered', 'returned']);
});

test('reopening within the hour under the default rule skips the question and hands back automatically', async t => {
  const p = await phone(t);
  await p.open();
  await p.click('Skip');
  await p.open();
  assert.ok(!document.querySelector('.qc-prompt'), 'no question expected');
  assert.ok(p.text().includes('No question this time.'));
  assert.equal(p.settings().opens, 2);
  await p.runTimers(1200);
  assert.equal(p.exits.length, 2);
  assert.deepEqual(p.events, ['shown', 'skipped', 'returned']);
});

test('a pause is saved and holds later opens on the paused screen, even under the every-time rule', async t => {
  const p = await phone(t);
  await p.open();
  const before = Date.now();
  await p.click('Pause until tomorrow');
  const { pausedUntil } = p.settings();
  assert.ok(pausedUntil >= before + DAY && pausedUntil <= Date.now() + DAY);
  localStorage.setItem('unlockdrill.settings.v1', JSON.stringify({ ...p.settings(), frequency: 'always' }));
  await p.open();
  assert.ok(!document.querySelector('.qc-prompt'), 'no question expected');
  assert.ok(p.text().includes('UnlockDrill is paused.'));
  assert.deepEqual(p.events, ['shown', 'paused', 'returned']);
});

test('choices made in settings apply to the next opens, and Resume now ends a pause', async t => {
  const p = await phone(t);
  await p.open('/settings');
  await p.choose('app', 'reddit');
  await p.choose('freq', 'always');
  await p.click('Pause for an hour');
  await p.click('Resume now');
  for (const n of [1, 2]) {
    await p.open('/q');
    assert.ok(document.querySelector('.qc-prompt'), `open ${n} should ask`);
    assert.ok(p.buttons().includes('Skip'));
  }
  assert.ok(p.text().includes('Every time I open it'));
  assert.ok(document.querySelector('.app-chip').textContent.startsWith('Reddit'));
});

test('damaged saved settings or an unknown app still give a question and a way out', async t => {
  const p = await phone(t);
  localStorage.setItem('unlockdrill.settings.v1', JSON.stringify({ seen: null, frequency: 'always' }));
  await p.open('/q?app=not-an-app');
  assert.ok(document.querySelector('.qc-prompt'));
  assert.ok(p.buttons().includes('Skip'));
  assert.equal(p.settings().app, null);
});
