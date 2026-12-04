import XCTest
@testable import App

/// Block times are checked against a fixed calendar so results don't depend on the Mac running the tests.
final class BlockScheduleTests: XCTestCase {
    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/New_York")!
        return c
    }()

    /// January 2026 starts on a Thursday, so 3 Jan is a Saturday and 4 Jan a Sunday.
    private func date(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    func testSameDayBlockCoversOnlyItsDaysAndHours() {
        let school = BlockSchedule(name: "School day", days: [2, 3, 4, 5, 6], start: 8 * 60, end: 15 * 60)
        XCTAssertFalse(school.contains(date(1, 5, 7, 59), calendar: calendar))
        XCTAssertTrue(school.contains(date(1, 5, 8), calendar: calendar))
        XCTAssertFalse(school.contains(date(1, 5, 15), calendar: calendar))
        XCTAssertFalse(school.contains(date(1, 3, 10), calendar: calendar))
    }

    func testOvernightBlockBelongsToTheDayItStartsAcrossTheWeekWrap() {
        let saturdayNight = BlockSchedule(name: "Bedtime", days: [7], start: 22 * 60, end: 7 * 60)
        XCTAssertTrue(saturdayNight.contains(date(1, 3, 23), calendar: calendar))
        XCTAssertTrue(saturdayNight.contains(date(1, 4, 6, 59), calendar: calendar))
        XCTAssertFalse(saturdayNight.contains(date(1, 4, 7), calendar: calendar))
        XCTAssertFalse(saturdayNight.contains(date(1, 4, 23), calendar: calendar))
        XCTAssertFalse(saturdayNight.contains(date(1, 3, 6), calendar: calendar))
        XCTAssertEqual(saturdayNight.end(containing: date(1, 3, 23), calendar: calendar), date(1, 4, 7))
    }

    func testBlocksShorterThanFifteenMinutesOrWithoutDaysAreInvalidAndNeverBlock() {
        XCTAssertFalse(BlockSchedule(days: [1], start: 600, end: 614).isValid)
        XCTAssertFalse(BlockSchedule(days: [], start: 600, end: 700).isValid)
        XCTAssertTrue(BlockSchedule(days: [1], start: 23 * 60 + 50, end: 5).isValid)
        let tooShort = BlockSchedule(days: Set(1...7), start: 600, end: 614)
        XCTAssertFalse(tooShort.contains(date(1, 5, 10, 5), calendar: calendar))
        XCTAssertNil(tooShort.nextStart(after: date(1, 5, 9), calendar: calendar))
        var off = BlockSchedule()
        off.on = false
        XCTAssertNil(off.nextStart(after: date(1, 5, 9), calendar: calendar))
    }

    func testNextStartSkipsDaysOutsideTheBlock() {
        let schoolNights = BlockSchedule.presets[0]
        XCTAssertEqual(schoolNights.nextStart(after: date(1, 2, 22), calendar: calendar), date(1, 4, 16))
        XCTAssertEqual(schoolNights.nextStart(after: date(1, 5, 15), calendar: calendar), date(1, 5, 16))
    }

    func testDaylightSavingDaysKeepTheChosenClockTimes() {
        // Clocks spring forward on Sunday 8 March 2026 and fall back on Sunday 1 November.
        let schoolNights = BlockSchedule.presets[0]
        XCTAssertEqual(schoolNights.nextStart(after: date(3, 8, 0), calendar: calendar), date(3, 8, 16))
        XCTAssertEqual(schoolNights.nextStart(after: date(11, 1, 0), calendar: calendar), date(11, 1, 16))
        XCTAssertEqual(schoolNights.end(containing: date(3, 8, 17), calendar: calendar), date(3, 8, 22))
    }
}
