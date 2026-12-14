import Foundation

/// A chapter starts at the corresponding zero-based question index.
struct StoryChapter {
    let start: Int
    let speaker, setting, art, skill: String
    let steps: [Step]

    struct Step {
        let line, example, note: String
        init(_ line: String, _ example: String, _ note: String) {
            self.line = line
            self.example = example
            self.note = note
        }
    }
}

enum StoryCourse {
    static let title = "Light the way"
    static let chapters = [
        StoryChapter(start: 0, speaker: "Pip", setting: "Ferry pier", art: "StoryPier", skill: "Keep both sides equal", steps: [
            .init("The last ferry needs our light! The beacon takes 12 bulbs. I have 5. How many more do we need?",
                  "x + 5 = 12", "The missing number is x. The equals sign means both sides have the same value."),
            .init("Let’s get x by itself. To undo adding 5, subtract 5 from both sides.",
                  "x + 5 − 5 = 12 − 5", "The +5 and −5 cancel. Doing the same thing on both sides keeps them equal."),
            .init("Seven more bulbs! Check by putting 7 back in for x.",
                  "x = 7", "7 + 5 = 12. To undo subtraction, add. To undo multiplication, divide.")
        ]),
        StoryChapter(start: 3, speaker: "Finch", setting: "Cliff trail", art: "StoryTrail", skill: "Work backward", steps: [
            .init("Two equal climbs and 3 extra steps take us up 15 steps. How long is each climb?",
                  "2x + 3 = 15", "Each climb has x steps. Two climbs give 2 × x, written as 2x. Add the 3 extra steps last."),
            .init("Undo the last operation first. Subtract the 3 extra steps on both sides.",
                  "2x = 12", "15 − 3 = 12. That’s the total for both climbs, so we still need to split it in two."),
            .init("Divide both sides by 2. Now we know the length of one climb!",
                  "x = 6", "12 ÷ 2 = 6. Check the full route with 2 × 6 + 3 = 15.")
        ]),
        StoryChapter(start: 6, speaker: "Dot", setting: "Lantern deck", art: "StoryBeacon", skill: "Build an equation", steps: [
            .init("The backup battery starts at 8 units. It gains 4 units a minute. When will it reach 20?",
                  "start + gain = total", "Let m be the number of minutes. The starting amount stays fixed. The gain depends on time."),
            .init("Each minute adds 4 units, so after m minutes we’ve added 4m units.",
                  "8 + 4m = 20", "Multiply the rate by the time. Add the starting charge once."),
            .init("Subtract the starting charge, then divide by the rate. Three minutes!",
                  "4m = 12 → m = 3", "20 − 8 = 12 and 12 ÷ 4 = 3. Check with 8 + 4 × 3 = 20. Now for the main lamp!")
        ])
    ]

    // The fifth question is the original SAT bank checkpoint. Keep its ID, answer and explanation.
    static let checkpoint = "sat-m-001"
    static let questions: [Item] = [
        item(1, "Inverse operations", "We packed 4 spare fuses and x more for a total of 11. In x + 4 = 11, what gets x alone?",
             ["Add 4", "Subtract 4", "Divide by 4", "Multiply by 4"], "B",
             "Subtract 4 from both sides. The +4 cancels, leaving x = 11 − 4 = 7 fuses."),
        item(2, "Inverse operations", "After Pip uses 3 meters of rope, 8 meters remain. If x − 3 = 8, how many meters did Pip start with?",
             ["5", "8", "24", "11"], "D",
             "Add 3 to both sides to undo the subtraction. That gives x = 8 + 3 = 11. Check with 11 − 3 = 8."),
        item(3, "Inverse operations", "Pip splits 18 batteries evenly among 3 crates. If 3x = 18, how many batteries are in each crate?",
             ["6", "15", "21", "54"], "A",
             "3x means 3 times x. Divide both sides by 3 to find one crate’s share. Each holds 18 ÷ 3 = 6 batteries."),
        item(4, "Linear equations", "The trail sign reads 4x + 3 = 23. Which equation is left after you subtract 3 from both sides?",
             ["4x = 26", "x = 20", "4x = 20", "7x = 23"], "C",
             "The +3 cancels and 23 − 3 = 20. Keep the 4 attached to x until you divide both sides by 4."),
        item(6, "Linear equations", "We’ve climbed 29 steps and need 6 more to finish five equal flights. If 5x − 6 = 29, how many steps are in one flight?",
             ["4.6", "5", "35", "7"], "D",
             "Add 6 to both sides to get 5x = 35. Divide by 5 to get x = 7. Check with 5 × 7 − 6 = 29."),
        item(7, "Modeling", "The main lamp starts with 6 units of charge. It gains 3 per minute. Which equation says it has 24 units after m minutes?",
             ["6 + 3m = 24", "6m + 3 = 24", "9m = 24", "6 + m = 24"], "A",
             "Count the starting 6 once. Each minute adds 3, so m minutes add 3m. The total is 6 + 3m = 24."),
        item(8, "Modeling", "The ferry is almost here! The lamp needs 24 units. With 6 units to start and 3 more per minute, how many minutes until it lights?",
             ["3", "8", "6", "18"], "C",
             "Solve 6 + 3m = 24. Subtract 6 to get 3m = 18, then divide by 3. After 6 minutes, 6 + 3 × 6 = 24 units.")
    ]

