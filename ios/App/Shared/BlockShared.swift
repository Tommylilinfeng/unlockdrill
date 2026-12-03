import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

// Shared by the app and its Screen Time extensions through the App Group.
// Apple hands UnlockDrill opaque tokens for the chosen apps; it never learns their names or usage.
enum BlockShared {
    static let group = "group.com.unlockdrill.app"
    static let stateKey = "unlockdrill.block.v1"
    static let unlockWindow = DeviceActivityName("unlockdrill.unlockWindow")
    static let pause = DeviceActivityName("unlockdrill.pause")
    static let notification = "unlockdrill.question"
    static var defaults: UserDefaults { UserDefaults(suiteName: group) ?? .standard }
    static var store: ManagedSettingsStore { ManagedSettingsStore(named: .init("unlockdrill.blocked")) }
    /// DeviceActivity rejects schedules shorter than 15 minutes.
    static let windows = [15, 30, 60]
}

struct BlockState: Codable, Equatable {
    var enabled = false
    var selection = FamilyActivitySelection()
    var windowMinutes = 30
    var unlockedUntil: Date?
    var pausedUntil: Date?
    /// Set when someone taps the shield button, so opening UnlockDrill goes straight to a question.
    var requestedAt: Date?
    var notifiedAt: Date?
    var nextQuestion = 0

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        enabled = try c.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
        selection = (try? c.decodeIfPresent(FamilyActivitySelection.self, forKey: .selection)) ?? FamilyActivitySelection()
        windowMinutes = try c.decodeIfPresent(Int.self, forKey: .windowMinutes) ?? 30
        unlockedUntil = try c.decodeIfPresent(Date.self, forKey: .unlockedUntil)
        pausedUntil = try c.decodeIfPresent(Date.self, forKey: .pausedUntil)
        requestedAt = try c.decodeIfPresent(Date.self, forKey: .requestedAt)
        notifiedAt = try c.decodeIfPresent(Date.self, forKey: .notifiedAt)
        nextQuestion = try c.decodeIfPresent(Int.self, forKey: .nextQuestion) ?? 0
        if !BlockShared.windows.contains(windowMinutes) { windowMinutes = 30 }
    }

    static func load() -> BlockState {
        BlockShared.defaults.data(forKey: BlockShared.stateKey)
            .flatMap { try? JSONDecoder().decode(BlockState.self, from: $0) } ?? BlockState()
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) { BlockShared.defaults.set(data, forKey: BlockShared.stateKey) }
    }

    var hasSelection: Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty || !selection.webDomainTokens.isEmpty
    }

    func isUnlocked(at now: Date = Date()) -> Bool { unlockedUntil.map { $0 > now } ?? false }
    func isPaused(at now: Date = Date()) -> Bool { pausedUntil.map { $0 > now } ?? false }

    func shouldShield(at now: Date = Date()) -> Bool {
        enabled && hasSelection && !isUnlocked(at: now) && !isPaused(at: now)
    }

    /// Drops windows that have ended. `slack` lets the monitor extension treat an interval that ends now as over.
    mutating func expire(at now: Date = Date(), slack: TimeInterval = 0) {
        if let until = unlockedUntil, until <= now.addingTimeInterval(slack) { unlockedUntil = nil }
        if let until = pausedUntil, until <= now.addingTimeInterval(slack) { pausedUntil = nil }
    }

    /// Makes the system shields match this state. Safe to call from the app or any extension.
    func applyShields(at now: Date = Date()) {
        let store = BlockShared.store
        guard shouldShield(at: now) else { store.clearAllSettings(); return }
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        store.shield.webDomainCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
    }
}
