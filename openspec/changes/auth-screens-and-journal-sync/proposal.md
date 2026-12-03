## Why

The owner found the sign-in and account screens weak and asked for screens in the style of the best learning apps, with an educational, Duolingo-like feel. The required account also needs a real purpose: App Store guideline 5.1.1(v) allows a required login only for significant account-based features, and the native journal stayed on the phone.

The design follows a research brief that combines Duolingo screen captures (third-party libraries), Apple's Human Interface Guidelines on managing accounts, and Baymard/NN/g form research. No usability test with students has been run.

## What Changes

- The welcome screen has **Get started** and **I already have an account** as separate chunky buttons.
- Sign-up ("Save your trail") and sign-in ("Welcome back") are full-screen pages with these features:
  - a guide character with a speech bubble saying why the account helps;
  - labels above the fields, a show/hide password toggle, and a live "8 or more characters" check;
  - an "I’m 13 or older" checkbox;
  - errors shown under the field they belong to, announced to VoiceOver;
  - a main button that stays tappable;
  - "Forgot password?", and a check-your-inbox state.
- Password reset sends an email; the link opens a new `/reset` page on unlockdrill.com to choose a new password.
- The native notebook (plan, finished lessons, checkpoints) syncs to the account under `native` in `user_progress.data`. Website progress writes now merge into that row instead of replacing it.
- `scripts/ios-release.sh` and `ios/ExportOptions.plist` archive and upload to App Store Connect.
