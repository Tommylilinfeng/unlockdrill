import XCTest
import UIKit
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

    func testSyncComparesWirePrecisionButKeepsAttemptIdentity() {
        var local = Notebook()
        local.finished = [Entry(subject: .math, ids: ["a"], date: Date(timeIntervalSince1970: 8.64))]
        var server = local
        server.finished[0].date = Date(timeIntervalSince1970: 8)
        XCTAssertTrue(local.matchesServer(server))
        server.finished[0].id = UUID()
        XCTAssertFalse(local.matchesServer(server))
    }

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
        let original = try XCTUnwrap(store.originalPairs(.math).first { $0.id == "sat-m-001+sat-m-002" })
        XCTAssertFalse(original.isStory)
        XCTAssertEqual(store.entries(legacy).map(\.id), legacy.ids)
        XCTAssertEqual(store.score(legacy), 1)
        XCTAssertEqual(store.originalPairs(.reading).first?.id, "sat-rw-003+sat-rw-004")
        let words = Entry(subject: .reading, ids: ["sat-rw-003","sat-rw-004"], picks: ["A","C"])
        XCTAssertEqual(store.score(words), 2)
        XCTAssertNil(HarborLesson.matching(words.ids))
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

@MainActor
final class HarborCourseTests: XCTestCase {
    private lazy var store = TrailStore()
    // Independently solved in question order. Keep these separate from the content definitions.
    private let keys = [
        ["B", "D", "A", "C", "B", "D", "A", "C"],
        ["6", "4", "AC", "B", "CAB", "B", "B", "9"],
        ["8", "C", "BD", "C", "CAB", "D", "AC", "15"],
        ["A", "B", "6", "BC", "C", "5", "BDAC", "6"],
        ["11", "B", "BAC", "C", "AD", "8", "B", "44"],
        ["BC", "6", "C", "D", "B", "15", "CAB", "3"],
        ["D", "B", "9", "AD", "BCA", "A", "AC", "24"]
    ]

    private func market(_ picks: [String] = []) -> StoryRun {
        let entry = Entry(subject: .math, ids: HarborLesson.market.ids, picks: picks)
        return StoryRun(items: store.entries(entry), entry: entry)
    }

    func testSevenStoriesResolveAllExercisesAndPreserveBankOrder() throws {
        let stories = store.lessons(.math).filter(\.isStory)
        XCTAssertEqual(stories.map(\.number), Array(1...7))
        XCTAssertEqual(stories.flatMap(\.items).count, 56)
        let bankIDs = [["001"], ["002", "001"], ["003", "004"], ["006", "005"],
                       ["007", "008"], ["009", "010"], ["011", "012"]]
        for (i, lesson) in zip(keys.indices, stories) {
            let story = try XCTUnwrap(lesson.story)
            XCTAssertEqual(story.chapters.map(\.start), [0, 3, 6])
            XCTAssertEqual(story.chapters.map(\.steps.count), [3, 3, 3])
            XCTAssertEqual(lesson.items.map(\.answer), keys[i], story.title)
            XCTAssertEqual(story.ids.filter { $0.hasPrefix("sat-") }, bankIDs[i].map { "sat-m-" + $0 })
            XCTAssertEqual(Set(story.ids).count, 8)
            if story.number > 1 {
                for mode in [HarborMode.choice, .count, .number, .pair, .order] {
                    XCTAssertTrue(story.drills.contains { $0.mode == mode }, "\(story.title) missing \(mode)")
                }
            }
            for item in lesson.items {
                XCTAssertFalse(item.prompt.isEmpty || item.explanation.isEmpty, item.id)
                XCTAssertEqual(Set(item.choices.map(\.text)).count, item.choices.count, item.id)
            }
        }
    }

