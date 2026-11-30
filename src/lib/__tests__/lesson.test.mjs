import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { startLesson, answerLesson, summarizeLesson } from '../lesson.ts';

const readBank = exam => JSON.parse(readFileSync(new URL(`../../content/questions.${exam}.json`, import.meta.url), 'utf8'));
const sat = readBank('sat');
test('a correct vocabulary answer completes the lesson with no missed skills to review', () => {
  const lesson = startLesson(sat, 'Reading and Writing', 1, 'Words in context');
  const [question] = lesson.questions;
  const finished = answerLesson(lesson, question.id, question.answer);
  assert.deepEqual(summarizeLesson(finished), {
    correct: 1, answered: 1, total: 1, missed: [],
    skills: { 'Words in context': { correct: 1, answered: 1 } },
  });
});

test('each subject uses only matching SAT items, including short and empty pools', () => {
  for (const subject of ['Math', 'Reading and Writing']) {
    const pool = sat.filter(q => q.section === subject);
    const bank = [{ ...pool[0], exam: 'gre' }, ...pool, ...sat, ...readBank('gre')];
    assert.deepEqual(startLesson(bank, subject, 100).questions, pool);
    assert.deepEqual(startLesson(bank, subject, 1).questions, pool.slice(0, 1));
    assert.deepEqual(startLesson(bank, subject, 10, pool[0].topic).questions, pool.filter(q => q.topic === pool[0].topic));
    assert.deepEqual(startLesson(bank, subject, 3, 'absent').questions, []);
  }
  for (const limit of [0, -1, 1.5, NaN, Infinity]) assert.throws(() => startLesson(sat, 'Math', limit), RangeError);
});

test('only the current item accepts one valid choice; partial and final summaries preserve mistakes', () => {
  const initial = startLesson(sat, 'Math', 2);
  const [a, b] = initial.questions;
  assert.equal(answerLesson(initial, b.id, b.answer), initial);
  assert.equal(answerLesson(initial, a.id, '?'), initial);
  const partial = answerLesson(initial, a.id, a.answer);
  assert.equal(initial.picks.length, 0);
  assert.equal(answerLesson(partial, a.id, a.answer), partial);
  assert.equal(summarizeLesson(partial).answered, 1);
  const finished = answerLesson(partial, b.id, b.choices.find(c => c.key !== b.answer).key);
  assert.equal(answerLesson(finished, b.id, b.answer), finished);
  assert.deepEqual(summarizeLesson(finished), { correct: 1, answered: 2, total: 2, missed: [b.id],
    skills: { [a.topic]: { correct: 1, answered: 1 }, [b.topic]: { correct: 0, answered: 1 } } });
});
