import Foundation

enum HarborMode: Equatable {
    case choice, number, count, pair, order

    func accepts(_ draft: String, for item: Item, complete: Bool) -> Bool {
        switch self {
        case .choice:
            return item.choices.contains { $0.key == draft }
        case .number, .count:
            if self == .number && draft == "-" { return !complete }
            guard let n = Int(draft), String(n) == draft else { return false }
            return self == .count ? (1...12).contains(n) : abs(Double(n)) <= 9_999_999
        case .pair, .order:
            let needed = self == .pair ? 2 : item.choices.count
            let keys = Set(item.choices.map(\.key))
            return !draft.isEmpty && (complete ? draft.count == needed : draft.count <= needed)
                && Set(draft).count == draft.count && draft.allSatisfy { keys.contains(String($0)) }
                && (self != .pair || String(draft.sorted()) == draft)
        }
    }

    func display(_ key: String, for item: Item) -> String {
        if self == .pair || self == .order {
            return key.map { item.text(for: String($0)) }.joined(separator: self == .pair ? " and " : " → ")
        }
        return item.text(for: key)
    }
}

/// Each custom exercise keeps the original notebook format. Only a checked
/// canonical string is saved, never an incomplete draft or the learner’s typing.
enum HarborDrill {
    case bank(String)
    case choice(String, String, [String], String, String)
    case number(String, String, String, String)
    case count(String, String, Int, String)
    case pair(String, String, [String], String, String)
    case order(String, String, [String], String, String)

    var mode: HarborMode {
        switch self {
        case .bank, .choice: return .choice
        case .number: return .number
        case .count: return .count
        case .pair: return .pair
        case .order: return .order
        }
    }

    func makeItem(id: String) -> Item? {
        func question(_ topic: String, _ prompt: String, _ options: [String], _ answer: String, _ why: String) -> Item {
            Item(id: id, section: Trail.math.rawValue, topic: topic, prompt: prompt,
                 answer: answer, explanation: why,
                 choices: zip(["A", "B", "C", "D"], options).map { Item.Choice(key: $0, text: $1) })
        }
        switch self {
        case .bank: return nil
        case let .choice(topic, prompt, options, answer, why),
             let .pair(topic, prompt, options, answer, why),
             let .order(topic, prompt, options, answer, why):
            return question(topic, prompt, options, answer, why)
        case let .number(topic, prompt, answer, why):
            return question(topic, prompt, [], answer, why)
        case let .count(topic, prompt, answer, why):
            return question(topic, prompt, [], String(answer), why)
        }
    }
}

struct HarborLesson {
    let number: Int
    let title, blurb, ending, payoff, art: String
    let chapters: [StoryChapter]
    let drills: [HarborDrill]
    let ids: [String]

    init(number: Int, title: String, blurb: String, ending: String, payoff: String,
         art: String, chapters: [StoryChapter], drills: [HarborDrill]) {
        self.number = number
        self.title = title
        self.blurb = blurb
        self.ending = ending
        self.payoff = payoff
        self.art = art
        self.chapters = chapters
        self.drills = drills
        self.ids = drills.enumerated().map { index, drill in
            if case let .bank(id) = drill { return id }
            return "harbor-\(number)-\(index + 1)"
        }
    }

    var isMarket: Bool { number == 2 }
    func chapter(at index: Int) -> Int { chapters.lastIndex { $0.start <= index } ?? 0 }

    static let lighthouse = HarborLesson(
        number: 1, title: StoryCourse.title,
        blurb: "Solve linear equations with Pip, Finch and Dot to guide the last ferry home.",
        ending: "The ferry made it home!",
        payoff: "Your equations kept the beacon lit. Tomorrow the harbor is throwing a lantern festival. First stop, the market!",
        art: "StoryPier", chapters: StoryCourse.chapters, drills: StoryCourse.ids.map(HarborDrill.bank)
    )

    static let all: [HarborLesson] = [.lighthouse, .market, .bakery, .kites, .fair, .ferry, .festival]
    static func matching(_ ids: [String]) -> HarborLesson? { all.first { $0.ids == ids } }
    static let customItems: [String: Item] = {
        var list = StoryCourse.questions
        for story in all {
            list += zip(story.drills, story.ids).compactMap { $0.makeItem(id: $1) }
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
    }()
}

extension TrailLesson {
    var story: HarborLesson? { HarborLesson.matching(items.map(\.id)) }
    var isStory: Bool { story != nil }
}
