import { useEffect, useState, type FormEvent } from 'react';
import { Link } from 'react-router-dom';
import { Shell } from '../components/Shell';
import { Buddy } from '../components/Logo';
import { supabase, updatePassword } from '../lib/account';
import { useTitle } from '../lib/useTitle';

const MIN_PASSWORD = 8;

/** Landing page for the reset email. Supabase signs the visitor in from the link, then they choose a new password. */
export default function ResetPassword() {
  useTitle('Choose a new password: UnlockDrill');
  // null while the link's session loads; false when there is no recovery session (or no Supabase).
  const [ready, setReady] = useState<boolean | null>(() => supabase() ? null : false);
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState(false);

  useEffect(() => {
    const sb = supabase();
    if (!sb) return;
    const { data } = sb.auth.onAuthStateChange(event => { if (event === 'PASSWORD_RECOVERY') setReady(true); });
    // The link's session may already be stored by the time this runs.
    void sb.auth.getSession().then(({ data: s }) => setReady(r => r ?? Boolean(s.session)));
    return () => data.subscription.unsubscribe();
  }, []);

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (password.length < MIN_PASSWORD) { setError(`Use at least ${MIN_PASSWORD} characters.`); return; }
    setBusy(true); setError(null);
    const res = await updatePassword(password);
    setBusy(false);
    if (!res.ok) { setError(res.error ?? 'Couldn’t save that password. Try again.'); return; }
    setDone(true);
  }

  return (
    <Shell>
      <div className="wrap auth">
        <Buddy size={64} />
        {done ? (
          <>
            <h1>Password updated.</h1>
            <p className="lead">Go back to the UnlockDrill app and sign in with your new password.</p>
            <Link className="btn btn-block" to="/signin">Sign in on the web</Link>
          </>
        ) : ready === false ? (
          <>
            <h1>This link has expired.</h1>
            <p className="lead">Reset links work once and expire after an hour. In the app, choose Forgot password? to get a new one.</p>
          </>
        ) : (
          <>
            <h1>Choose a new password.</h1>
            <form onSubmit={submit} noValidate>
              <div className="group fields">
                <div className="frow">
                  <label htmlFor="rp-password">New password</label>
                  <input id="rp-password" type="password" autoComplete="new-password" value={password}
                    aria-describedby="rp-help rp-error" onChange={e => { setPassword(e.target.value); setError(null); }} />
                </div>
              </div>
              <p id="rp-help" className="gfoot">At least {MIN_PASSWORD} characters.</p>
              <p id="rp-error" className="err" role="alert">{error}</p>
              <button type="submit" className="btn btn-block btn-big" disabled={busy || ready === null}>{busy ? 'One moment…' : 'Save password'}</button>
            </form>
          </>
        )}
      </div>
    </Shell>
  );
}
