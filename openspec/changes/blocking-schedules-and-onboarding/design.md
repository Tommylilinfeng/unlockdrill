## Context

Builds on `screen-time-app-blocking`. The app and three extensions share one `BlockState` in App Group defaults; every reader recomputes "should this be shielded now" from that state.

## Decisions

- **Always reload before writing.** `BlockStore.update` loads the saved state, applies the change and saves. The extensions write `requestedAt`, `notifiedAt` and expire windows, so an in-memory copy is never trusted.
- **Notification tap is the signal.** `QuestionNotifications` (set as the `UNUserNotificationCenter` delegate before launch finishes) saves `requestedAt` and posts `.unlockDrillAsk`. The 10-minute rule remains only for the case where the student opens UnlockDrill from the Home Screen instead of the notification.
- **Shield can't open the app.** Apple's `ShieldActionResponse` only offers close, defer and none. Apple DTS confirms there is no supported way to open the parent app from a shield; apps that appear to do it use private API and risk rejection under 2.5.1. The notification stays.
- **Block times are derived, not toggled.** `shouldShield` adds `inBlockTime`. Each active block time is a daily repeating `DeviceActivitySchedule` with hour and minute only. The monitor extension's `intervalDidStart` and `intervalDidEnd` both just recompute, judging the state one minute ahead, because the system can call a moment early. Weekdays are checked in `BlockSchedule.contains`, so one monitor covers all chosen days; an overnight block belongs to the day it starts.
- **Onboarding placement.** Apple's onboarding guidance and common permission-priming practice: explain the value on a custom screen first, then trigger the system prompt, and ask at the moment of need. Blocking is the product's core, so the invite follows account creation directly, while "Not now" stays visible (AGENTS.md: user control, opt-in). Notification permission is requested when blocking is turned on, with the reason shown on the same screen.
- **Celebration is light.** A success haptic and a small animated badge, no screen that must be dismissed (AGENTS.md: no compulsory celebration). All motion respects Reduce Motion.

## Alternatives considered

- **Shortcuts automation ("When app is opened" → open UnlockDrill),** as one sec does. It skips the notification but needs one automation per app, set up by hand in Shortcuts (iOS 27 adds an import flow), runs only while that automation is on, and loops unless the intent checks the unlock window. Worth a separate change as an optional "faster unlock" mode.
- **Interactive widget or Control Center control** that shows the question and unlocks from an App Intent, so students can "pre-earn" a window without the shield. Separate change.
- **Time Sensitive notifications** so the banner breaks through Focus. Needs the Time Sensitive capability on the ShieldAction target and new provisioning; left for the owner.

## Risks

- Screen Time authorization, shields and DeviceActivity do not run in Simulator. Schedules, the notification handoff and the onboarding permission steps are untested on a device.
- Whether DeviceActivity reliably calls back for a daily interval whose end is earlier than its start (overnight) is untested. Opening UnlockDrill always reapplies the correct shields.
- DST days shift a block time computed from midnight by an hour in `nextStart`; only the status line uses it.
