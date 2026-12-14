import SwiftUI
import FamilyControls
import DeviceActivity
import UserNotifications

extension Notification.Name {
    /// Posted when someone taps the shield's question notification.
    static let unlockDrillAsk = Notification.Name("unlockdrill.ask")
}

/// The shield has already saved the request, including on a cold launch.
final class QuestionNotifications: NSObject, UNUserNotificationCenterDelegate {
    static let shared = QuestionNotifications()

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.identifier == BlockShared.notification {
            var pending = BlockState.load()
            let now = Date()
            if pending.hasSelection && pending.hasPendingRequest(at: now, fromNotification: true) {
                // Persist an accepted tap so a cold start can pick it up before the observer is attached.
                pending.requestedAt = now
                pending.save()
            }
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
    @Published private(set) var authorized = false
    @Published private(set) var denied = false
    private var refreshedAt: Date?
    private lazy var center = DeviceActivityCenter()
    @Published var asking = false
    @Published var notice = ""
    private var observer: NSObjectProtocol?

    init() {
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewWelcome { state = BlockState(); return }
        #endif
        observer = NotificationCenter.default.addObserver(forName: .unlockDrillAsk, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh(forceAsk: true) }
        }
    }

    private func update(_ change: (inout BlockState) -> Void) {
        // The shield and monitor extensions write here too, so never start from a stale in-memory copy.
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewWelcome { return }
        #endif
        let saved = BlockState.load()
        var next = saved
        change(&next)
        if !next.shouldShield() { next.requestedAt = nil }
        if next != saved { next.save() }
        if next != state { state = next }
        next.applyShields()
    }

    var notificationsOff: Bool { state.notificationsAllowed == false }

    func foreground() {
        // No device monitors or permission lookup on the first frame of a fresh, unconfigured install.
        if state.enabled || state.hasSelection || state.requestedAt != nil || refreshedAt != nil { refresh() }
    }

    /// Reconcile when returning to an active setup or receiving a question notification.
    func refresh(forceAsk: Bool = false) {
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewWelcome { return }
        #endif
        let now = Date()
        let next = BlockState.load()
        let access = AuthorizationCenter.shared.authorizationStatus
        let approved = access == .approved
        if !forceAsk, let refreshedAt, now.timeIntervalSince(refreshedAt) < 0.25,
           next == state, approved == authorized, (access == .denied) == denied { return }
        let initial = refreshedAt == nil
        refreshedAt = now
        if authorized != approved { authorized = approved }
        if denied != (access == .denied) { denied = access == .denied }
        let revoked = denied && (next.enabled || next.hasSelection)
        if revoked || next.enabled || state.enabled || next.requestedAt != nil {
            update {
                $0.expire(at: now)
                if revoked {
                    $0.enabled = false
                    $0.selection = FamilyActivitySelection()
                }
                if !$0.hasPendingRequest(at: now, fromNotification: true) { $0.requestedAt = nil }
            }
            if revoked { center.stopMonitoring(); clearAlerts() }
            else { syncMonitors() }
            if state.enabled { Task { await checkNotifications() } }
        } else if initial {
            // Clear any stale shield left by an interrupted shutdown, without starting DeviceActivity.
            next.applyShields()
        }
        let pending = state.hasSelection && state.hasPendingRequest(at: now, fromNotification: forceAsk || asking) && !denied
        if asking != pending { asking = pending }
    }

    private func checkNotifications() async {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        let allowed = ([.authorized, .provisional, .ephemeral] as [UNAuthorizationStatus]).contains(status)
        if state.notificationsAllowed != allowed { update { $0.notificationsAllowed = allowed } }
    }

    func requestAccess() async {
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewWelcome { notice = "Use your iPhone to allow Screen Time access."; return }
        #endif
        notice = ""
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            notice = "Screen Time access wasn’t turned on. You can try again, or keep practicing without blocking."
        }
        let access = AuthorizationCenter.shared.authorizationStatus
        authorized = access == .approved
        denied = access == .denied
    }

    func choose(_ selection: FamilyActivitySelection) {
        update { $0.selection = selection; if !$0.hasSelection { $0.enabled = false } }
        if !state.enabled { restartSchedules() }
    }

    func setEnabled(_ on: Bool) async {
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewWelcome { return }
        #endif
        guard !on || (authorized && state.hasSelection) else { return }
        if on {
            // The shield can only hand someone a question through a notification. Blocking works without it.
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            await checkNotifications()
            guard AuthorizationCenter.shared.authorizationStatus == .approved, state.hasSelection else { refresh(); return }
        }
        if !on { clearAlerts() }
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
        clearAlerts()
    }

    private func clearAlerts() {
        let notifications = UNUserNotificationCenter.current()
        notifications.removeDeliveredNotifications(withIdentifiers: [BlockShared.notification])
        notifications.removePendingNotificationRequests(withIdentifiers: [BlockShared.notification])
        asking = false
    }

    func notNow() {
        clearAlerts()
        update { $0.requestedAt = nil }
    }

    func pause(minutes: Int) { pause(until: Date().addingTimeInterval(TimeInterval(minutes * 60))) }

    func pause(until: Date) {
        // DeviceActivity needs at least 15 minutes.
        let until = max(until, Date().addingTimeInterval(15 * 60))
        update { $0.pausedUntil = until; $0.requestedAt = nil }
        clearAlerts()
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
