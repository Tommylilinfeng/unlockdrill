## Why

Tapping the shield's "Get my question" notification often opened UnlockDrill without a question. The app held an in-memory copy of the blocking state and wrote it back on every refresh, so it never saw the request the shield extension saved, and erased it. The owner also asked for blocking at set times (not only "always on" plus 1 or 4 hour pauses), more control over unlocking, and for blocking to be offered during account creation, since it is the core of the product.

Evidence: none collected for schedules or onboarding placement. That students want time-based blocking, and that a setup invite right after sign-up raises adoption without feeling pushy, are hypotheses.

## What Changes

- Fix: every blocking change starts from the saved App Group state. A notification delegate opens the question whenever the notification is tapped, including on a cold start, without the 10-minute limit. The question is shown as an overlay, so it can't collide with an open sheet or lesson.
- Block times: blocking runs all the time, or only inside repeating block times the student sets (name, days, start, end; overnight allowed; at least 15 minutes; up to 8). Presets: School nights, School day, Bedtime, Weekend mornings.
- Unlocking: open apps for 15, 20, 30, 45, 60, 90 or 120 minutes; 1, 2 or 3 questions per unlock. Skip stays on every question, and any answer counts.
- Pause: 1 hour, 4 hours, or until a chosen time (15 minutes to 7 days).
- Shield copy explains the notification step. When notifications are off, the shield says to open UnlockDrill instead, and Settings shows a way to turn them back on.
- Onboarding: after the account is created, a success haptic and short "Account created" state, then a three-step blocking setup (why, Screen Time permission, apps and times, confirmation). "Not now" is visible on every step; blocking stays opt-in.

## Impact

- `BlockState` gains `scheduled`, `schedules`, `questionsPerUnlock`, `notificationsAllowed`, all decoded with `decodeIfPresent`, so saved state from earlier builds still loads.
- One DeviceActivity monitor per active block time (system limit is 20 per app).
- No new entitlements, permissions or data collection. Schedules stay on the device like the rest of the blocking state.
