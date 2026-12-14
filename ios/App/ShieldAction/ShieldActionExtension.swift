import ManagedSettings
import UserNotifications

// Shields can't open another app, so the main button leaves a note for UnlockDrill
// and posts a notification that opens it straight to the question.
class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler)
    }

    private func respond(to action: ShieldAction, _ done: @escaping (ShieldActionResponse) -> Void) {
        guard action == .primaryButtonPressed else { done(.close); return }
        let now = Date()
        var state = BlockState.load()
        guard state.shouldShield(at: now) else { state.applyShields(at: now); done(.close); return }
        state.requestedAt = now
        // Repeated taps replace one notification instead of stacking several.
        let quiet = state.notifiedAt.map { now.timeIntervalSince($0) < 5 } ?? false
        if !quiet { state.notifiedAt = now }
        state.save()
        guard !quiet, state.notificationsAllowed != false else { done(.close); return }

        let content = UNMutableNotificationContent()
        let questions = state.questionsPerUnlock == 1 ? "one question" : "\(state.questionsPerUnlock) questions"
        content.title = state.questionsPerUnlock == 1 ? "Your question is ready" : "Your questions are ready"
        content.body = "Tap here to open UnlockDrill. Answer or skip \(questions), then your apps open for \(state.windowMinutes) minutes."
        content.sound = .default
        let request = UNNotificationRequest(identifier: BlockShared.notification, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { _ in done(.close) }
    }
}