    func testEveryDrillCanBeTaughtCheckedOnceAndScored() {
        for (story, answers) in zip(HarborLesson.all, keys) {
            let entry = Entry(subject: .math, ids: story.ids)
            var run = StoryRun(items: store.entries(entry), entry: entry)
            for (i, key) in answers.enumerated() {
                XCTAssertEqual(run.index, i)
                if story.number >= 2 {
                    XCTAssertEqual(run.stage, .explore)
                    run.skip()
                    run.choose(key)
                    XCTAssertFalse(run.check())
                    run.arrive()
                }
                if [0, 3, 6].contains(i) {
                    for step in 0..<3 {
                        XCTAssertEqual(run.stage, .teach(step))
                        run.advance()
                    }
                }
                XCTAssertEqual(run.stage, .ask)
                XCTAssertFalse(run.canCheck)
                run.choose(key)
                XCTAssertTrue(run.check(), "\(story.title) question \(i + 1)")
                XCTAssertFalse(run.check())
                XCTAssertEqual(run.stage, .feedback)
                XCTAssertTrue(run.correct)
                run.advance()
            }
            XCTAssertEqual(run.stage, .results)
            XCTAssertEqual(run.entry.picks, answers)
            XCTAssertEqual(store.score(run.entry), 8)
        }
    }

    func testEveryStopHasAnIllustrationAndTwoSpeakersAndExamplesKeepTheirCast() {
        let cast = Set(["Pip", "Finch", "Dot"])
        for story in HarborLesson.all.dropFirst() {
            XCTAssertEqual(story.exchanges.count, story.ids.count)
            XCTAssertEqual(Set(story.exchanges.map(\.target)).count, story.ids.count)
            for (i, stop) in story.exchanges.enumerated() {
                XCTAssertTrue(cast.contains(stop.first) && cast.contains(stop.second))
                XCTAssertNotEqual(stop.first, stop.second)
                XCTAssertTrue([stop.target, stop.opener, stop.reply, stop.takeaway].allSatisfy { !$0.isEmpty })
                let prop = story.isMarket ? "MarketItem\(i + 1)" : "HarborProp\(story.number)_\(i + 1)"
                XCTAssertNotNil(UIImage(named: prop), prop)
                let chapter = story.chapters[story.chapter(at: i)]
                let pair = story.exchanges[chapter.start]
                let teachers = chapter.steps.indices.map { story.teacher(at: i, step: $0) }
                XCTAssertEqual(Set(teachers), Set([pair.first, pair.second]))
                XCTAssertEqual(teachers, [chapter.speaker, pair.partner(of: chapter.speaker), chapter.speaker])
            }
        }
    }

    func testReturnToConversationAndCorrectAMissInEachNewEpisode() throws {
        for story in HarborLesson.all.dropFirst(2) {
            let answers = keys[story.number - 1]
            for i in answers.indices {
                let entry = Entry(subject: .math, ids: story.ids, picks: Array(answers.prefix(i)))
                let items = store.entries(entry)
                var run = StoryRun(items: items, entry: entry)
                XCTAssertEqual(run.stage, .explore)
                XCTAssertEqual(run.exchange?.target, story.exchanges[i].target)
                run.arrive()
                run.skip()
                XCTAssertEqual(run.stage, .ask)
            }
            let last = try XCTUnwrap(answers.last)
            var entry = Entry(subject: .math, ids: story.ids)
            entry.picks = Array(answers.dropLast()) + ["0"]
            var review = StoryRun(items: store.entries(entry), entry: entry)
            review.retry()
            XCTAssertEqual(review.stage, .ask)
            XCTAssertEqual(review.index, 7)
            review.choose(last)
            XCTAssertTrue(review.check())
            review.advance()
            XCTAssertEqual(review.stage, .results)
            XCTAssertEqual(store.score(review.entry), 7)
        }
    }

    func testMarketReopensAtNextStopWithOnlyCheckedAnswers() throws {
        XCTAssertEqual(HarborLesson.marketStops.map(\.target), [
            "Apples", "Oranges", "Scale", "Jam", "Honey", "Bread", "Receipt", "Register"
        ])
        for completed in 0...8 {
            var run = market(Array(keys[1].prefix(completed)))
            run.arrive()
            run.skip()
            if completed < 8 { run.choose(keys[1][completed]) }
            let bytes = try JSONEncoder().encode(run.entry)
            let saved = try JSONDecoder().decode(Entry.self, from: bytes)
            var resumed = StoryRun(items: store.entries(saved), entry: saved)
            XCTAssertNil(resumed.selection)
            XCTAssertEqual(resumed.entry.picks.count, completed)
            XCTAssertEqual(resumed.entry.id, run.entry.id)
            if completed == 8 {
                XCTAssertEqual(resumed.stage, .results)
            } else {
                XCTAssertEqual(resumed.stage, .explore)
                XCTAssertEqual(resumed.index, completed)
                resumed.arrive()
                XCTAssertEqual(resumed.stage, [0, 3, 6].contains(completed) ? .teach(0) : .ask)
            }
        }
    }

