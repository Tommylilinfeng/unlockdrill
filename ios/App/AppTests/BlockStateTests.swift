import XCTest
@testable import App

/// The shield path itself needs Screen Time tokens, which only a real device can supply, so these check its inputs.
final class BlockStateTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testOlderOrOutOfRangeSavedStateDecodesToSafeValues() throws {
        let old = try JSONDecoder().decode(BlockState.self, from: Data(#"{"enabled":true,"windowMinutes":30}"#.utf8))
        XCTAssertTrue(old.enabled)
        XCTAssertFalse(old.scheduled)
        XCTAssertEqual(old.schedules, [])
        XCTAssertEqual(old.questionsPerUnlock, 1)

        let odd = try JSONDecoder().decode(BlockState.self, from: Data(#"{"windowMinutes":7,"questionsPerUnlock":9,"schedules":"junk"}"#.utf8))
        XCTAssertEqual(odd.windowMinutes, 30)
        XCTAssertEqual(odd.questionsPerUnlock, 1)
        XCTAssertEqual(odd.schedules, [])
    }

    func testPendingRequestExpiresAndRespectsTheWindow() {
        var state = BlockState()
        state.requestedAt = now
        XCTAssertFalse(state.hasPendingRequest(at: now))
        state.enabled = true
        XCTAssertTrue(state.hasPendingRequest(at: now))
        XCTAssertFalse(state.shouldShield(at: now), "No selected apps")
        XCTAssertFalse(state.hasPendingRequest(at: now.addingTimeInterval(-1)))
        XCTAssertFalse(state.hasPendingRequest(at: now.addingTimeInterval(600)))
        XCTAssertTrue(state.hasPendingRequest(at: now.addingTimeInterval(1800), fromNotification: true))
        state.pausedUntil = now.addingTimeInterval(600)
        XCTAssertFalse(state.hasPendingRequest(at: now, fromNotification: true))
        XCTAssertFalse(state.hasPendingRequest(at: now))
        state.pausedUntil = nil
        state.unlockedUntil = now.addingTimeInterval(900)
        XCTAssertFalse(state.hasPendingRequest(at: now))
        state.unlockedUntil = nil
        state.scheduled = true
        XCTAssertFalse(state.hasPendingRequest(at: now))
        state.scheduled = false
        state.requestedAt = nil
        XCTAssertFalse(state.hasPendingRequest(at: now, fromNotification: true), "An old notification cannot mint a request")
    }

    func testUnlockAndPauseWindowsEndOnTime() {
        var state = BlockState()
        state.unlockedUntil = now.addingTimeInterval(60)
        state.pausedUntil = now.addingTimeInterval(120)
        XCTAssertTrue(state.isUnlocked(at: now))
        XCTAssertFalse(state.isUnlocked(at: now.addingTimeInterval(60)))
        XCTAssertTrue(state.isPaused(at: now.addingTimeInterval(60)))
        XCTAssertFalse(state.isPaused(at: now.addingTimeInterval(120)))

        state.expire(at: now, slack: 60)
        XCTAssertNil(state.unlockedUntil)
        XCTAssertNotNil(state.pausedUntil)
        state.expire(at: now.addingTimeInterval(120))
        XCTAssertNil(state.pausedUntil)
    }

    func testOnlyTurnedOnValidSchedulesDecideBlockTime() {
        var state = BlockState()
        XCTAssertTrue(state.inBlockTime(at: now), "Without a schedule, blocking runs all the time.")

        var off = BlockSchedule(days: Set(1...7), start: 0, end: 23 * 60 + 59)
        off.on = false
        state.scheduled = true
        state.schedules = [off, BlockSchedule(days: Set(1...7), start: 600, end: 610)]
        XCTAssertTrue(state.activeSchedules.isEmpty, "Disabled blocking watches nothing.")
        state.enabled = true
        XCTAssertTrue(state.activeSchedules.isEmpty)
        XCTAssertFalse(state.inBlockTime(at: now))

        state.schedules.append(BlockSchedule(days: Set(1...7), start: 0, end: 23 * 60 + 59))
        XCTAssertEqual(state.activeSchedules.count, 1)
        XCTAssertTrue(state.inBlockTime(at: Calendar.current.startOfDay(for: now).addingTimeInterval(12 * 3600)))
    }
}
