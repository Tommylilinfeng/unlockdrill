// Only a public ingestion key belongs in Vite. Never use an Amplitude secret here.
const key = import.meta.env?.VITE_AMPLITUDE_API_KEY?.trim();
const region = import.meta.env?.VITE_AMPLITUDE_REGION || 'US';
const endpoint = region === 'EU' ? 'https://api.eu.amplitude.com/2/httpapi' :
  region === 'US' ? 'https://api2.amplitude.com/2/httpapi' : '';
export const amplitudeConfigured = Boolean(key && endpoint && import.meta.env?.MODE !== 'ios');
const permissionKey = 'unlockdrill.amplitude.tab.v1';
const events = new Set([
  'signup_started', 'signup_pending', 'sign_up',
  'practice_shown', 'practice_answered', 'practice_skipped', 'practice_paused',
  'lesson_home', 'lesson_question', 'lesson_feedback', 'lesson_summary', 'lesson_review', 'lesson_resume',
]);

function tabId() {
  if (!amplitudeConfigured) return null;
  try {
    const id = window.sessionStorage.getItem(permissionKey);
    return id && /^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$/i.test(id) ? id : null;
  } catch { return null; }
}

export function amplitudeEnabled() { return Boolean(tabId()); }

export function setAmplitudeEnabled(enabled: boolean) {
  if (!amplitudeConfigured) return false;
  try {
    if (enabled) window.sessionStorage.setItem(permissionKey, crypto.randomUUID());
    else window.sessionStorage.removeItem(permissionKey);
    return amplitudeEnabled() === enabled;
  } catch { return false; }
}

// Deliberately accepts no event parameters. Never forward GA or Supabase payloads.
export function recordAmplitude(name: string) {
  if (!events.has(name)) return;
  const device_id = tabId();
  if (!device_id) return;
  try {
    const live = import.meta.env.PROD && window.location.hostname === 'unlockdrill.com';
    const event = {
      device_id, event_type: name, time: Date.now(), insert_id: crypto.randomUUID(),
      event_properties: { environment: live ? 'production' : 'qa' },
    };
    void fetch(endpoint, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      credentials: 'omit', referrerPolicy: 'no-referrer', keepalive: true,
      body: JSON.stringify({ api_key: key, events: [event] }),
    }).catch(() => {});
  } catch { /* A blocked request must never interrupt practice or sign-up. */ }
}
