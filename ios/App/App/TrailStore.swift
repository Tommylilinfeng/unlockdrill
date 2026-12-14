import SwiftUI
import WebKit

enum Trail: String, Codable, CaseIterable, Identifiable {
    case reading = "Reading and Writing", math = "Math"
    var id: Self { self }
    var guide: String { self == .math ? "Dot" : "Finch" }
    var badge: String { self == .math ? "MathStamp" : "ReadingStamp" }
    var tint: Color { self == .math ? Color(red: 0.48, green: 0.30, blue: 0.06) : .pine }
    var wash: Color { self == .math ? .sand : .mintPaper }
}

struct Item: Codable, Identifiable {
    struct Choice: Codable, Identifiable {
        let key, text: String
        var id: String { key }
    }
    let id, section, topic, prompt, answer, explanation: String
    let choices: [Choice]
    func text(for key: String) -> String { choices.first { $0.key == key }?.text ?? key }
}

struct TrailLesson: Identifiable {
    let subject: Trail
    let number: Int
    let items: [Item]
    var id: String { items.map(\.id).joined(separator: "+") }
    var title: String {
        if let story { return story.title }
        if subject == .reading && number == 2 { return "Sentence mechanics" }
        return items.first?.topic ?? subject.rawValue
    }
}

struct Entry: Codable, Identifiable, Equatable {
    var id = UUID()
    let subject: Trail
    let ids: [String]
    var picks: [String] = []
    var date: Date?
}

struct Notebook: Codable, Equatable {
    var onboarded = false
    var imported = false
    var subject: Trail = .reading
    var days = 3
    var checkpoint: [String: Entry] = [:]
    var finished: [Entry] = []
    var oldScores: [String: String] = [:]
}

@MainActor
final class TrailStore: ObservableObject {
    static let key = "unlockdrill.native.notebook.v1"
    private static let ownerKey = "unlockdrill.native.notebook.owner.v1"
    private var storageKey: String
    @Published var book: Notebook { didSet {
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome { return }
        #endif
        if let data = try? JSONEncoder().encode(book) { UserDefaults.standard.set(data, forKey: storageKey) }
        schedulePush()
    }}
    /// The storage key whose notebook has been merged with the account copy. Pushing waits for it,
    /// so a new phone can't overwrite the saved journal with an empty one.
    private var syncedKey: String?
    private var pushTask: Task<Void, Never>?
    enum JournalStatus { case checking, saving, saved, retry, unreadable, preview }
    @Published private(set) var journalStatus = JournalStatus.checking
    @Published var accountEmail: String?
    @Published var accountReady = false
    @Published var serviceAvailable = false
    /// False until the saved sign-in has been read, so the app doesn't flash the sign-in screen.
    @Published var accountChecked = false
    private weak var web: WKWebView?
    var startBridge: (() -> WKWebView?)?
    private var connection: Task<Void, Never>?
    var restoringOwner: Bool { storageKey != Self.key && (!serviceAvailable || !accountChecked) }
    private var owner: String { String(storageKey.dropFirst(Self.key.count + 1)) }
    let bank: [Item]

    init() {
        storageKey = Self.key + (UserDefaults.standard.string(forKey: Self.ownerKey).map { "." + $0 } ?? "")
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome { storageKey = Self.key }
        else if Self.previewReading { storageKey = Self.key + ".preview.reading-story" }
        else if Self.previewTrail {
            storageKey = Self.key + (ProcessInfo.processInfo.arguments.contains("-uiChecks") ? ".qa.trail" : ".preview.trail")
        } else if Self.previewStory { storageKey = Self.key + ".preview.math-story" }
        #endif
        let data = UserDefaults.standard.data(forKey: storageKey)
        var loaded = data.flatMap { try? JSONDecoder().decode(Notebook.self, from: $0) } ?? Notebook()
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome { loaded = Notebook() }
        if Self.previewStory && (data == nil || !Self.previewTrail) {
            loaded.subject = Self.previewReading ? .reading : .math
        }
        #endif
        book = loaded
        if let url = Bundle.main.url(forResource: "questions.sat", withExtension: "json", subdirectory: "public"),
           let bytes = try? Data(contentsOf: url), let items = try? JSONDecoder().decode([Item].self, from: bytes) {
            bank = items
        } else { bank = [] }
    }

