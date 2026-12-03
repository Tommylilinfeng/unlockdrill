## Why

The owner asked on December 2, 2026 that the iPhone app not be usable as a guest, and that it not be limited to adults 18+. Most SAT students are 16 or 17.

No user evidence supports requiring accounts; this is an owner decision. Whether students drop off at a required signup is untested.

## What Changes

- The iPhone app requires an account. Onboarding ends with "Create account" or "I already have an account"; "Start as a guest" and "Continue as a guest" are removed. Signing out or deleting the account returns to onboarding and turns app blocking off.
- The app's age confirmation is "I’m 13 or older" (was 18). Copy in the app says "ages 13 and up".
- The privacy page says the app is for 13+ and website signup stays 18+.

## Impact

- Collects email addresses from 13–17-year-olds. `src/config/exam.ts` records a course rule against collecting minors' data; the team must confirm before release.
- App Store guideline 5.1.1(v) review risk, because native lessons are stored only on the device (see `docs/ios/app-store-readiness.md`).
- Website signup (`Join`, `SignIn`, footer) is unchanged and still 18+.
