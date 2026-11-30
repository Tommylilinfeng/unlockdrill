import type { Question } from './questions';

export type Subject = 'Math' | 'Reading and Writing';

export interface Lesson {
  questions: readonly Question[];
  picks: readonly string[];
}

/** Callers supply the question ordering, allowing a saved lesson to replay exactly. */
export function startLesson(bank: readonly Question[], subject: Subject, limit: number, topic?: string): Lesson {
  if (!Number.isSafeInteger(limit) || limit < 1) throw new RangeError('Lesson length must be a positive integer');
  const seen = new Set<string>();
  const questions: Question[] = [];
  for (const item of bank) {
    if (item.exam !== 'sat' || item.section !== subject || (topic !== undefined && item.topic !== topic)) continue;
    if (seen.has(item.id)) continue;
    questions.push(item);
    seen.add(item.id);
    if (questions.length === limit) break;
  }
  return { questions, picks: [] };
}

export function answerLesson(lesson: Lesson, questionId: string, choiceKey: string): Lesson {
  const current = lesson.questions[lesson.picks.length];
  if (!current || current.id !== questionId || !current.choices.some(choice => choice.key === choiceKey)) return lesson;
  return { ...lesson, picks: [...lesson.picks, choiceKey] };
}

export function summarizeLesson(lesson: Lesson) {
  const skills = new Map<string, { correct: number; answered: number }>();
  const missed: string[] = [];
  let correct = 0;
  for (const [index, pick] of lesson.picks.entries()) {
    const question = lesson.questions[index];
    const counts = skills.get(question.topic) ?? { correct: 0, answered: 0 };
    counts.answered++;
    if (pick === question.answer) {
      correct++;
      counts.correct++;
    } else {
      missed.push(question.id);
    }
    skills.set(question.topic, counts);
  }
  return { correct, answered: lesson.picks.length, total: lesson.questions.length, missed, skills: Object.fromEntries(skills) };
}
