import SwiftUI
import FamilyControls
import DeviceActivity
import UserNotifications

extension Notification.Name {
    /// Posted when someone taps the shield's question notification.
    static let unlockDrillAsk = Notification.Name("unlockdrill.ask")
}

/// Opens the question when the shield's notification is tapped, however long ago it arrived.
final class QuestionNotifications: NSObject, UNUserNotificationCenterDelegate {
    static let shared = QuestionNotifications()

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.identifier == BlockShared.notification {
            // Saved first, so a cold launch finds the request even before the app's screens exist.
            var state = BlockState.load()
            state.requestedAt = Date()
            state.save()
            DispatchQueue.main.async { NotificationCenter.default.post(name: .unlockDrillAsk, object: nil) }
        }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        guard notification.request.identifier == BlockShared.notification else { completionHandler([.banner, .sound]); return }
        // UnlockDrill is already open, so skip the banner and show the question.
        DispatchQueue.main.async { NotificationCenter.default.post(name: .unlockDrillAsk, object: nil) }
        completionHandler([])
    }
}

/// App-side control of app blocking: permission, the chosen apps, schedules, unlock windows and pauses.
/// The extensions read and write the same `BlockState`, so every change starts from the saved copy and is
/// saved before shields or schedules move.
@MainActor
final class BlockStore: ObservableObject {
    @Published private(set) var state = BlockState.load()
    @Published private(set) var authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    @Published var asking = false
    @Published var notice = ""
    private let center = DeviceActivityCenter()
    private var observer: NSObjectProtocol?

    init() {
        observer = NotificationCenter.default.addObserver(forName: .unlockDrillAsk, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh(forceAsk: true) }
        }
    }

    private func update(_ change: (inout BlockState) -> Void) {
        // The shield and monitor extensions write here too, so never start from a stale in-memory copy.
        var next = BlockState.load()
        change(&next)
        next.save()
        state = next
        next.applyShields()
    }

    var notificationsOff: Bool { state.notificationsAllowed == false }

    /// Called at launch, whenever UnlockDrill comes to the front, and when the question notification is tapped.
    func refresh(forceAsk: Bool = false) {
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        update { $0.expire() }
        syncMonitors()
        let recent = state.requestedAt.map { Date().timeIntervalSince($0) < 10 * 60 } ?? false
        if (forceAsk || recent), state.enabled, state.hasSelection, !state.isUnlocked() { asking = true }
        Task { await checkNotifications() }
    }

    private func checkNotifications() async {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        let allowed = ([.authorized, .provisional, .ephemeral] as [UNAuthorizationStatus]).contains(status)
        if state.notificationsAllowed != allowed { update { $0.notificationsAllowed = allowed } }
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
        if !state.enabled { restartSchedules() }
    }

    func setEnabled(_ on: Bool) async {
        guard !on || (authorized && state.hasSelection) else { return }
        if on {
            // The shield can only hand someone a question through a notification. Blocking works without it.
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            await checkNotifications()
        }
        update { $0.enabled = on; $0.unlockedUntil = nil; $0.pausedUntil = nil; $0.requestedAt = nil }
        // Stopping a schedule wakes the monitor extension, so it must already see the saved state.
        center.stopMonitoring()
        if on { startSchedules() }
    }

    func setWindow(_ minutes: Int) {
        guard BlockShared.windows.contains(minutes) else { return }
        update { $0.windowMinutes = minutes }
    }

    func setQuestions(_ count: Int) {
        guard BlockShared.questionCounts.contains(count) else { return }
        update { $0.questionsPerUnlock = count }
    }

    /// Switches between blocking all the time and blocking only during schedules.
    func setScheduled(_ on: Bool) {
        update {
            $0.scheduled = on
            if on && $0.schedules.isEmpty, let first = BlockSchedule.presets.first { $0.schedules = [first] }
        }
        restartSchedules()
    }

    func save(_ schedule: BlockSchedule) {
        guard schedule.isValid else { return }
        update { state in
            if let index = state.schedules.firstIndex(where: { $0.id == schedule.id }) { state.schedules[index] = schedule }
            else if state.schedules.count < BlockShared.maxSchedules { state.schedules.append(schedule) }
        }
        restartSchedules()
    }

    func delete(_ schedule: BlockSchedule) {
        update { $0.schedules.removeAll { $0.id == schedule.id } }
        restartSchedules()
    }

    /// Opens the chosen apps for the unlock window, whatever the answers were.
    func unlock(nextQuestion: Int) {
        let until = Date().addingTimeInterval(TimeInterval(state.windowMinutes * 60))
        update { $0.unlockedUntil = until; $0.requestedAt = nil; $0.nextQuestion = nextQuestion }
        schedule(BlockShared.unlockWindow, until: until)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [BlockShared.notification])
        asking = false
    }

    func notNow() {
        asking = false
        update { $0.requestedAt = nil }
    }

    func pause(minutes: Int) { pause(until: Date().addingTimeInterval(TimeInterval(minutes * 60))) }

    func pause(until: Date) {
        // DeviceActivity needs at least 15 minutes.
        let until = max(until, Date().addingTimeInterval(15 * 60))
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

    private var scheduleActivities: [DeviceActivityName] {
        center.activities.filter { $0.rawValue.hasPrefix(BlockShared.schedulePrefix) }
    }

    /// Stops every schedule the system watches and starts the current ones, after a schedule changes.
    private func restartSchedules() {
        center.stopMonitoring(scheduleActivities)
        startSchedules()
    }

    /// Starts any active schedule the system isn't watching yet, and stops ones that were removed.
    private func syncMonitors() {
        let wanted = Set(state.activeSchedules.map(BlockShared.activity(for:)))
        let stale = scheduleActivities.filter { !wanted.contains($0) }
        if !stale.isEmpty { center.stopMonitoring(stale) }
        startSchedules()
    }

    private func startSchedules() {
        let running = Set(center.activities)
        var failed: [String] = []
        for schedule in state.activeSchedules where !running.contains(BlockShared.activity(for: schedule)) {
            do { try center.startMonitoring(BlockShared.activity(for: schedule), during: schedule.interval) }
            catch { failed.append(schedule.name) }
        }
        if !failed.isEmpty {
            notice = "Screen Time didn’t accept \(failed.joined(separator: ", ")), so it may not start or stop on time while UnlockDrill is closed. Opening UnlockDrill always catches up."
        }
    }
}
