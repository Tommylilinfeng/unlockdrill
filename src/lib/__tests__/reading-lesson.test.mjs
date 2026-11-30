import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createElement, StrictMode, act } from 'react';
import { JSDOM } from 'jsdom';
import { createServer } from 'vite';

const { frames } = JSON.parse(readFileSync(new URL('../../../docs/ios/reading-writing-figma.json', import.meta.url)));

async function mountLessonApp(t) {
  const dom = new JSDOM('<div id="root"></div>', { url: 'https://example.test/lesson' });
  globalThis.window = dom.window;
  globalThis.document = dom.window.document;
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  const calls = [];
  window.scrollTo = () => {};
  window.gtag = (...args) => calls.push(args);
  const { createRoot } = await import('react-dom/client');
  const root = createRoot(document.querySelector('#root'));
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  t.after(async () => {
    await act(() => root.unmount());
    await vite.close();
    dom.window.close();
    delete globalThis.IS_REACT_ACT_ENVIRONMENT;
    delete globalThis.document;
    delete globalThis.window;
  });
  const { default: App } = await vite.ssrLoadModule('/src/App.tsx');
  await act(() => root.render(createElement(StrictMode, null, createElement(App))));
  async function click(label) {
    const anchor = [...document.querySelectorAll('a')].find(a => a.textContent.includes(label));
    assert.ok(anchor, 'Missing action: ' + label);
    assert.ok(!anchor.href.includes('choice='));
    await act(() => anchor.click());
  }
  return { click, calls };
}

test('the full app matches the lesson prototype and emits only private step pageviews', async t => {
  const { click, calls } = await mountLessonApp(t);
  await click('Start lesson');
  await click('careless');
  for (const [id, next] of [['2:114','Continue'], ['2:127','Review Words in context'], ['2:151','Back to results']]) {
    const visible = document.querySelector('main').textContent.replace(/\s+/g, ' ');
    for (const line of frames.find(f => f.id === id).lines) {
      const expected = line.replace(/\s+/g, ' ').replace(' / ', '').replace('1 of 1', '1 of 2').replace('0 of 1 correct', '1 of 2 correct');
      assert.ok(visible.includes(expected), id + ' missing ' + expected);
    }
    await click(next);
    if (id === '2:114') {
      await click('As a result');
      await click('Continue');
    }
  }
  assert.ok(document.querySelector('main').textContent.includes('1 of 2 correct'));
  assert.deepEqual(calls, ['home','question','feedback','question','feedback','summary','review','summary'].map(step => [
    'event', 'page_view', { page_path: '/lesson/' + step, page_location: 'https://example.test/lesson/' + step,
      page_referrer: '', page_title: 'UnlockDrill lesson' },
  ]));
});

test('the Math tile starts a linear equation and scores its answer', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  assert.equal(document.querySelector('.lesson-passage').textContent, 'If 3x + 4 = 19, what is the value of x?');
  await click('B 5');
  assert.equal(document.querySelector('h2').textContent, 'Correct');
  await click('Continue');
  assert.equal(document.querySelector('h1').textContent, 'Slope');
});

test('both Math answers contribute to the summary and a miss opens the original equation', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  await click('A 3');
  await click('Continue');
  await click('Save and exit');
  await click('Resume lesson');
  assert.equal(document.querySelector('h1').textContent, 'Slope');
  await click('B 2');
  await click('Continue');
  assert.equal(document.querySelector('.lesson-tile b').textContent, '1 of 2 correct');
  await click('Review Linear equations');
  assert.ok(document.querySelector('main').textContent.includes('Your answer · 3'));
  assert.ok(document.querySelector('main').textContent.includes('Correct answer · 5'));
});

test('returning home shows the last completed score only on its subject tile', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  await click('A 3');
  await click('Continue');
  await click('B 2');
  await click('Continue');
  await click('Choose a subject');
  const tiles = [...document.querySelectorAll('.lesson-tile')];
  assert.ok(tiles.find(tile => tile.textContent.startsWith('Math')).textContent.includes('Last: 1 of 2'));
  assert.ok(!tiles.find(tile => tile.textContent.startsWith('Reading and Writing')).textContent.includes('Last:'));
});

test('mixed Math results give each skill its own count', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  await click('A 3');
  await click('Continue');
  await click('B 2');
  await click('Continue');
  const rows = document.querySelectorAll('ul[aria-label="Results by skill"] li');
  assert.deepEqual(Array.from(rows, row => row.textContent),
    ['Linear equations: 0 of 1', 'Slope: 1 of 1']);
});

test('home mistake review reopens the missed Math question with the original pick', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  await click('A 3');
  await click('Continue');
  await click('B 2');
  await click('Continue');
  await click('Choose a subject');
  await click('Review mistakes');
  assert.equal(document.querySelector('h1').textContent, 'Linear equations');
  assert.ok(document.querySelector('main').textContent.includes('Your answer · 3'));
  assert.ok(document.querySelector('main').textContent.includes('Correct answer · 5'));
});

test('an explicitly saved lesson resumes from the subject tile without navigation state', async t => {
  const { click } = await mountLessonApp(t);
  await click('Math');
  await click('A 3');
  await click('Continue');
  await click('Save and exit');
  await click('Choose a subject');
  assert.equal(window.history.state.usr, null);
  await click('Resume lesson');
  assert.equal(document.querySelector('h1').textContent, 'Slope');
  await click('B 2');
  await click('Continue');
  assert.ok(document.querySelector('main').textContent.includes('1 of 2 correct'));
  await click('Choose a subject');
  assert.ok(!document.querySelector('main').textContent.includes('Resume lesson'));
});

test('a later perfect Math lesson clears its previous mistake review', async t => {
  const { click } = await mountLessonApp(t);
  for (const firstPick of ['A 3', 'B 5']) {
    await click('Math');
    await click(firstPick);
    await click('Continue');
    await click('B 2');
    await click('Continue');
    await click('Choose a subject');
    const tiles = [...document.querySelectorAll('.lesson-tile')];
    const reviewSubjects = tiles.filter(tile => tile.textContent.includes('Review mistakes'))
      .map(tile => tile.querySelector('b').textContent);
    assert.deepEqual(reviewSubjects, firstPick === 'A 3' ? ['Math'] : []);
  }
});
