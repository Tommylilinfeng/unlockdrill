// The installed app uses the same WKWebView origin as the earlier Capacitor build.
// SwiftUI owns the visible screens. Only account operations and legacy data cross here.
import { currentAccount, signIn, signOut, signUp, supabase } from './account';
import { adoptGuestProgress, syncProgress } from './progress';

function stored(key: string) {
  try { return localStorage.getItem(key); } catch { return null; }
}
function parsed(key: string) {
  try { return JSON.parse(stored(key) ?? 'null'); } catch { return null; }
}

const service = {
  async state() {
    const client = supabase();
    const session = client ? (await client.auth.getSession()).data.session : null;
    return {
      configured: Boolean(client),
      email: session?.user.email ?? null,
      userID: session?.user.id ?? null,
      plan: parsed('unlockdrill.fieldClub.plan.v1'),
      old: ['Math', 'Reading and Writing'].map(subject => ({
        subject, score: stored('unlockdrill.lastLesson.' + subject),
        checkpoint: parsed('unlockdrill.savedLesson.v1.' + subject),
      })),
    };
  },
  async authenticate(register: boolean, email: string, password: string) {
    const result = register ? await signUp('', email, password) : await signIn(email, password);
    if (result.ok && result.account) {
      adoptGuestProgress(result.account.email);
      await syncProgress();
    }
    return result;
  },
  async logout() {
    await signOut();
    return currentAccount() === null;
  },
};
Object.assign(window, { unlockDrillService: service });
