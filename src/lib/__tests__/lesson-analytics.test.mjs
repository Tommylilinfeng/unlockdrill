import test from 'node:test';
import assert from 'node:assert/strict';
import { lessonPageview } from '../analytics.ts';
import { lessonStepReporter } from '../lessonAnalytics.ts';

test('lesson pageviews send only the reached step, including revisits', t => {
  const calls = [];
  globalThis.window = { location: new URL('https://example.test/lesson?step=feedback&choice=B#careless'), gtag: (...args) => calls.push(args) };
  t.after(() => { delete globalThis.window; });
  const report = lessonStepReporter(lessonPageview);
  for (const step of ['home','home','question','feedback','careless','feedback','summary','review','summary']) report(step);
  assert.deepEqual(calls, ['home','question','feedback','summary','review','summary'].map(step => [
    'event', 'page_view', { page_path: '/lesson/' + step, page_location: 'https://example.test/lesson/' + step,
      page_referrer: '', page_title: 'UnlockDrill lesson' },
  ]));
});
