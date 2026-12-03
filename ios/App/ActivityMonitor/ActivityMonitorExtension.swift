import DeviceActivity
import Foundation

// Puts the shields back when an unlock window or a pause ends, and moves them at the start and end of
// each block schedule, even if UnlockDrill isn't running. Every callback recomputes from the saved state.
class ActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        reapply()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        reapply()
    }

    private func reapply() {
        var state = BlockState.load()
        // The system can report a start or end a moment early, so judge the state a minute ahead.
        // Stopping a schedule also lands here, so a window that still has time left is kept.
        state.expire(slack: 60)
        state.save()
        state.applyShields(at: Date().addingTimeInterval(60))
    }
}
