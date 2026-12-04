import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'vite';

// questions.ts loads its banks with import.meta.glob, so it runs through Vite.
const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom', logLevel: 'silent' });
const { nextQuestion, rememberSeen, loadBank } = await vite.ssrLoadModule('/src/lib/questions.ts');
await vite.close();

const bank = ['a', 'b', 'c'].map(id => ({ id }));

test('the next question is an unseen one until all have been seen, then the least recent', () => {
  for (let i = 0; i < 20; i++) assert.equal(nextQuestion(bank, ['a', 'c']).id, 'b');
  assert.equal(nextQuestion(bank, ['b', 'retired-id', 'c', 'a']).id, 'b');
  assert.equal(nextQuestion(bank, [], 'c').id, 'c');
  assert.notEqual(nextQuestion(bank, ['a'], 'missing').id, 'a');
  assert.equal(nextQuestion([], []), null);
});

test('remembering a question moves it to the end and keeps the list capped', () => {
  assert.deepEqual(rememberSeen(['a', 'b', 'c'], 'a'), ['b', 'c', 'a']);
  assert.deepEqual(rememberSeen(['a', 'b', 'c'], 'd', 3), ['b', 'c', 'd']);
});

test('the SAT bank loads for the interstitial', () => {
  assert.ok(loadBank('sat').length > 0);
});
