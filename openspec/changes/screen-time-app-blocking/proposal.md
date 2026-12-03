## Why

The iPhone app only linked to the web Shortcuts setup, which redirects through a Shortcut automation and cannot actually stop an app from opening. The owner asked for real blocking like Brick: the student picks apps, and those apps stay closed until they meet one SAT question. Apple's Screen Time frameworks (FamilyControls, ManagedSettings, DeviceActivity) are the supported way to do that.

Evidence: none collected yet for native blocking. Whether students keep blocking on, and whether one question per unlock is the right cost, are hypotheses. This change does not reuse ErrorJournal or tutoring evidence.

## What Changes

- The student authorizes Screen Time for themselves (`.individual`), picks apps, categories or websites with Apple's picker, and turns blocking on.
- Opening a blocked app shows an UnlockDrill shield. "Get my question" posts a local notification and leaves a pending request, so opening UnlockDrill goes straight to one question. "Close" leaves the app.
- Any answer, or a visible skip, opens the chosen apps for 15, 30 or 60 minutes (the student's choice). A DeviceActivity monitor extension blocks them again when the window ends.
- Pause for 1 or 4 hours, resume, and turn off are always available in Settings.
- The web Shortcut link is removed from the native Settings. The web /setup flow is unchanged.
- App Store readiness: in-app account deletion, privacy manifests for the app and each extension, privacy policy link, College Board trademark notice, export-compliance flag, arm64 capability, iPhone-only portrait target, iOS 16 minimum.

## Impact

- New targets: ShieldConfiguration, ShieldAction and ActivityMonitor app extensions, plus an App Group (`group.com.unlockdrill.app`).
- Requires Apple's Family Controls distribution entitlement for the app and each extension before TestFlight or App Store builds (owner action).
- Supabase needs `public.delete_own_account()` from `supabase/schema.sql` before deletion works (owner action).
