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
    static let schedulePrefix = "unlockdrill.schedule."
    static let notification = "unlockdrill.question"
    static var defaults: UserDefaults { UserDefaults(suiteName: group) ?? .standard }
    static var store: ManagedSettingsStore { ManagedSettingsStore(named: .init("unlockdrill.blocked")) }
    /// DeviceActivity rejects schedules shorter than 15 minutes.
    static let windows = [15, 20, 30, 45, 60, 90, 120]
    static let questionCounts = [1, 2, 3]
    /// The system monitors at most 20 activities per app; schedules use one each, plus the unlock window and pause.
    static let maxSchedules = 8

    static func activity(for schedule: BlockSchedule) -> DeviceActivityName {
        DeviceActivityName(schedulePrefix + schedule.id.uuidString)
    }
}

/// A repeating block time, like "School nights, Sun–Thu, 4:00–10:00 PM". Times are minutes after midnight;
/// an end earlier than the start runs past midnight into the next day.
struct BlockSchedule: Codable, Equatable, Identifiable {
    var id = UUID()
    var name = "School nights"
    /// Calendar weekdays, 1 = Sunday through 7 = Saturday. An overnight block belongs to the day it starts.
    var days: Set<Int> = [1, 2, 3, 4, 5]
    var start = 16 * 60
    var end = 22 * 60
    var on = true

    static let presets: [BlockSchedule] = [
        BlockSchedule(name: "School nights", days: [1, 2, 3, 4, 5], start: 16 * 60, end: 22 * 60),
        BlockSchedule(name: "School day", days: [2, 3, 4, 5, 6], start: 8 * 60, end: 15 * 60),
        BlockSchedule(name: "Bedtime", days: Set(1...7), start: 22 * 60, end: 7 * 60),
        BlockSchedule(name: "Weekend mornings", days: [1, 7], start: 9 * 60, end: 12 * 60),
    ]

    var overnight: Bool { end < start }
    var minutes: Int { overnight ? 24 * 60 - start + end : end - start }
    var isValid: Bool { !days.isEmpty && minutes >= 15 }

    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        guard on, isValid else { return false }
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        let weekday = parts.weekday ?? 1
        let minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        if !overnight { return days.contains(weekday) && minute >= start && minute < end }
        let yesterday = weekday == 1 ? 7 : weekday - 1
        return (days.contains(weekday) && minute >= start) || (days.contains(yesterday) && minute < end)
    }

    /// The next time this block starts after `date`, if it ever does.
    func nextStart(after date: Date, calendar: Calendar = .current) -> Date? {
        guard on, isValid else { return nil }
        let today = calendar.startOfDay(for: date)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today),
                  days.contains(calendar.component(.weekday, from: day)),
                  let begin = calendar.date(bySettingHour: start / 60, minute: start % 60, second: 0, of: day), begin > date else { continue }
            return begin
        }
        return nil
    }

    /// When the block that contains `date` ends.
    func end(containing date: Date, calendar: Calendar = .current) -> Date? {
        guard contains(date, calendar: calendar) else { return nil }
        let today = calendar.startOfDay(for: date)
        let minute = calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
        let day = overnight && minute >= start ? calendar.date(byAdding: .day, value: 1, to: today) : today
        // Set the wall-clock time rather than adding minutes, so daylight-saving days keep the chosen hours.
        return day.flatMap { calendar.date(bySettingHour: end / 60, minute: end % 60, second: 0, of: $0) }
    }

    /// A daily repeating DeviceActivity interval. The monitor extension checks the weekday itself.
    var interval: DeviceActivitySchedule {
        DeviceActivitySchedule(intervalStart: DateComponents(hour: start / 60, minute: start % 60),
                               intervalEnd: DateComponents(hour: end / 60, minute: end % 60), repeats: true)
    }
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
    /// False blocks whenever blocking is on; true blocks only inside `schedules`.
    var scheduled = false
    var schedules: [BlockSchedule] = []
    var questionsPerUnlock = 1
    /// Saved by the app so the shield can say how the question will arrive. Nil until the app checks.
    var notificationsAllowed: Bool?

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
        scheduled = try c.decodeIfPresent(Bool.self, forKey: .scheduled) ?? false
        schedules = (try? c.decodeIfPresent([BlockSchedule].self, forKey: .schedules)) ?? []
        questionsPerUnlock = try c.decodeIfPresent(Int.self, forKey: .questionsPerUnlock) ?? 1
        notificationsAllowed = try c.decodeIfPresent(Bool.self, forKey: .notificationsAllowed)
        if !BlockShared.windows.contains(windowMinutes) { windowMinutes = 30 }
        if !BlockShared.questionCounts.contains(questionsPerUnlock) { questionsPerUnlock = 1 }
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

    /// The schedules the system should watch. Empty when blocking is off or runs all the time.
    var activeSchedules: [BlockSchedule] {
        enabled && scheduled ? schedules.filter { $0.on && $0.isValid } : []
    }

    /// True inside a block time: always when not on a schedule, otherwise inside any active schedule.
    func inBlockTime(at now: Date = Date()) -> Bool {
        !scheduled || activeSchedules.contains { $0.contains(now) }
    }

    func shouldShield(at now: Date = Date()) -> Bool {
        hasSelection && inBlockingWindow(at: now)
    }

    func inBlockingWindow(at now: Date) -> Bool {
        enabled && inBlockTime(at: now) && !isUnlocked(at: now) && !isPaused(at: now)
    }

    /// Opening by hand has a ten-minute window. A notification can resume only a still-pending request.
    func hasPendingRequest(at now: Date = Date(), fromNotification: Bool = false) -> Bool {
        guard let requestedAt, inBlockingWindow(at: now), inBlockTime(at: requestedAt) else { return false }
        let age = now.timeIntervalSince(requestedAt)
        return age >= 0 && (fromNotification || age < 10 * 60)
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