    func testIncompleteDraftsSurviveHelpButCannotBeCheckedOrRestoredAsAnswers() {
        for (index, draft) in [(1, "-"), (2, "A"), (4, "CA")] {
            let saved = Array(keys[1].prefix(index))
            var run = market(saved)
            run.arrive()
            run.choose(draft)
            run.showExample()
            run.skip()
            XCTAssertEqual(run.selection, draft)
            XCTAssertFalse(run.check())
            XCTAssertEqual(run.entry.picks, saved)
            XCTAssertEqual(market(saved + [draft]).stage, .unavailable)
            run.choose(nil)
            XCTAssertNil(run.selection)
            run.choose(keys[1][index])
            XCTAssertTrue(run.check())
        }
    }

    func testInvalidMarketAnswersAreRejectedOnEntryAndOnRestore() {
        let invalid = [["0", "13"], ["01", "+2", "1.5", "10000000"], ["AA", "CA", "AZ"], ["Z"], ["AAC", "ABZ"]]
        for (i, drafts) in invalid.enumerated() {
            let saved = Array(keys[1].prefix(i))
            var run = market(saved)
            run.arrive()
            run.skip()
            for text in drafts {
                run.choose(text)
                XCTAssertNil(run.selection, text)
                XCTAssertFalse(run.check())
                XCTAssertEqual(market(saved + [text]).stage, .unavailable, text)
            }
        }
    }

    func testRetryReplaysOnlyMissesAcrossAllFormatsAndKeepsOriginalJournalScore() {
        let picks = ["5", "3", "AD", "D", "ABC", "B", "B", "9"]
        var run = market(picks)
        XCTAssertEqual(run.missed, [0, 1, 2, 3, 4])
        run.retry()
        for i in 0..<5 {
            XCTAssertEqual(run.index, i)
            XCTAssertEqual(run.stage, .ask)
            run.choose(keys[1][i])
            XCTAssertTrue(run.check())
            XCTAssertTrue(run.correct)
            run.advance()
        }
        XCTAssertEqual(run.stage, .results)
        XCTAssertEqual(run.retryPicks.count, 5)
        XCTAssertEqual(run.entry.picks, picks)
        XCTAssertEqual(store.score(run.entry), 3)
    }
}

final class StoryStrideTests: XCTestCase {
    func testSupportingSoleStaysFixedAsBodyTravelsAndTheOtherLegSwings() {
        for far in [false, true] {
            var previous: StoryStride?
            var highest: CGFloat = 0
            for i in -100...100 {
                let distance = CGFloat(i)
                let foot = StoryStride(distance: distance, far: far)
                let other = StoryStride(distance: distance, far: !far)
                XCTAssertTrue(foot.planted || other.planted)
                XCTAssertGreaterThanOrEqual(foot.lift, 0)
                if foot.planted {
                    XCTAssertEqual(foot.lift, 0)
                    if let previous, previous.planted {
                        XCTAssertEqual(foot.x + distance, previous.x + distance - 1, accuracy: 0.0001)
                    }
                }
                highest = max(highest, foot.lift)
                previous = foot
            }
            XCTAssertGreaterThan(highest, 13)
        }
    }
}

@MainActor
final class PracticePathTests: XCTestCase {
    func testUnitRouteKeepsAllStopsInOrder() throws {
        let store = TrailStore()
        let math = store.lessons(.math).filter(\.isStory)
        let previous = try XCTUnwrap(store.originalPairs(.math).first)
        let units = TrailUnit.groups(math + [previous])
        XCTAssertEqual(units.map { $0.stops.map(\.number) }, [[1,2,3], [4,5], [6,7]])
        let reading = store.lessons(.reading)
        XCTAssertEqual(TrailUnit.groups(reading).flatMap(\.stops).map(\.id), reading.map(\.id))
    }

