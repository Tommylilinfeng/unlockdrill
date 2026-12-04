import XCTest
@testable import App

@MainActor
final class NotebookTests: XCTestCase {
    /// A notebook as builds up to v1.0 saved it to UserDefaults. Keep this text frozen: if a new Notebook field
    /// stops it decoding, every learner's saved progress would reset on update.
    private let savedV1 = #"""
    {"onboarded":true,"imported":true,"subject":"Math","days":5,
     "checkpoint":{"sat-m-003+sat-m-004":{"id":"5B1E0C1A-9C8E-4C55-9B0B-2D7B2C0B7A11","subject":"Math","ids":["sat-m-003","sat-m-004"],"picks":["B"]}},
     "finished":[{"id":"0F0E2D4C-1B4A-4E7E-8F5D-7C1A2B3C4D5E","subject":"Reading and Writing","ids":["sat-rw-003","sat-rw-004"],"picks":["B","C"],"date":786000000}],
     "oldScores":{"Math":"1 of 2"}}
    """#

    func testSavedNotebookStillDecodesWithItsProgress() throws {
        let book = try JSONDecoder().decode(Notebook.self, from: Data(savedV1.utf8))
        XCTAssertTrue(book.onboarded)
        XCTAssertEqual(book.subject, .math)
        XCTAssertEqual(book.days, 5)
        XCTAssertEqual(book.checkpoint["sat-m-003+sat-m-004"]?.picks, ["B"])
        XCTAssertEqual(book.finished.first?.ids, ["sat-rw-003", "sat-rw-004"])
        XCTAssertEqual(book.oldScores, ["Math": "1 of 2"])
    }

    func testMergingTheAccountCopyKeepsBothPhonesLessonsAndThisPhonesCheckpoint() {
        let shared = Entry(subject: .reading, ids: ["sat-rw-003", "sat-rw-004"], picks: ["B", "C"], date: Date(timeIntervalSince1970: 100))
        var local = Notebook()
        local.onboarded = true
        local.subject = .math
        local.finished = [shared, Entry(subject: .math, ids: ["sat-m-001", "sat-m-002"], picks: ["A", "B"], date: Date(timeIntervalSince1970: 300))]
        local.checkpoint = ["k": Entry(subject: .math, ids: ["sat-m-003", "sat-m-004"], picks: ["A"])]
        var remote = Notebook()
        remote.onboarded = true
        remote.subject = .reading
        remote.finished = [shared, Entry(subject: .reading, ids: ["sat-rw-005", "sat-rw-006"], picks: ["A", "D"], date: Date(timeIntervalSince1970: 200))]
        remote.checkpoint = ["k": Entry(subject: .math, ids: ["sat-m-003", "sat-m-004"], picks: []), "other": Entry(subject: .reading, ids: ["x"])]
        remote.oldScores = ["Reading and Writing": "2 of 2"]

        let merged = TrailStore.merge(local, remote)
        XCTAssertEqual(merged.finished.map(\.date), [300, 200, 100].map { Date(timeIntervalSince1970: $0) })
        XCTAssertEqual(merged.checkpoint["k"]?.picks, ["A"])
        XCTAssertNotNil(merged.checkpoint["other"])
        XCTAssertEqual(merged.oldScores, ["Reading and Writing": "2 of 2"])
        XCTAssertEqual(merged.subject, .math, "An onboarded phone keeps its own plan.")

        local.onboarded = false
        XCTAssertEqual(TrailStore.merge(local, remote).subject, .reading, "A new phone adopts the saved plan.")
    }
}
