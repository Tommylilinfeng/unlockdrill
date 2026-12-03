import SwiftUI
import FamilyControls
import DeviceActivity
import UserNotifications

/// App-side control of app blocking: permission, the chosen apps, unlock windows and pauses.
/// The extensions read the same `BlockState`, so every change is saved before shields or schedules move.
@MainActor
final class BlockStore: ObservableObject {
    @Published private(set) var state = BlockState.load()
    @Published private(set) var authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    @Published var asking = false
    @Published var notice = ""
    private let center = DeviceActivityCenter()

    private func update(_ change: (inout BlockState) -> Void) {
        var next = state
        change(&next)
        next.save()
        state = next
        next.applyShields()
    }

    /// Called at launch and whenever UnlockDrill comes to the front.
    func refresh() {
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        update { $0.expire() }
        if let asked = state.requestedAt, Date().timeIntervalSince(asked) < 10 * 60, state.enabled, !state.isUnlocked() {
            asking = true
        }
    }

    func requestAccess() async {
        notice = ""
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            notice = "Screen Time access wasn’t turned on. You can try again, or keep practicing without blocking."
        }
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func choose(_ selection: FamilyActivitySelection) {
        update { $0.selection = selection; if !$0.hasSelection { $0.enabled = false } }
    }

    func setEnabled(_ on: Bool) async {
        guard !on || (authorized && state.hasSelection) else { return }
        if on {
            // The shield can only hand someone a question through a notification. Blocking works without it.
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        }
        update { $0.enabled = on; $0.unlockedUntil = nil; $0.pausedUntil = nil; $0.requestedAt = nil }
        // Stopping a schedule wakes the monitor extension, so it must already see the saved state.
        center.stopMonitoring()
    }

    func setWindow(_ minutes: Int) {
        guard BlockShared.windows.contains(minutes) else { return }
        update { $0.windowMinutes = minutes }
    }

    /// Opens the chosen apps for the unlock window, whatever the answer was.
    func unlock(nextQuestion: Int) {
        let until = Date().addingTimeInterval(TimeInterval(state.windowMinutes * 60))
        update { $0.unlockedUntil = until; $0.requestedAt = nil; $0.nextQuestion = nextQuestion }
        schedule(BlockShared.unlockWindow, until: until)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [BlockShared.notification])
    }

    func notNow() {
        asking = false
        update { $0.requestedAt = nil }
    }

    func pause(hours: Int) {
        let until = Date().addingTimeInterval(TimeInterval(hours * 3600))
        update { $0.pausedUntil = until; $0.requestedAt = nil }
        schedule(BlockShared.pause, until: until)
    }

    func resume() {
        update { $0.pausedUntil = nil }
        center.stopMonitoring([BlockShared.pause])
    }

    private func schedule(_ name: DeviceActivityName, until end: Date) {
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let calendar = Calendar.current
        let schedule = DeviceActivitySchedule(intervalStart: calendar.dateComponents(parts, from: Date()),
                                              intervalEnd: calendar.dateComponents(parts, from: end), repeats: false)
        center.stopMonitoring([name])
        do {
            try center.startMonitoring(name, during: schedule)
        } catch {
            // The apps stay open rather than trapping anyone; blocking returns the next time UnlockDrill opens.
            notice = "Blocking will come back the next time you open UnlockDrill."
        }
    }
}
