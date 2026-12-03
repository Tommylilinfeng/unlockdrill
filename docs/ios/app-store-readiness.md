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
5. **Decide the audience (owner decision).** The app says "adults 18 and over", but SAT students are mostly 16 or 17. Answer Apple's age rating questionnaire honestly (2.3.6). Either keep the 18+ positioning in all metadata, or plan for minors (5.1.4, COPPA, and state age-assurance laws such as Texas SB2420). Get legal advice before the second option.
6. **App Store Connect metadata:**
   - Keep "SAT" out of the app name and icon (4.1(c), 2.3.7). Use it descriptively in the subtitle or description, with the College Board notice.
   - Describe it as a focus and productivity tool that uses Screen Time (2.5.1, DPLA 3.3.3(P)).
   - Privacy label: Email Address and User ID, linked to the user, used for App Functionality, no tracking. Add Product Interaction if lesson progress syncs to Supabase. Screen Time selections are not collected.
   - Privacy policy URL, support URL, iPhone screenshots.
7. **Review notes (4,000-byte limit):**
   - Guest mode works, so no account is needed. Provide a demo account anyway for the account and deletion flow.
   - Steps: Settings › App blocking › Allow Screen Time access › Choose apps › Block these apps › open a blocked app › Get my question › tap the notification › answer or skip › the app opens for the window.
   - Where to find pause and turn off.
   - State that Screen Time data never leaves the device.
   - Attach a screen recording from a real iPhone, since Screen Time doesn't run in Simulator.
8. **Build with Xcode 26 / iOS 26 SDK**, required for uploads since April 28, 2026. This Mac has Xcode 26.3.

## Not verified

- Shield, notification handoff and re-blocking on a real device.
- Whether extensions still need separate entitlement requests.
- How `.individual` authorization behaves for under-18 accounts in Family Sharing.
