import { AmplitudeChoice } from '../components/AmplitudeChoice';
import { Shell } from '../components/Shell';
import { useTitle } from '../lib/useTitle';

export default function Privacy() {
  useTitle('Privacy: UnlockDrill');
  return (
    <Shell>
      <div className="wrap narrow page-head">
        <h1>Privacy</h1>
        <p className="lead">UnlockDrill is a student project from Columbia’s Startup Studio. Here’s exactly what it collects.</p>
      </div>
      <div className="wrap narrow prose">
        <h2>Who it’s for</h2>
        <p>The UnlockDrill iPhone app is for people 13 and over. This website’s signup is for people 18 and over. We don’t knowingly collect personal information from children under 13. If you think a child under 13 has an account, ask us and we’ll delete it.</p>
        <AmplitudeChoice />
        <h2>What we collect</h2>
        <ul className="group">
          <li className="grow"><div><p className="grow-title">Your account, if you make one</p><p className="grow-sub">Your name, email and password, through Supabase Auth. Passwords are stored hashed by Supabase; we never see them. On this website an account is optional: single questions work without one, and the diagnostic needs one so its results are saved. The iPhone app needs an account to practice.</p></div></li>
          <li className="grow"><div><p className="grow-title">Lessons on this device</p><p className="grow-sub">Your weekly goal and last subject scores stay on this device. Save and exit also keeps your question IDs and choices here so you can resume from Practice. Finishing the lesson clears that saved checkpoint.</p></div></li>
          <li className="grow"><div><p className="grow-title">Your practice history, when signed in</p><p className="grow-sub">Which questions you answered, the topic, whether you got them right, any mistake tags you chose, your diagnostic result, and your invite code. It’s saved to your account so your profile works on any device. Only you can read it.</p></div></li>
          <li className="grow"><div><p className="grow-title">Earlier waitlist signups</p><p className="grow-sub">If you joined the old waitlist, we kept your email, the page you signed up on, and where you came from (link tags and referrer), to email you once.</p></div></li>
          <li className="grow"><div><p className="grow-title">Question activity</p><p className="grow-sub">Whether a question was shown, answered, skipped, or paused, which one, and how long it took. It’s linked to a random ID on your phone, not your name or email.</p></div></li>
          <li className="grow"><div><p className="grow-title">Page visits</p><p className="grow-sub">When Google Analytics is enabled, lesson visits identify the step reached, such as a question, results or mistake review. Your selected answer stays in this browser.</p></div></li>
        </ul>
        <h2>What stays on your phone</h2>
        <p>The app you chose, how often, whether you paused, and which questions you’ve seen. If you’re not signed in, your practice history stays here too.</p>
        <h2>App blocking in the iPhone app</h2>
        <p>If you turn on app blocking, Apple’s Screen Time asks for your permission first. UnlockDrill then receives private tokens for the apps you pick, never their names, and never how long or how often you use them. Your choices, your unlock windows and your pauses stay on your iPhone and are never sent to us. The notification that opens your question is created on your phone. You can turn blocking off in the app, or remove UnlockDrill’s access in iPhone Settings › Screen Time.</p>
        <h2>Deleting your data</h2>
        <p>In the iPhone app, go to Settings › Delete account. That deletes your account, the practice history saved with it, and any waitlist email under the same address right away. You can also ask us and we’ll do the same. Deleting the app removes everything it kept on your phone.</p>
      </div>
    </Shell>
  );
}