    func testResumeRequiresAnUnfinishedCheckedAnswerAndTheSameItems() throws {
        let lessons = TrailStore().lessons(.math).filter(\.isStory)
        var notebook = Notebook()
        let stop = try XCTUnwrap(lessons.last)
        var visit = Entry(subject: .math, ids: stop.items.map(\.id))
        notebook.checkpoint[stop.id] = visit
        XCTAssertEqual(notebook.recommended(in: lessons)?.number, 1)
        visit.picks = [stop.items[0].answer]
        notebook.checkpoint[stop.id] = visit
        XCTAssertEqual(notebook.recommended(in: lessons)?.number, 7)
        notebook.checkpoint[stop.id] = Entry(subject: .math, ids: Array(visit.ids.reversed()), picks: visit.picks)
        XCTAssertNil(notebook.resume(stop))
        notebook.checkpoint[stop.id] = visit
        visit.picks = stop.items.map(\.answer)
        notebook.finished = [visit]
        XCTAssertNil(notebook.resume(stop))
        XCTAssertEqual(notebook.recommended(in: lessons)?.number, 1)
    }

    func testReplaysDoNotInflateCompletionOrMakeUpANewRecommendation() throws {
        let lessons = TrailStore().lessons(.math).filter(\.isStory)
        var notebook = Notebook()
        notebook.finished = lessons.map { Entry(subject: .math, ids: $0.items.map(\.id), picks: $0.items.map(\.answer)) }
        var replay = try XCTUnwrap(notebook.finished.first)
        let first = try XCTUnwrap(lessons.first)
        replay.id = UUID()
        notebook.finished.insert(replay, at: 0)
        XCTAssertNil(notebook.recommended(in: lessons))
        XCTAssertEqual(TrailUnit.groups(lessons).map { $0.completed(notebook) }, [3,2,2])
        XCTAssertEqual(notebook.lastResult(first)?.id, replay.id)
        replay.id = UUID()
        replay.picks = Array(replay.picks.prefix(1))
        notebook.checkpoint[first.id] = replay
        XCTAssertEqual(notebook.recommended(in: lessons)?.id, first.id)
        XCTAssertEqual(notebook.resume(first)?.id, replay.id)
    }

    func testRetryHasItsOwnProgressAndLeavesScoreIntact() throws {
        let lesson = try XCTUnwrap(TrailStore().lessons(.math).first)
        var picks = lesson.items.map(\.answer)
        picks[1] = "A"
        picks[7] = "A"
        let entry = Entry(subject: .math, ids: lesson.items.map(\.id), picks: picks)
        var run = StoryRun(items: lesson.items, entry: entry)
        XCTAssertTrue(run.needsReview)
        run.retry()
        XCTAssertEqual(run.questionTotal, 2)
        XCTAssertEqual(run.ordinal, 1)
        XCTAssertEqual(run.checked, 0)
        for (n, index) in [1, 7].enumerated() {
            XCTAssertEqual(run.index, index)
            XCTAssertEqual(run.ordinal, n + 1)
            run.choose(run.items[index].answer)
            XCTAssertTrue(run.check())
            XCTAssertFalse(run.check())
            XCTAssertEqual(run.checked, n + 1)
            run.advance()
        }
        XCTAssertEqual(run.stage, .results)
        XCTAssertEqual(run.entry.picks, picks)
        XCTAssertEqual(run.corrected, 2)
        XCTAssertFalse(run.needsReview)
    }
}

@MainActor
final class RadioStoryTests: XCTestCase {
    private let store = TrailStore()
    private let keys = [
        "B AC A CAB C D BD A", "C AD B D A BCA C AD", "B C CAB D AC B C A",
        "C B BD A C BCA D B", "B A BCA D AC B C A", "D AD B C CAB A D BC",
        "B D AC C A CAB B D"
    ].map { $0.split(separator: " ").map(String.init) }

