export const lessonSteps = ['home', 'question', 'feedback', 'summary', 'review', 'resume'] as const;
export type LessonStep = typeof lessonSteps[number];

export function lessonStepReporter(send: (path: string) => void) {
  let previous: LessonStep | undefined;
  return (step: LessonStep) => {
    if (step === previous || !lessonSteps.includes(step)) return;
    previous = step;
    send('/lesson/' + step);
  };
}