    #if DEBUG && targetEnvironment(simulator)
    static let previewWelcome = ProcessInfo.processInfo.arguments.contains("-uiOnboarding")
    static var previewTrail: Bool { ProcessInfo.processInfo.arguments.contains("-previewTrail") }
    static var previewReading: Bool { ProcessInfo.processInfo.arguments.contains("-previewReadingStory") }
    static var previewStory: Bool { previewReading || previewTrail || ProcessInfo.processInfo.arguments.contains("-previewMathStory") }
    #endif

    private func resolve(_ ids: [String]) -> [Item] {
        ids.compactMap { id in
            bank.first { $0.id == id } ?? HarborLesson.customItems[id]
        }
    }

    func lessons(_ subject: Trail) -> [TrailLesson] {
        let episodes = HarborLesson.course(subject)
        let course = episodes.compactMap { lesson -> TrailLesson? in
            let items = resolve(lesson.ids)
            guard items.count == lesson.ids.count else { return nil }
            return TrailLesson(subject: subject, number: lesson.number, items: items)
        }
        // Keep a former two-question lesson visible until its existing attempt finishes.
        let saved = originalPairs(subject).filter { book.resume($0) != nil }
        return course + saved.enumerated().map { i, pair in
            TrailLesson(subject: subject, number: episodes.count + i + 1, items: pair.items)
        }
    }

    func originalPairs(_ subject: Trail) -> [TrailLesson] {
        let first = ["sat-rw-003", "sat-rw-004"]
        let items = bank.filter { $0.section == subject.rawValue }
        let ordered = items.filter { first.contains($0.id) } + items.filter { !first.contains($0.id) }
        var result: [TrailLesson] = []
        for i in stride(from: 0, to: ordered.count, by: 2) {
            result.append(TrailLesson(subject: subject, number: result.count + 1,
                                      items: Array(ordered[i..<min(i + 2, ordered.count)])))
        }
        return result
    }

    func entries(_ entry: Entry) -> [Item] {
        resolve(entry.ids)
    }

    func score(_ entry: Entry) -> Int {
        zip(entries(entry), entry.picks).filter { $0.0.answer == $0.1 }.count
    }

    func pickUp(_ lesson: TrailLesson) -> Entry {
        let ids = lesson.items.map(\.id)
        if let entry = book.resume(lesson) { return entry }
        return Entry(subject: lesson.subject, ids: ids)
    }

    func save(_ entry: Entry) {
        guard !entry.picks.isEmpty, entry.picks.count < entry.ids.count else { return }
        book.checkpoint[entry.ids.joined(separator: "+")] = entry
    }

    func finish(_ entry: Entry) {
        guard entry.picks.count == entry.ids.count, !entry.ids.isEmpty,
              !book.finished.contains(where: { $0.id == entry.id }) else { return }
        var result = entry
        result.date = Date()
        var updated = book
        updated.finished.insert(result, at: 0)
        updated.checkpoint.removeValue(forKey: entry.ids.joined(separator: "+"))
        book = updated
    }

    var practiceDays: Int {
        let cal = Calendar.autoupdatingCurrent
        guard let week = cal.dateInterval(of: .weekOfYear, for: Date()) else { return 0 }
        return Set(book.finished.compactMap(\.date).filter { week.contains($0) }.map { cal.startOfDay(for: $0) }).count
    }

    func restoreOnLaunch() async {
        // A known signed-out device has no session to restore. Older installs still need the
        // initial Capacitor migration, and saved owners must always pass the session check.
        if storageKey == Self.key && book.imported && !book.onboarded {
            accountChecked = true
            return
        }
        await connect()
    }

    func connect() async {
        if let connection { await connection.value; return }
        guard !accountReady else { return }
        if restoringOwner { accountChecked = false }
        let pending = Task { await readSession() }
        connection = pending
        await pending.value
        connection = nil
    }

    func prepareAccount() async -> Bool {
        if !accountReady { await connect() }
        return accountReady
    }

