import { useState } from 'react';
import { amplitudeConfigured, amplitudeEnabled, setAmplitudeEnabled } from '../lib/amplitude';

export function AmplitudeChoice() {
  const [enabled, setEnabled] = useState(amplitudeEnabled);
  const [error, setError] = useState(false);
  if (!amplitudeConfigured) return null;

  const enableLabel = import.meta.env.DEV
    ? 'Enable Amplitude for this QA session'
    : 'I’m 18 or older. Enable Amplitude for this tab';

  function toggle() {
    setError(!setAmplitudeEnabled(!enabled));
    setEnabled(amplitudeEnabled());
  }

  return (
    <section aria-labelledby="amplitude-title">
      <h2 id="amplitude-title">Optional practice analytics</h2>
      <p>If you’re 18 or older, you can help us see where people stop during signup or practice.
        For this tab, Amplitude receives a random ID, the time and the steps you reach,
        including whether you submitted an answer, skipped or paused. We leave out your answers, account details
        and the apps you choose. Like other web services, Amplitude receives your IP address when you connect.</p>
      <p>Turning this off clears the ID and stops future reports. You can practice either way.</p>
      <button className="btn btn-quiet" type="button" role="switch" aria-checked={enabled}
        onClick={toggle}>
        {enabled ? 'Turn off Amplitude' : enableLabel}
      </button>
      <p role="status">{error ? 'Couldn’t save your choice. Check your browser’s storage settings.' :
        enabled ? 'Amplitude is on for this tab.' : 'Amplitude is off.'}</p>
    </section>
  );
}
