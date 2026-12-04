# App Store readiness

Researched December 2, 2026 against Apple's App Review Guidelines (updated October 16, 2026), developer documentation and the Apple Developer Program License Agreement (DPLA). Status reflects branch `ios/app-blocking`. Nothing here has been tested by submitting a build.

## Done in code

| Requirement | Source | Where |
| --- | --- | --- |
| Account deletion starts in the app and deletes the account record and its data, not just deactivates it | Guideline 5.1.1(v); [Offering account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app/) | Settings › Delete account; `src/lib/iosServices.ts`; `delete_own_account()` in `supabase/schema.sql` |
| Privacy policy link inside the app | 5.1.1(i) | Settings › Privacy policy (unlockdrill.com/privacy) |
| Privacy policy explains Screen Time handling and deletion | 5.1.1(i) | `src/pages/Privacy.tsx` |
| Privacy manifest for every executable, with required-reason codes for UserDefaults (CA92.1 own data, 1C8F.1 App Group) | [Required reason API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api) | `ios/App/App/PrivacyInfo.xcprivacy`, one per extension. Capacitor 8.6.3 ships its own. |
| Screen Time data stays on the device, never used for ads or shared | DPLA 3.3.3(P) | `ios/App/Shared/BlockShared.swift` (App Group only, no network) |
| No forced permissions; practice works if Screen Time or notifications are declined | 5.1.1(iv) | Blocking is opt-in; notification permission is asked when blocking is turned on |
| Journal and progress sync to the account, so the required sign-in has a real purpose | 5.1.1(v) | `TrailStore.pullJournal` / `schedulePush`, stored under `native` in `user_progress.data` |
| Password reset available from sign-in | 2.1 (a locked-out reviewer can't continue) | "Forgot password?" → email → unlockdrill.com/reset |
| Minimum age 13, confirmed at signup; no 18+ gate in the app | 2.3.6, 5.1.4; COPPA (under 13) | `FieldAccount` ("I’m 13 or older"), privacy page |
| Never trap the user | 2.5.9; AGENTS.md | Shield "Close", question "Not now" and "Skip", pause, turn off |
| Trademark notice in the app | 5.2.1; [College Board guidelines](https://privacy.collegeboard.org/copyright-trademark/guidelines) | Settings footer |
| Export compliance flag | [Encryption export](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations) | `ITSAppUsesNonExemptEncryption = NO` in Info.plist |
| Only real device capabilities | Info.plist reference | `UIRequiredDeviceCapabilities = arm64` (was `armv7`) |
| iPhone-only, portrait | 2.4.1 | `TARGETED_DEVICE_FAMILY = 1`. The app still runs on iPad in compatibility mode and must work there. |
| iOS 16 minimum (needed for `.individual` Screen Time authorization) | FamilyControls docs | Project and Podfile |
| 1024 px icon without alpha | Upload validation (ITMS-90717) | Checked: `hasAlpha: no` |

## Owner actions before TestFlight or App Store

1. **Register identifiers.** Signing with team `YK6DF4Z4JA` will create `com.unlockdrill.app`, `.ShieldConfiguration`, `.ShieldAction`, `.ActivityMonitor` and App Group `group.com.unlockdrill.app`. Development builds on your own iPhone work without approval.
2. **Request the Family Controls distribution entitlement** as Account Holder at <https://developer.apple.com/contact/request/family-controls-distribution> for the app and each extension bundle ID. Apple's docs ask for one request per extension. A DTS engineer said in April 2026 that approval is now per team, but filing all four is the safe choice. Apple publishes no timeline; forum reports range from a day to more than two weeks. Without it, an App Store distribution profile can't include the entitlement.
3. **Run `delete_own_account()`** from `supabase/schema.sql` in the Supabase SQL editor, then test deletion with a throwaway account.
4. **Add a contact address** to the privacy page for deletion requests. It still has none.
5. **Age rating.** The app is for ages 13 and up (owner decision, December 2, 2026).
   - Apple's rating describes content, not your minimum age. Answer the questionnaire honestly (2.3.6). Original SAT questions with no mature content, no user-to-user chat and no web browsing will likely rate 4+ or 9+.
   - State "for ages 13 and up" in the description.
   - **Check the course rule:** `src/config/exam.ts` says the course bars collecting data from minors. Accounts from 13–17-year-olds collect their emails, so confirm with the instructor first.
   - Get legal advice on minors' data: EU consent ages run up to 16, and state age-assurance laws (Texas SB2420, Utah) may require Apple's Declared Age Range API.
6. **Account required.** Guideline 5.1.1(v) allows a required login only for "significant account-based features". The journal and progress now sync to the account and come back on a new phone, so say that in the review notes. Also add `https://unlockdrill.com/reset` to Supabase › Authentication › URL Configuration › Redirect URLs, or reset links fall back to the Site URL and won't open the reset form.
7. **App Store Connect metadata:**
   - Keep "SAT" out of the app name and icon (4.1(c), 2.3.7). Use it descriptively in the subtitle or description, with the College Board notice.
   - Describe it as a focus and productivity tool that uses Screen Time (2.5.1, DPLA 3.3.3(P)).
   - Privacy label: Email Address and User ID, linked to the user, used for App Functionality, no tracking. Add Product Interaction if lesson progress syncs to Supabase. Screen Time selections are not collected.
   - Privacy policy URL, support URL, iPhone screenshots.
8. **Review notes (4,000-byte limit):**
   - An account is required. Use the demo account `demo@unlockdrill.com` (password kept outside the repo; ask Kushaan) in App Review Information, and say the account syncs the journal across devices.
   - Steps: create an account, and the app invites you to set up blocking (or later: Settings › App blocking) › Allow Screen Time access › Choose apps › pick All the time or a block time › Turn on blocking › open a blocked app › Send my question › tap the notification › answer or skip › the app opens for the window.
   - Blocking can run all the time or only during repeating block times the student sets (days, start and end). All of it stays on the device.
   - Where to find pause and turn off.
   - State that Screen Time data never leaves the device.
   - Attach a screen recording from a real iPhone, since Screen Time doesn't run in Simulator.
9. **Build with Xcode 26 / iOS 26 SDK**, required for uploads since April 28, 2026. This Mac has Xcode 26.3.

## Not verified

- Shield, notification handoff and re-blocking on a real device.
- Repeating block times (including overnight ones) starting and stopping on a real device while the app is closed.
- Whether extensions still need separate entitlement requests.
- How `.individual` authorization behaves for under-18 accounts in Family Sharing.

## Uploading to App Store Connect

Status on December 3, 2026: Family Controls (Distribution) is approved, the App Store Connect app record exists, and builds 1.0 (202612030003) and 1.0 (202612030013, fixes unreadable primary buttons on iOS 18) were uploaded from branch `ios/auth-and-sync` with `scripts/ios-release.sh`'s device-free route. Build 1.0 (202612031648), with block times, the notification handoff fix and the blocking invite after sign-up, was uploaded from `main` at 88ef6db the same way; it has not yet been tested on a phone. The signed app and all three extensions carry Family Controls and the App Group.

One-time setup (owner, done):

1. Request **Family Controls (Distribution)** for `com.unlockdrill.app`, `.ShieldConfiguration`, `.ShieldAction` and `.ActivityMonitor` at <https://developer.apple.com/contact/request/family-controls-distribution>. Say it is a self-control app: students pick their own apps to block, and one SAT question unlocks them for a set time; no data leaves the device.
2. In [App Store Connect](https://appstoreconnect.apple.com) › Apps › **+** › New App: iOS, name (not "SAT …"; see the trademark row above), primary language, bundle ID `com.unlockdrill.app`, SKU such as `unlockdrill-ios`.
3. Optional for uploading, needed for testing: run the app on an iPhone from Xcode. The release script signs at export, so it doesn't need a registered device; only Xcode's **Product › Archive** route does.

Each upload, after approval:

```sh
scripts/ios-release.sh          # build number defaults to the current date and time
```

Or in Xcode: choose **Any iOS Device**, then **Product › Archive**, then in the Organizer **Distribute App › App Store Connect › Upload**.

Then in App Store Connect: wait for processing, answer export compliance (already answered by `ITSAppUsesNonExemptEncryption`), add internal testers under **TestFlight**, and test on real phones. When it's ready, fill in the version page (screenshots, description, privacy label, age rating, review notes from step 8 above) and **Submit for Review**.