    func testEveryRadioStoryHasDistinctArtAndConnectedConversations() throws {
        let episodes = store.lessons(.reading).filter(\.isStory)
        XCTAssertEqual(episodes.count, 7)
        XCTAssertEqual(Set(episodes.flatMap { $0.items.map(\.id) }).count, 56)
        XCTAssertEqual(Set(RadioStories.all.map(\.art)).count, 7)
        XCTAssertEqual(Set(episodes.flatMap(\.items).filter { $0.id.hasPrefix("sat-") }.map(\.id)),
                       Set(store.bank.filter { $0.section == Trail.reading.rawValue }.map(\.id)))
        XCTAssertTrue(Set(RadioStories.all.flatMap(\.ids)).isDisjoint(with: HarborLesson.all.flatMap(\.ids)))
        let units = TrailUnit.groups(episodes + store.originalPairs(.reading))
        XCTAssertEqual(units.map { $0.stops.map(\.number) }, [[1,2,3],[4,5],[6,7]])
        for unit in units { XCTAssertNotNil(UIImage(named: unit.island)) }
        for episode in episodes {
            let story = try XCTUnwrap(episode.story)
            XCTAssertTrue(story.isReading)
            XCTAssertFalse(story.isMarket || story.isLighthouse)
            XCTAssertNotNil(UIImage(named: story.art))
            XCTAssertNotNil(UIImage(named: episode.artwork))
            XCTAssertEqual(story.chapters.map(\.start), [0,3,6])
            XCTAssertEqual(story.chapters.map(\.steps.count), [3,3,3])
            XCTAssertEqual(story.exchanges.count, 8)
            XCTAssertEqual(Set(story.exchanges.map(\.target)).count, 8)
            for turn in story.exchanges {
                XCTAssertNotEqual(turn.first, turn.second)
                XCTAssertNotNil(UIImage(systemName: try XCTUnwrap(turn.symbol)), turn.target)
                XCTAssertFalse(turn.opener.isEmpty || turn.reply.isEmpty || turn.takeaway.isEmpty)
            }
            XCTAssertEqual(episode.items.map(\.answer), keys[episode.number - 1])
            for item in episode.items {
                XCTAssertEqual(item.section, Trail.reading.rawValue)
                XCTAssertFalse(item.explanation.isEmpty)
                XCTAssertEqual(Set(item.choices.map(\.text)).count, item.choices.count)
            }
        }
    }

    func testAllRadioLessonsCheckResumeAndRetryWithinSubject() {
        for (story, answers) in zip(RadioStories.all, keys) {
            let fresh = Entry(subject: .reading, ids: story.ids)
            let items = store.entries(fresh)
            var run = StoryRun(items: items, entry: fresh)
            let wrongSubject = Entry(subject: .math, ids: story.ids)
            XCTAssertEqual(StoryRun(items: items, entry: wrongSubject).stage, .unavailable)
            for (i, answer) in answers.enumerated() {
                run = StoryRun(items: items, entry: run.entry)
                XCTAssertEqual(run.index, i)
                XCTAssertEqual(run.stage, .explore)
                run.arrive()
                if [0,3,6].contains(i) {
                    for step in 0..<3 {
                        XCTAssertEqual(run.stage, .teach(step))
                        run.advance()
                    }
                }
                XCTAssertEqual(run.stage, .ask)
                XCTAssertFalse(run.check())
                if answer.count > 1 {
                    run.choose(String(answer.prefix(1)))
                    XCTAssertFalse(run.canCheck)
                }
                run.choose(i == 0 ? (answer == "A" ? "B" : "A") : answer)
                XCTAssertTrue(run.check())
                XCTAssertFalse(run.check())
                XCTAssertEqual(run.stage, .feedback)
                run.advance()
            }
            XCTAssertEqual(run.stage, .results)
            XCTAssertEqual(run.missed, [0])
            let original = run.entry
            run.retry()
            XCTAssertEqual(run.index, 0)
            run.choose(answers[0])
            XCTAssertTrue(run.check())
            run.advance()
            XCTAssertEqual(run.stage, .results)
            XCTAssertFalse(run.needsReview)
            XCTAssertEqual(run.entry, original)
            XCTAssertEqual(store.score(original), 7)
        }
    }
}
