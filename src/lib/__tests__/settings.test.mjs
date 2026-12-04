import test from 'node:test';
import assert from 'node:assert/strict';
import { DEFAULTS, shouldPrompt, pauseFor, isPaused, loadSettings } from '../settings.ts';

const HOUR = 60 * 60 * 1000;
const NOW = Date.UTC(2026, 0, 15, 12);
const at = (frequency, extra = {}) => ({ ...DEFAULTS, frequency, ...extra });

test('each how-often rule asks only when its limit allows', () => {
  assert.equal(shouldPrompt(at('always', { lastPromptAt: NOW }), NOW), true);
  assert.deepEqual([0, 1, 2, 3, 4, 5].map(opens => shouldPrompt(at('every3', { opens }), NOW)),
    [false, false, true, false, false, true]);
  for (const [frequency, limit] of [['hourly', HOUR], ['daily', 24 * HOUR]]) {
    assert.equal(shouldPrompt(at(frequency), NOW), true, `${frequency}: first open`);
    assert.equal(shouldPrompt(at(frequency, { lastPromptAt: NOW - limit + 1 }), NOW), false, `${frequency}: just inside`);
    assert.equal(shouldPrompt(at(frequency, { lastPromptAt: NOW - limit }), NOW), true, `${frequency}: limit reached`);
  }
});

test('a pause silences every rule until the moment it ends', () => {
  const paused = pauseFor(at('always'), 60, NOW);
  assert.equal(paused.pausedUntil, NOW + HOUR);
  for (const frequency of ['always', 'every3', 'hourly', 'daily']) {
    const p = { ...paused, frequency, opens: 2 };
    assert.equal(shouldPrompt(p, NOW + HOUR - 1), false, frequency);
    assert.equal(isPaused(p, NOW + HOUR), false, frequency);
  }
  assert.equal(shouldPrompt(paused, NOW + HOUR), true);
});

test('unreadable saved settings fall back to defaults instead of failing', t => {
  const store = new Map([['unlockdrill.settings.v1', '{not json']]);
  globalThis.localStorage = { getItem: k => store.get(k) ?? null, setItem: (k, v) => store.set(k, v) };
  t.after(() => { delete globalThis.localStorage; });
  const s = loadSettings();
  assert.equal(s.frequency, 'hourly');
  assert.equal(s.pausedUntil, null);
  assert.deepEqual(s.seen, []);
});
