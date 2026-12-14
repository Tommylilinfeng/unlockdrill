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

@MainActor
final class StoryCourseTests: XCTestCase {
    // Read the actual bundled checkpoint. Keep all attempts in memory, independent of the saved notebook.
    private lazy var store = TrailStore()
    private let answers = ["B", "D", "A", "C", "B", "D", "A", "C"]

    private func makeRun(picks: [String] = []) throws -> StoryRun {
        let lesson = try XCTUnwrap(store.lessons(.math).first(where: \.isStory))
        let entry = Entry(subject: .math, ids: StoryCourse.ids, picks: picks)
        return StoryRun(items: lesson.items, entry: entry)
    }

    func testStoryIncludesBankCheckpointAndUniqueAnswerChoices() throws {
        let run = try makeRun()
        XCTAssertEqual(run.items.map(\.id), [
            "harbor-m-1", "harbor-m-2", "harbor-m-3", "harbor-m-4",
            "sat-m-001", "harbor-m-6", "harbor-m-7", "harbor-m-8"
        ])
        XCTAssertEqual(run.items.map(\.answer), answers)
        XCTAssertEqual(run.items.map { $0.text(for: $0.answer) },
                       ["Subtract 4", "11", "6", "4x = 20", "5", "7", "6 + 3m = 24", "6"])
        for item in run.items {
            XCTAssertEqual(item.choices.map(\.key), ["A", "B", "C", "D"], item.id)
            XCTAssertEqual(Set(item.choices.map(\.text)).count, 4, item.id)
            XCTAssertFalse(item.explanation.isEmpty, item.id)
        }
    }

    func testLegacyLessonAndPicksStillResolveInOrder() throws {
        let legacy = Entry(subject: .math, ids: ["sat-m-001", "sat-m-002"], picks: ["B", "A"])
        let math = store.lessons(.math)
        XCTAssertTrue(try XCTUnwrap(math.first).isStory)
        let original = try XCTUnwrap(math.first { $0.id == "sat-m-001+sat-m-002" })
        XCTAssertFalse(original.isStory)
        XCTAssertEqual(store.entries(legacy).map(\.id), legacy.ids)
        XCTAssertEqual(store.score(legacy), 1)
        XCTAssertEqual(store.lessons(.reading).first?.id, "sat-rw-003+sat-rw-004")
    }

    func testThreeExamplesLeadToEightQuestionsAndPerfectRunNeedsNoRetry() throws {
        var run = try makeRun()
        for (index, key) in answers.enumerated() {
            XCTAssertEqual(run.index, index)
            XCTAssertEqual(run.chapter, [0, 0, 0, 1, 1, 1, 2, 2][index])
            if [0, 3, 6].contains(index) {
                for step in 0..<3 {
                    XCTAssertEqual(run.stage, .teach(step))
                    run.advance()
                }
            }
            XCTAssertEqual(run.stage, .ask)
            XCTAssertNil(run.selection)
            run.choose(key)
            XCTAssertTrue(run.check())
            XCTAssertTrue(run.correct)
            XCTAssertEqual(run.stage, .feedback)
            run.advance()
        }
        XCTAssertTrue(run.finished)
        XCTAssertEqual(run.stage, .results)
        XCTAssertTrue(run.missed.isEmpty)
        run.retry()
        XCTAssertEqual(run.stage, .results)
        XCTAssertFalse(run.retrying)
    }

    func testSelectionCanChangeUntilCheckedAndFeedbackIsRecordedOnce() throws {
        var run = try makeRun()
        run.choose("B")
        XCTAssertNil(run.selection)
        run.skip()
        run.choose("Z")
        XCTAssertFalse(run.check())
        run.choose("A")
        run.showExample()
        XCTAssertEqual(run.stage, .teach(0))
        run.skip()
        XCTAssertEqual(run.selection, "A")
        run.choose("B")
        XCTAssertTrue(run.check())
        run.choose("C")
        XCTAssertFalse(run.check())
        XCTAssertEqual(run.selection, "B")
        XCTAssertEqual(run.entry.picks, ["B"])
        run.advance()
        XCTAssertEqual(run.stage, .ask)
        XCTAssertEqual(run.index, 1)
    }

    func testResumeOpensExampleAtBoundaryAndQuestionWithinChapter() throws {
        var run = try makeRun(picks: ["B", "D", "A"])
        XCTAssertEqual(run.stage, .teach(0))
        XCTAssertEqual(run.chapter, 1)
        run.skip()
        run.choose("A")
        XCTAssertTrue(run.check())
        let data = try JSONEncoder().encode(run.entry)
        let saved = try JSONDecoder().decode(Entry.self, from: data)
        let resumed = StoryRun(items: store.entries(saved), entry: saved)
        XCTAssertEqual(resumed.stage, .ask)
        XCTAssertEqual(resumed.index, 4)
        XCTAssertNil(resumed.selection)
        XCTAssertEqual(resumed.missed, [3])
        XCTAssertEqual(resumed.entry.id, run.entry.id)
    }

    func testInvalidQuestionsOrProgressCannotStart() throws {
        let run = try makeRun()
        let ids = run.entry.ids
        let invalid = [
            StoryRun(items: Array(run.items.dropLast()), entry: run.entry),
            StoryRun(items: run.items.reversed(), entry: run.entry),
            StoryRun(items: run.items, entry: Entry(subject: .reading, ids: ids)),
            StoryRun(items: run.items, entry: Entry(subject: .math, ids: ids, picks: ["Z"])),
            StoryRun(items: run.items, entry: Entry(subject: .math, ids: ids, picks: answers + ["B"]))
        ]
        for var attempt in invalid {
            attempt.skip()
            attempt.choose("B")
            XCTAssertFalse(attempt.check())
            attempt.advance()
            XCTAssertEqual(attempt.stage, .unavailable)
        }
    }

    func testRetryOnlyVisitsMissesAndKeepsFirstAttemptScore() throws {
        let first = ["A", "D", "A", "C", "C", "D", "A", "D"]
        var run = try makeRun(picks: first)
        XCTAssertEqual(run.stage, .results)
        XCTAssertEqual(run.missed, [0, 4, 7])
        run.retry()
        for index in [0, 4, 7] {
            XCTAssertEqual(run.stage, .ask)
            XCTAssertTrue(run.retrying)
            XCTAssertEqual(run.index, index)
            run.choose(answers[index])
            XCTAssertTrue(run.check())
            XCTAssertTrue(run.correct)
            run.advance()
        }
        XCTAssertFalse(run.retrying)
        XCTAssertEqual(run.stage, .results)
        XCTAssertEqual(run.retryPicks, [0: "B", 4: "B", 7: "C"])
        XCTAssertEqual(run.entry.picks, first)
        XCTAssertEqual(store.score(run.entry), 5)
        run.retry()
        XCTAssertTrue(run.retryPicks.isEmpty)
        XCTAssertEqual(run.index, 0)
    }
}
