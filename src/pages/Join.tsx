import { useEffect, useRef, useState, type FormEvent } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { currentAccount, signUp } from '../lib/account';
import { adoptGuestProgress, syncProgress, ACCOUNTS } from '../lib/progress';
import { recordAmplitude } from '../lib/amplitude';
import { useSignupStart } from '../lib/useSignupStart';
import { useTitle } from '../lib/useTitle';
import './Join.css';

const subjects = [
  { key: 'reading', name: 'Reading and Writing', detail: 'Words in context and transitions', friend: 'finch' },
  { key: 'math', name: 'Math', detail: 'Linear equations and slope', friend: 'dot' },
] as const;
const paces = [2, 3, 5] as const;
const planKey = 'unlockdrill.fieldClub.plan.v1';
const canRegister = Boolean(import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_ANON_KEY);
const art = (friend: string) => import.meta.env.BASE_URL + 'field-club/' + friend + '.svg';

function loadPlan(): { subject?: string; days?: number } {
  try { return JSON.parse(window.localStorage.getItem(planKey) ?? '{}') || {}; }
  catch { return {}; }
}

export default function Join() {
  const [params] = useSearchParams();
  const [initial] = useState(loadPlan);
  const deepLink = params.get('subject');
  const [subject, setSubject] = useState(subjects.find(s => s.key === deepLink) ?? subjects.find(s => s.key === initial.subject));
  const [days, setDays] = useState(paces.find(d => d === initial.days));
  const [step, setStep] = useState(0);
  const startSignup = useSignupStart();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [adult, setAdult] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [sent, setSent] = useState(false);
  const heading = useRef<HTMLHeadingElement>(null);
  const ageBox = useRef<HTMLInputElement>(null);
  const nav = useNavigate();
  const signedIn = currentAccount();
  const lesson = '/lesson?step=question' + (subject?.key === 'math' ? '&subject=math' : '');
  const title = sent ? 'Check your inbox' : ['Where shall we start?', 'Set your practice pace', signedIn ? 'Your first lesson is ready' : 'Join the Field Notes Club'][step];
  useTitle(title + ' · UnlockDrill');
  useEffect(() => { heading.current?.focus({ preventScroll: true }); window.scrollTo(0, 0); }, [step, sent]);

  function move(next: number) { setError(''); setStep(next); }
  function savePlan() {
    try { window.localStorage.setItem(planKey, JSON.stringify({ subject: subject?.key, days })); } catch { /* Guest practice still works. */ }
  }
  function start() {
    if (!adult) { setError('Confirm that you are 18 or older to start.'); ageBox.current?.focus(); return; }
    savePlan(); nav(lesson);
  }
  async function register(e: FormEvent) {
    e.preventDefault();
    if (!adult || busy || !canRegister) return;
    setBusy(true); setError('');
    try {
      const result = await signUp('', email, password);
      if (!result.ok) { setError(result.error); return; }
      recordAmplitude(result.account ? 'sign_up' : 'signup_pending');
      setPassword(''); savePlan();
      if (!result.account) { setSent(true); return; }
      adoptGuestProgress(result.account.email);
      await syncProgress(); nav(lesson);
    } catch { setError('We couldn’t finish connecting. Check your connection or start as a guest.'); }
    finally { setBusy(false); }
  }

  return <main className="fc-join">
    <header className="fc-join-top">
      <Link to="/" className="fc-join-brand"><img src={art('pip')} alt="" />UnlockDrill</Link>
      <Link to="/" className="fc-join-exit" aria-label="Exit setup">×</Link>
    </header>
    <div className="fc-join-layout">
      <aside className="fc-guide" aria-label="Your field guide">
        <div className="fc-guide-art"><img src={art(step === 1 ? 'dot' : 'pip')} alt={step === 1 ? 'Dot the compass' : 'Pip the backpack'} /></div>
        <p className="fc-guide-says">{sent ? 'See you back at camp!' : [
          'I’m Pip! Let’s find your first trail.',
          'A little practice goes a long way.',
          'Ready when you are!',
        ][step]}</p>
      </aside>
      <section className="fc-join-panel">
        <div className="fc-join-progress">
          <button type="button" disabled={busy || sent} aria-label="Go back" onClick={() => step === 0 ? nav('/') : move(step - 1)}>←</button>
          <progress value={step + 1} max={3} aria-label="Setup progress" />
          <span>{step + 1} / 3</span>
        </div>
        <h1 ref={heading} tabIndex={-1}>{title}</h1>
        {step === 0 && <>
          <p>Choose your first SAT subject. You can switch after your lesson.</p>
          <div className="fc-options" role="group" aria-label="First subject">{subjects.map(s =>
            <button className="fc-pick" type="button" aria-pressed={subject?.key === s.key} key={s.key} onClick={() => setSubject(s)}>
              <img src={art(s.friend)} alt="" /><span><strong>{s.name}</strong><small>{s.detail}</small></span><i aria-hidden="true">{subject?.key === s.key ? '✓' : ''}</i>
            </button>)}</div>
          <button type="button" className="fc-next" disabled={!subject} onClick={() => move(1)}>Continue</button>
        </>}
        {step === 1 && <>
          <p>How many days a week would you like to practice?</p>
          <div className="fc-options" role="group" aria-label="Weekly practice goal">{paces.map((d, i) =>
            <button className="fc-pick" type="button" aria-pressed={days === d} key={d} onClick={() => setDays(d)}>
              <span className="fc-day-symbol" aria-hidden="true">{['✦','✹','☀'][i]}</span><span><strong>{d} days a week</strong><small>{['An easy start','A steady rhythm','A weekday habit'][i]}</small></span><i aria-hidden="true">{days === d ? '✓' : ''}</i>
            </button>)}</div>
          <button type="button" className="fc-next" disabled={!days} onClick={() => move(2)}>Continue</button>
        </>}
        {step === 2 && (sent ? <>
          <p>Open the confirmation link sent to <b>{email.trim()}</b>, then sign in to start your lesson.</p>
          <Link className="fc-next" to={'/signin?next=' + encodeURIComponent(lesson)}>Continue to sign in</Link>
          <button type="button" className="fc-quiet" onClick={start}>Practice as a guest</button>
        </> : <>
          <p className="fc-pass"><strong>{subject?.name}</strong> · {days} days a week</p>
          <form onSubmit={register}>
            {!signedIn && <div className="fc-join-fields" onChange={canRegister ? startSignup : undefined}>
              <label>Email<input type="email" autoComplete="email" required value={email} onChange={e => setEmail(e.target.value)} /></label>
              <label>Password<input type="password" autoComplete="new-password" minLength={8} required placeholder="At least 8 characters" value={password} onChange={e => setPassword(e.target.value)} /></label>
            </div>}
            <label className="fc-age"><input ref={ageBox} type="checkbox" required checked={adult} onChange={e => { setAdult(e.target.checked); setError(''); }} />I’m 18 or older.</label>
            {error && <p role="alert" className="fc-join-error">{error}</p>}
            {!signedIn && <>
              {!canRegister && <p className="fc-offline">Account signup is unavailable on this build. You can start your lesson as a guest.</p>}
              <button type="submit" disabled={busy || !canRegister} className="fc-next">{busy ? 'Creating account…' : 'Create account'}</button>
            </>}
            <button type="button" disabled={busy} className={signedIn || !canRegister ? 'fc-next' : 'fc-quiet'} onClick={start}>{signedIn ? 'Start my lesson' : 'Start as a guest'}</button>
          </form>
          {ACCOUNTS && !signedIn && canRegister && <p className="fc-signin">Already a member? <Link onClick={savePlan} to={'/signin?next=' + encodeURIComponent(lesson)}>Sign in</Link></p>}
          <Link className="fc-privacy" to="/privacy">Privacy</Link>
        </>)}
      </section>
    </div>
  </main>;
}
