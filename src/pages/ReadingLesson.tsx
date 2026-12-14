import { useEffect, useRef } from 'react';
import { Link, useLocation, useSearchParams } from 'react-router-dom';
import { lessonStepReporter, type LessonStep } from '../lib/lessonAnalytics';
import { recordAmplitude } from '../lib/amplitude';
import { lessonPageview } from '../lib/analytics';
import { answerLesson, startLesson, summarizeLesson } from '../lib/lesson';
import { loadBank } from '../lib/questions';
import { useTitle } from '../lib/useTitle';
import './ReadingLesson.css';
import type { Lesson, Subject } from '../lib/lesson';

const checkpointKey = (section: Subject) => 'unlockdrill.savedLesson.v1.' + section;
const reviewKey = (section: Subject) => 'unlockdrill.mistakeReview.v1.' + section;

function savedPicks(section: Subject, items: Lesson['questions'], kind: 'checkpoint' | 'review'): string[] | null {
  try {
    const key = kind === 'review' ? reviewKey(section) : checkpointKey(section);
    const saved = JSON.parse(window.localStorage.getItem(key) ?? 'null');
    if (!Array.isArray(saved?.ids) || saved.ids.length !== items.length ||
        !items.every((item, i) => item.id === saved.ids[i]) ||
        !Array.isArray(saved.picks)) return null;
    if (kind === 'review' ? saved.picks.length !== items.length : saved.picks.length >= items.length) return null;
    return saved.picks.every((pick: unknown, i: number) => items[i].choices.some(c => c.key === pick)) ? saved.picks : null;
  } catch { return null; }
}

function lastScore(section: string) {
  try {
    const value = window.localStorage.getItem('unlockdrill.lastLesson.' + section);
    return value && /^\d+ of \d+$/.test(value) ? value : null;
  } catch { return null; }
}

