## Context

Screen Time APIs run partly in extensions the system launches on its own schedule, so the app and three extensions share one `BlockState` (JSON in App Group defaults, `ios/App/Shared/BlockShared.swift`). Every writer saves state before it moves shields or schedules, and every reader recomputes "should this be shielded now" from that state instead of trusting which callback fired.

## Decisions

- **Shield to app handoff.** A shield cannot open another app. The ShieldAction extension stores `requestedAt` and posts a local notification, then closes the blocked app. When UnlockDrill comes to the front within 10 minutes of that request, it presents the question. This still works if notifications are denied (the student opens UnlockDrill themselves).
- **Re-blocking.** `DeviceActivityCenter` monitors a one-off schedule that ends when the unlock window or pause ends; `intervalDidEnd` in the ActivityMonitor extension reapplies shields. DeviceActivity rejects intervals under 15 minutes, so windows are 15, 30 or 60 minutes and pauses are 1 or 4 hours. Stopping a schedule also calls `intervalDidEnd`, so the extension keeps any window that still has more than a minute left.
- **Named store.** Shields live in `ManagedSettingsStore(named: "unlockdrill.blocked")` so turning off clears only UnlockDrill's settings.
- **Skip is visible.** AGENTS.md requires visible skip and no required correct answer. Blocking adds the moment of friction; it is not a lock that can only be opened by a right answer. Whether a strict mode is wanted is a product decision for the team.
- **Data.** Tokens and windows never leave the device (required by the Apple Developer Program License Agreement 3.3.3(P) for Screen Time data). The unlock answer is saved to the on-device journal like any lesson.

## Risks

- Screen Time authorization and shields do not run in Simulator. Device behavior is untested.
- `intervalDidEnd` timing is controlled by the system; it may fire when the device is next used rather than at the exact minute.