    private func readSession() async {
        defer { if !accountChecked { accountChecked = true } }
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome {
            accountReady = true
            serviceAvailable = true
            return
        }
        #endif
        await Task.yield()
        if web == nil { web = startBridge?() }
        guard let web else { return }
        for _ in 0..<100 {
            if Task.isCancelled { return }
            if (try? await web.evaluateJavaScript("typeof window.unlockDrillService !== 'undefined'") as? Bool) == true { break }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        guard let data = try? await service("return await window.unlockDrillService.state()") else { return }
        accountReady = data["configured"] as? Bool == true
        useAccount(data["userID"] as? String, email: data["email"] as? String)
        serviceAvailable = true
        // Once the local session is confirmed, an existing notebook can render immediately.
        if accountEmail == nil || book.onboarded { accountChecked = true }
        let requestedKey = storageKey
        await pullJournal()
        guard storageKey == requestedKey, !book.imported else { return }
        var updated = book
        if !updated.onboarded, let plan = data["plan"] as? [String: Any] {
            updated.subject = plan["subject"] as? String == "math" ? .math : .reading
            if let days = plan["days"] as? Int, [2,3,5].contains(days) { updated.days = days }
        }
        for row in data["old"] as? [[String: Any]] ?? [] {
            guard let name = row["subject"] as? String, let subject = Trail(rawValue: name) else { continue }
            if let score = row["score"] as? String, score.range(of: #"^\d+ of \d+$"#, options: .regularExpression) != nil {
                updated.oldScores[name] = score
            }
            if let saved = row["checkpoint"] as? [String: Any],
               let ids = saved["ids"] as? [String], let picks = saved["picks"] as? [String],
               let lesson = originalPairs(subject).first(where: { $0.items.map(\.id) == ids }),
               updated.checkpoint[lesson.id] == nil, picks.count < ids.count, zip(lesson.items, picks).allSatisfy({ item, pick in item.choices.contains { $0.key == pick } }) {
                updated.checkpoint[lesson.id] = Entry(subject: subject, ids: ids, picks: picks)
            }
        }
        updated.imported = true
        book = updated
    }

    func useAccount(_ userID: String?, email: String?, adoptGuest: Bool = false) {
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome {
            accountEmail = email
            if email == nil { book = Notebook() }
            return
        }
        #endif
        let nextKey = Self.key + (userID.map { "." + $0 } ?? "")
        accountEmail = email
        guard storageKey != nextKey else { return }
        let defaults = UserDefaults.standard
        let guest = storageKey == Self.key && adoptGuest ? book : nil
        let data = defaults.data(forKey: nextKey)
        var next = data.flatMap { try? JSONDecoder().decode(Notebook.self, from: $0) } ?? Notebook()
        if let guest {
            let existing = Set(next.finished.map(\.id))
            next.finished = (next.finished + guest.finished.filter { !existing.contains($0.id) }).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
            next.checkpoint.merge(guest.checkpoint) { saved, _ in saved }
            next.oldScores.merge(guest.oldScores) { saved, _ in saved }
            if data == nil { next.days = guest.days; next.subject = guest.subject }
            next.onboarded = next.onboarded || guest.onboarded
            next.imported = next.imported || guest.imported
        }
        // Signing back in waits for a fresh pull before pushing, so a stale copy can't overwrite newer lessons.
        pushTask?.cancel()
        journalStatus = .checking
        syncedKey = nil
        storageKey = nextKey
        book = next
        defaults.set(userID, forKey: Self.ownerKey)
        if guest != nil {
            var fresh = Notebook()
            fresh.imported = true
            if let bytes = try? JSONEncoder().encode(fresh) { defaults.set(bytes, forKey: Self.key) }
        }
    }

    /// After the account is deleted online, forget its notebook here and return to sign-in.
    func dropAccount() {
        let deleted = storageKey
        useAccount(nil, email: nil)
        if deleted != Self.key { UserDefaults.standard.removeObject(forKey: deleted) }
    }

    func restoreInBackground() {
        Task { await pullJournal() }
    }

    /// Merges the journal saved with the account into this iPhone's copy, then starts pushing changes.
    func pullJournal() async {
        guard accountEmail != nil else { return }
        #if DEBUG && targetEnvironment(simulator)
        if Self.previewWelcome { journalStatus = .preview; return }
        #endif
        let key = storageKey
        journalStatus = .checking
        syncedKey = nil
        let result = try? await service("return await window.unlockDrillService.loadJournal(owner)", arguments: ["owner": owner])
        guard key == storageKey else { return }
        guard result?["ok"] as? Bool == true, let object = result?["journal"] else {
            journalStatus = .retry
            return
        }
        if !(object is NSNull) {
            // A saved journal this version can't read stays unsynced, so pushing never replaces it.
            guard object is [String: Any], let data = try? JSONSerialization.data(withJSONObject: object),
                  let remote = try? Self.syncDecoder.decode(Notebook.self, from: data) else {
                journalStatus = .unreadable
                return
            }
            let merged = Self.merge(book, remote)
            if merged != book { book = merged }
            if merged.matchesServer(remote) { syncedKey = key; journalStatus = .saved; return }
        }
        syncedKey = key
        schedulePush()
    }

    static func merge(_ local: Notebook, _ remote: Notebook) -> Notebook {
        var out = local
        let known = Set(local.finished.map(\.id))
        out.finished = (local.finished + remote.finished.filter { !known.contains($0.id) })
            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        out.checkpoint = remote.checkpoint.merging(local.checkpoint) { _, mine in mine }
        out.oldScores = remote.oldScores.merging(local.oldScores) { _, mine in mine }
        if !local.onboarded { out.subject = remote.subject; out.days = remote.days }
        out.onboarded = local.onboarded || remote.onboarded
        out.imported = local.imported || remote.imported
        return out
    }

    private static let syncEncoder: JSONEncoder = { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e }()
    private static let syncDecoder: JSONDecoder = { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }()

    private func schedulePush() {
        guard accountEmail != nil, syncedKey == storageKey else { return }
        pushTask?.cancel()
        if journalStatus != .saving { journalStatus = .saving }
        let snapshot = book, key = storageKey
        pushTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard let self, !Task.isCancelled, key == self.storageKey else { return }
            guard let data = try? Self.syncEncoder.encode(snapshot),
                  let object = try? JSONSerialization.jsonObject(with: data) else { self.journalStatus = .retry; return }
            let result = try? await self.service("return await window.unlockDrillService.saveJournal(journal, owner)",
                                                arguments: ["journal": object, "owner": self.owner])
            guard !Task.isCancelled, key == self.storageKey else { return }
            self.journalStatus = result?["ok"] as? Bool == true ? .saved : .retry
        }
    }

