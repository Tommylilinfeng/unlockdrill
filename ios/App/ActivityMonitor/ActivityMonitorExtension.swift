import DeviceActivity
import Foundation

// Puts the shields back when an unlock window or a pause ends, even if UnlockDrill isn't running.
class ActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        var state = BlockState.load()
        // The system can report the end a moment early. Stopping a schedule also lands here,
        // so a window that still has time left is kept.
        state.expire(slack: 60)
        state.save()
        state.applyShields()
    }
}
