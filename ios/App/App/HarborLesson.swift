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

    func makeItem(id: String, subject: Trail = .math) -> Item? {
        func question(_ topic: String, _ prompt: String, _ options: [String], _ answer: String, _ why: String) -> Item {
            Item(id: id, section: subject.rawValue, topic: topic, prompt: prompt,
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

/// Two lines before the task and a story beat after the learner checks it.
struct StoryExchange {
    let target, first, opener, second, reply, takeaway: String
    let symbol: String?

    init(_ target: String, _ first: String, _ opener: String, _ second: String,
         _ reply: String, _ takeaway: String, symbol: String? = nil) {
        self.symbol = symbol
        self.target = target
        self.first = first
        self.opener = opener
        self.second = second
        self.reply = reply
        self.takeaway = takeaway
    }

    /// The footer is also a named alternative to tapping the illustrated prop.
    var action: String {
        if symbol != nil { return "Inspect the " + target.lowercased() }
        let verb: String
        switch target {
        case "Stars", "Patches", "Tickets", "Seats": verb = "Count"
        case "Lanterns": verb = "Load"
        case "Pins", "Badges", "Cookies": verb = "Sort"
        case "Ribbon", "Fabric", "Frame", "Patch", "Banner", "Pier": verb = "Measure"
        case "Glaze", "Timer", "Dial", "Tally", "Cargo", "Clock", "Buoy", "Waves", "Posts": verb = "Check"
        case "Ruler", "Wheel", "Compass": verb = "Use"
        case "Lock": verb = "Open"
        case "Arrow", "Parade": verb = "Follow"
        case "Order", "Map", "Pattern": verb = "Read"
        case "Boxes": verb = "Pack"
        case "Lantern": verb = "Light"
        case "Drum": verb = "Play"
        default: verb = "Visit"
        }
        return verb + " the " + target.lowercased()
    }

    func partner(of name: String) -> String { name == first ? second : first }
}

struct HarborLesson {
    let number: Int
    let subject: Trail
    private let dialogue: [StoryExchange]?
    var isReading: Bool { subject == .reading }
    var isLighthouse: Bool { subject == .math && number == 1 }
    var section: String { isReading ? "R&W" : "Math" }
    let title, blurb, ending, payoff, art: String
    let chapters: [StoryChapter]
    let drills: [HarborDrill]
    let ids: [String]

    init(number: Int, title: String, blurb: String, ending: String, payoff: String,
         art: String, chapters: [StoryChapter], drills: [HarborDrill],
         subject: Trail = .math, dialogue: [StoryExchange]? = nil) {
        self.subject = subject
        self.dialogue = dialogue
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
            if subject == .reading { return "signal-\(number)-\(index + 1)" }
            return "harbor-\(number)-\(index + 1)"
        }
    }

    var isMarket: Bool { subject == .math && number == 2 }
    var exchanges: [StoryExchange] {
        if let dialogue { return dialogue }
        return isMarket ? Self.marketStops : Self.conversations[number] ?? []
    }

    func teacher(at index: Int, step: Int) -> String {
        let example = chapters[chapter(at: index)]
        guard step == 1, exchanges.indices.contains(example.start) else { return example.speaker }
        return exchanges[example.start].partner(of: example.speaker)
    }

    func chapter(at index: Int) -> Int { chapters.lastIndex { $0.start <= index } ?? 0 }

    static let lighthouse = HarborLesson(
        number: 1, title: StoryCourse.title,
        blurb: "Solve linear equations with Pip, Finch and Dot to guide the last ferry home.",
        ending: "The ferry made it home!",
        payoff: "Your equations kept the beacon lit. Tomorrow the harbor is throwing a lantern festival. First stop, the market!",
        art: "StoryPier", chapters: StoryCourse.chapters, drills: StoryCourse.ids.map(HarborDrill.bank)
    )

    static let all: [HarborLesson] = [.lighthouse, .market, .bakery, .kites, .fair, .ferry, .festival]
    static func course(_ subject: Trail) -> [HarborLesson] { subject == .math ? all : RadioStories.all }
    static let catalog = all + RadioStories.all
    static func matching(_ ids: [String]) -> HarborLesson? { catalog.first { $0.ids == ids } }
    static let customItems: [String: Item] = {
        var list = StoryCourse.questions
        for story in catalog {
            list += zip(story.drills, story.ids).compactMap { $0.makeItem(id: $1, subject: story.subject) }
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
    }()
}

extension TrailLesson {
    var story: HarborLesson? { HarborLesson.matching(items.map(\.id)) }
    var isStory: Bool { story != nil }
}