    static let ids = questions.prefix(4).map(\.id) + [checkpoint] + questions.dropFirst(4).map(\.id)

    /// For numerical questions, let the learner test a value in the original equation.
    static func substitution(for id: String) -> (left: String, right: String)? {
        switch id {
        case "harbor-m-2": return ("", "− 3 = 8")
        case "harbor-m-3": return ("3 ×", "= 18")
        case checkpoint: return ("3 ×", "+ 4 = 19")
        case "harbor-m-6": return ("5 ×", "− 6 = 29")
        case "harbor-m-8": return ("6 + 3 ×", "= 24")
        default: return nil
        }
    }

    private static func item(_ number: Int, _ topic: String, _ prompt: String, _ options: [String],
                             _ answer: String, _ explanation: String) -> Item {
        Item(id: "harbor-m-\(number)", section: Trail.math.rawValue, topic: topic, prompt: prompt,
             answer: answer, explanation: explanation,
             choices: zip(["A", "B", "C", "D"], options).map { Item.Choice(key: $0, text: $1) })
    }
}

/// Navigation and scoring are independent of the animation clock. A retry never edits an Entry.
struct StoryRun {
    enum Stage: Equatable { case explore, teach(Int), ask, feedback, results, unavailable }
    let items: [Item]
    let lesson: HarborLesson
    private(set) var entry: Entry
    private(set) var index: Int
    private(set) var stage: Stage
    private(set) var retrying = false
    private(set) var retryPicks = [Int: String]()
    private(set) var selection: String?

    init(items: [Item], entry: Entry) {
        self.items = items
        let match = HarborLesson.matching(entry.ids)
        lesson = match ?? .lighthouse
        self.entry = entry
        index = min(entry.picks.count, max(0, items.count - 1))
        stage = .unavailable
        guard let match, entry.subject == match.subject,
              items.allSatisfy({ $0.section == match.subject.rawValue }), items.map(\.id) == entry.ids,
              entry.picks.count <= items.count else { return }
        for i in items.indices {
            let mode = match.drills[i].mode
            guard mode.accepts(items[i].answer, for: items[i], complete: true) else { return }
            if i < entry.picks.count && !mode.accepts(entry.picks[i], for: items[i], complete: true) { return }
        }
        stage = finished ? .results : initialStage
    }

    var exchange: StoryExchange? {
        let stops = lesson.exchanges
        return stops.indices.contains(index) ? stops[index] : nil
    }
    var mode: HarborMode { lesson.drills[index].mode }
    var canCheck: Bool {
        guard stage == .ask, let selection else { return false }
        return mode.accepts(selection, for: items[index], complete: true)
    }
    var chapter: Int { lesson.chapter(at: index) }
    var finished: Bool { entry.picks.count == items.count }
    var missed: [Int] { entry.picks.indices.filter { items[$0].answer != entry.picks[$0] } }
    var correct: Bool { selection == items[index].answer }
    var checked: Int { retrying ? retryPicks.count : entry.picks.count }
    var questionTotal: Int { retrying ? missed.count : items.count }
    var ordinal: Int { retrying ? (missed.firstIndex(of: index) ?? 0) + 1 : index + 1 }
    var corrected: Int { retryPicks.filter { items[$0.key].answer == $0.value }.count }
    var needsReview: Bool { corrected < missed.count }

    private var initialStage: Stage {
        exchange == nil ? afterArrival : .explore
    }

    private var afterArrival: Stage {
        lesson.chapters[chapter].start == index ? .teach(0) : .ask
    }

    mutating func arrive() {
        guard stage == .explore else { return }
        stage = afterArrival
    }

    mutating func showExample() {
        guard stage == .ask else { return }
        stage = .teach(0)
    }

    mutating func skip() {
        guard case .teach = stage else { return }
        stage = .ask
    }

    mutating func choose(_ key: String?) {
        guard stage == .ask else { return }
        if let key, !mode.accepts(key, for: items[index], complete: false) { return }
        selection = key
    }

    @discardableResult
    mutating func check() -> Bool {
        guard canCheck, let selection else { return false }
        if retrying { retryPicks[index] = selection }
        else { entry.picks.append(selection) }
        stage = .feedback
        return true
    }

    mutating func advance() {
        switch stage {
        case .teach(let step):
            stage = step + 1 < lesson.chapters[chapter].steps.count ? .teach(step + 1) : .ask
        case .feedback:
            selection = nil
            if retrying, let next = missed.first(where: { $0 > index }) {
                index = next
                stage = .ask
            } else if finished {
                retrying = false
                stage = .results
            } else {
                index = entry.picks.count
                stage = initialStage
            }
        default: break
        }
    }

    mutating func retry() {
        guard stage == .results, let first = missed.first else { return }
        index = first
        retrying = true
        retryPicks = [:]
        stage = .ask
    }
}