    func service(_ script: String, arguments: [String: Any] = [:]) async throws -> [String: Any] {
        #if DEBUG && targetEnvironment(simulator)
        // Explicit UI test fixture. Isolated from WebKit, UserDefaults and real sign-in.
        if Self.previewWelcome {
            if script.contains(".authenticate(") {
                return ["ok": true, "account": ["id": "preview", "email": "student@example.invalid"]]
            }
            return ["ok": script.contains(".logout(")]
        }
        #endif
        guard let web, web.url?.scheme == "capacitor", web.url?.host == "localhost" else { throw URLError(.notConnectedToInternet) }
        let value = try await web.callAsyncJavaScript(script, arguments: arguments, in: nil, contentWorld: .page)
        guard let object = value as? [String: Any] else { throw URLError(.cannotParseResponse) }
        return object
    }
}

// Use the original ordered IDs. A replay has its own identity even after a previous finish.
extension Notebook {
    /// ISO 8601 cloud dates omit fractions. Preserve local timestamps and compare the wire precision only.
    func matchesServer(_ remote: Notebook) -> Bool {
        if self == remote { return true }
        guard finished.count == remote.finished.count else { return false }
        var copy = self
        for i in copy.finished.indices {
            if let date = copy.finished[i].date {
                copy.finished[i].date = Date(timeIntervalSince1970: floor(date.timeIntervalSince1970))
            }
        }
        return copy == remote
    }

    func resume(_ lesson: TrailLesson) -> Entry? {
        guard let entry = checkpoint[lesson.id], entry.subject == lesson.subject,
              entry.ids == lesson.items.map(\.id), !entry.picks.isEmpty,
              entry.picks.count < entry.ids.count, !finished.contains(where: { $0.id == entry.id })
        else { return nil }
        return entry
    }

    func lastResult(_ lesson: TrailLesson) -> Entry? {
        let ids = lesson.items.map(\.id)
        return finished.first { $0.subject == lesson.subject && $0.ids == ids && $0.picks.count == ids.count }
    }

    func recommended(in lessons: [TrailLesson]) -> TrailLesson? {
        lessons.first { resume($0) != nil } ?? lessons.first { lastResult($0) == nil }
    }
}