export default function ReadingLesson() {
  const [params] = useSearchParams();
  const subject = params.get('subject') === 'math' ? 'Math' : 'Reading and Writing';
  useTitle(params.has('step') ? subject + ' lesson · UnlockDrill' : 'Choose a subject · UnlockDrill');
  const location = useLocation();
  const reporter = useRef(lessonStepReporter(path => {
    lessonPageview(path);
    recordAmplitude('lesson_' + path.slice('/lesson/'.length));
  }));
  const heading = useRef<HTMLHeadingElement>(null);
  const bank = loadBank('sat');
  const starters = bank.filter(q => ['sat-m-001','sat-m-002','sat-rw-003','sat-rw-004'].includes(q.id));
  let lesson = startLesson(starters, subject, 2);
  const saved = location.state;
  const picks = Array.isArray(saved?.picks) ? saved.picks : saved?.choice ? [saved.choice] : [];
  for (const key of picks) {
    const current = lesson.questions[lesson.picks.length];
    if (!current) break;
    const next = answerLesson(lesson, current.id, key);
    if (next === lesson) break;
    lesson = next;
  }
  const summary = summarizeLesson(lesson);
  const complete = summary.total > 0 && summary.answered === summary.total;
  const requested = params.get('step');
  let step: LessonStep = 'home';
  if (summary.total && (requested === 'resume' || requested === 'question')) step = complete ? 'summary' : requested;
  if (requested === 'feedback' && summary.answered) step = 'feedback';
  if (requested === 'summary' || requested === 'review') step = complete ? 'summary' : 'question';
  const reviewId = summary.missed.includes(saved?.reviewId) ? saved.reviewId : summary.missed[0];
  if (requested === 'review' && complete && reviewId) step = 'review';
  let index = Math.min(summary.answered, summary.total - 1);
  if (step === 'feedback') index = summary.answered - 1;
  if (step === 'review') index = lesson.questions.findIndex(q => q.id === reviewId);
  const question = lesson.questions[index];
  const picked = question?.choices.find(choice => choice.key === lesson.picks[index]);
  const solution = question?.choices.find(choice => choice.key === question.answer);
  useEffect(() => { heading.current?.focus(); }, [step]);
  useEffect(() => { reporter.current(step); }, [step]);
  const link = (target: string, section = subject) => target === 'home' ? '/lesson' :
    '/lesson?step=' + target + (section === 'Math' ? '&subject=math' : '');
  const action = (label: string, target: string, secondary = false, missedId?: string) =>
    <Link key={missedId} className={'lesson-action' + (secondary ? ' secondary' : '')} to={link(target)}
      onClick={target === 'resume' ? () => {
        try { window.localStorage.setItem(checkpointKey(subject), JSON.stringify({
          ids: lesson.questions.map(q => q.id), picks: lesson.picks,
        })); } catch { /* Resume still works within the current session. */ }
      } : undefined}
      state={target === 'home' ? null : { picks: lesson.picks, reviewId: missedId }}>{label}</Link>;
  const [passage, stem] = question?.prompt.split('\n\n') ?? [];
  const correct = Boolean(picked && picked.key === question?.answer);
  const title = step === 'home' ? 'Choose a subject' : step === 'resume' ? 'Pick up where you left off' :
    step === 'summary' ? 'Lesson complete' : question.topic;
  return <main className="reading-lesson">
    {(step === 'home' || step === 'summary' || step === 'resume') &&
      <img width="66" height="66" alt="" src={import.meta.env.BASE_URL + 'logo/mark-green.svg'} />}
    <strong>{step === 'home' ? 'UnlockDrill' : step === 'review' ? 'Mistake review' : subject}</strong>
    {(step === 'question' || step === 'feedback') && <div className="lesson-progress">{index + 1} of {summary.total}<progress aria-label="Questions answered" value={summary.answered} max={summary.total}/></div>}
    <h1 ref={heading} tabIndex={-1}>{title}</h1>
    {step === 'home' && (['Reading and Writing','Math'] as const).map(section => {
      const items = startLesson(starters, section, 2).questions;
      const score = lastScore(section);
      const checkpoint = savedPicks(section, items, 'checkpoint');
      const review = savedPicks(section, items, 'review');
      return items.length > 0 && <section key={section} className="lesson-tile" aria-label={section}>
        <Link className="lesson-tile-start" to={link('question',section)}
          state={checkpoint ? { picks: checkpoint } : null}>
          <b>{section}</b><span>{items.map(q => q.topic).join(' · ')}</span><span>{items.length} questions</span>
          {score && <span>Last: {score}</span>}<strong>{checkpoint ? 'Resume lesson' : 'Start lesson'} →</strong>
        </Link>
        {review && review.some((pick, i) => pick !== items[i].answer) &&
          <Link className="lesson-action secondary" to={link('review', section)} state={{ picks: review }}>Review mistakes</Link>}
      </section>;
    })}
    {step === 'resume' && <><p>{question.topic} · Question {index + 1} of {summary.total}</p>{action('Resume lesson','question')}{action('Choose a subject','home',true)}</>}
    {['question','feedback','review'].includes(step) && <p className="lesson-passage">{passage}</p>}
    {stem && (step === 'question' || step === 'review') && <p><b>{stem}</b></p>}
    {step === 'question' && <>
      {question.choices.map(c => <Link replace key={c.key} className="lesson-choice" to={link('feedback')} state={{ picks: [...lesson.picks, c.key] }}
        onClick={event => {
          if (event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || index + 1 !== summary.total) return;
          const finished = answerLesson(lesson, question.id, c.key);
          const result = summarizeLesson(finished);
          try {
            if (result.missed.length) {
              window.localStorage.setItem(reviewKey(subject), JSON.stringify({
                ids: finished.questions.map(q => q.id), picks: finished.picks,
              }));
            } else {
              window.localStorage.removeItem(reviewKey(subject));
            }
            window.localStorage.setItem('unlockdrill.lastLesson.' + subject, result.correct + ' of ' + result.total);
            window.localStorage.removeItem(checkpointKey(subject));
          }
          catch { /* Practice remains available when browser storage is disabled. */ }
        }}><b>{c.key}</b> {c.text}</Link>)}
      {action('Save and exit','resume',true)}
    </>}
    {(step === 'feedback' || step === 'review') && picked && solution && <>
      <section className={'lesson-panel lesson-verdict' + (step === 'feedback' ? (correct ? ' correct-feedback' : ' missed-feedback') : ' review-feedback')}>
        {step === 'feedback' && <h2>{correct ? 'Correct' : 'Let’s look at that'}</h2>}
        <b>Your answer · {picked.text}</b>
        {!correct && <b>Correct answer · {solution.text}</b>}
        <p>{question.explanation}</p>
      </section>
      {action(step === 'review' ? 'Back to results' : 'Continue',complete ? 'summary' : 'question')}
      {step === 'review' && action('Choose a subject','home',true)}
    </>}
    {step === 'summary' && <>
      <div className="lesson-tile">
        <b>{summary.correct} of {summary.answered} correct</b>
        <ul aria-label="Results by skill" className="lesson-skills">
          {Object.entries(summary.skills).map(([topic, counts]) =>
            <li key={topic}>{topic}: {counts.correct} of {counts.answered}</li>)}
        </ul>
      </div>
      {lesson.questions.filter(q => summary.missed.includes(q.id)).map(q => action('Review '+q.topic,'review',false,q.id))}
      {action('Choose a subject','home',summary.missed.length > 0)}
    </>}
  </main>;
}
