import SwiftUI
import FamilyControls

extension BlockStore {
    var status: String {
        let state = self.state
        let now = Date()
        let time: (Date) -> String = { $0.formatted(date: .omitted, time: .shortened) }
        let ask = state.questionsPerUnlock == 1 ? "one question" : "\(state.questionsPerUnlock) questions"
        if !state.enabled { return "Off. Nothing is blocked." }
        if let until = state.pausedUntil, state.isPaused() { return "Paused until \(BlockStore.moment(until))." }
        if let until = state.unlockedUntil, state.isUnlocked() { return "Unlocked until \(time(until))." }
        guard state.scheduled else { return "On. Opening a chosen app asks for \(ask) first." }
        if let end = state.activeSchedules.compactMap({ $0.end(containing: now) }).max() {
            return "Blocking now, until \(BlockStore.moment(end))."
        }
        if let next = state.activeSchedules.compactMap({ $0.nextStart(after: now) }).min() {
            return "Apps are open now. Blocking starts \(BlockStore.moment(next))."
        }
        return "On a schedule, but no block times are on yet."
    }

    /// "4:00 PM" today, "tomorrow at 4:00 PM", or "Mon at 4:00 PM".
    static func moment(_ date: Date) -> String {
        let time = date.formatted(date: .omitted, time: .shortened)
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return time }
        if calendar.isDateInTomorrow(date) { return "tomorrow at \(time)" }
        return "\(date.formatted(.dateTime.weekday(.abbreviated))) at \(time)"
    }
}

extension BlockSchedule {
    var daysText: String {
        let symbols = Calendar.current.shortWeekdaySymbols
        if days.count == 7 { return "Every day" }
        if days == [2, 3, 4, 5, 6] { return "Weekdays" }
        if days == [1, 7] { return "Weekends" }
        return Calendar.current.orderedWeekdays.filter(days.contains).map { symbols[$0 - 1] }.joined(separator: ", ")
    }
    var timeText: String { "\(Self.clock(start))–\(Self.clock(end))\(overnight ? " next day" : "")" }
    var summary: String { "\(daysText) · \(timeText)" }

    static func clock(_ minutes: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}

extension Calendar {
    /// Weekday numbers starting from this locale's first day of the week.
    var orderedWeekdays: [Int] { (0..<7).map { (firstWeekday - 1 + $0) % 7 + 1 } }
}

struct BlockSettings: View {
    @ObservedObject var blocker: BlockStore
    @State private var picking = false
    @State private var selection = FamilyActivitySelection()
    @State private var editing: ScheduleDraft?
    @State private var pauseUntil = Date().addingTimeInterval(2 * 3600)

    @State private var requesting = false

    var body: some View {
        Group {
            if blocker.authorized || blocker.state.enabled { controls }
            else { introduction }
        }.navigationTitle("App blocking").navigationBarTitleDisplayMode(.inline).tint(.fern)
            .onAppear { blocker.refresh() }
    }

    private var introduction: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    GuideSays(guide: "Pip", line: "You choose which apps. I’ll bring the questions!")
                    WelcomeTitle(text: "Take a practice break")
                    if blocker.denied {
                        Label("Screen Time access is off. In iPhone Settings → Screen Time, allow UnlockDrill and choose your apps again.", systemImage: "info.circle.fill")
                            .font(.callout.weight(.semibold)).foregroundStyle(Color.pine)
                    }
                    if !blocker.notice.isEmpty { FieldError(text: blocker.notice) }
                    BlockingGuide(minutes: blocker.state.windowMinutes)
                }.padding(20)
            }
            Button(requesting ? "One moment…" : "Allow Screen Time access") {
                guard !requesting else { return }
                requesting = true
                Task { await blocker.requestAccess(); requesting = false }
            }.buttonStyle(ChunkyButtonStyle()).disabled(requesting)
                .accessibilityIdentifier("blocking.allow")
                .padding(.horizontal, 20).padding(.vertical, 12)
        }.frame(maxWidth: 560).frame(maxWidth: .infinity).foregroundStyle(Color.ink)
            .background(Color.white.ignoresSafeArea())
    }

    private var controls: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    Stamp(name: blocker.state.shouldShield() ? "PathShield" : "PathUnlock", size: 52)
                    Text(blocker.status).font(.system(.headline, design: .rounded).weight(.bold)).foregroundStyle(Color.pine)
                }
                Toggle("Block these apps", isOn: Binding(get: { blocker.state.enabled },
                    set: { on in Task { await blocker.setEnabled(on) } }))
                    .tint(.fern).disabled(!blocker.state.enabled && (!blocker.authorized || !blocker.state.hasSelection))
                if !blocker.state.enabled {
                    Text("For Instagram alone, expand its category and choose just Instagram. Check your hours below before turning on blocking.")
                        .font(.system(.subheadline, design: .rounded)).foregroundStyle(Color.ink)
                }
            }.listRowBackground(Color.seaFoam)
            if blocker.state.enabled { pauseSection }
            if !blocker.authorized {
                Section {
                    if blocker.denied {
                        Text("Screen Time access is off. On your iPhone, open Settings → Screen Time, allow UnlockDrill, then choose your apps again.")
                    }
                    Button { Task { await blocker.requestAccess() } } label: { Label("Allow Screen Time access", systemImage: "hourglass") }
                } footer: {
                    Text("Apple asks for your permission. UnlockDrill gets private tokens for the apps you pick, never their names or how you use them. You can turn access off anytime in iPhone Settings › Screen Time.")
                }
            } else {
                Section("Apps to block") {
                    Button(blocker.state.hasSelection ? "Change apps" : "Choose apps") {
                        selection = blocker.state.selection
                        picking = true
                    }
                    let picked = blocker.state.selection
                    ForEach(Array(picked.applicationTokens), id: \.self) { Label($0) }
                    ForEach(Array(picked.categoryTokens), id: \.self) { Label($0) }
                    ForEach(Array(picked.webDomainTokens), id: \.self) { Label($0) }
                }
                if blocker.state.enabled && blocker.notificationsOff {
                    Section {
                        Label("Notifications are off, so the shield can’t send your question. Open UnlockDrill yourself after tapping the shield, or turn notifications on.", systemImage: "bell.slash")
                            .foregroundStyle(Color.ink)
                        Button("Turn on notifications") {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) { UIApplication.shared.open(url) }
                        }
                    }
                }
                when
                Section {
                    Picker("After answering, open apps for", selection: Binding(get: { blocker.state.windowMinutes },
                                                                                   set: { blocker.setWindow($0) })) {
                        ForEach(BlockShared.windows, id: \.self) { Text(Self.duration($0)).tag($0) }
                    }
                    Picker("Questions per unlock", selection: Binding(get: { blocker.state.questionsPerUnlock },
                                                                      set: { blocker.setQuestions($0) })) {
                        ForEach(BlockShared.questionCounts, id: \.self) { Text("\($0)").tag($0) }
                    }
                } header: { Text("Unlocking") } footer: {
                    Text("Skip stays available on every question, and any answer counts, right or wrong.")
                }
            }
            if !blocker.notice.isEmpty { Section { Text(blocker.notice) } }
        }
        .familyActivityPicker(isPresented: $picking, selection: $selection)
        .onChange(of: selection) { if $0 != blocker.state.selection { blocker.choose($0) } }
        .sheet(item: $editing) { draft in
            ScheduleEditor(schedule: draft.schedule, isNew: draft.isNew,
                           save: { blocker.save($0) }, delete: { blocker.delete($0) })
        }
    }

    @ViewBuilder private var when: some View {
        let state = blocker.state
        Section {
            Picker("When to block", selection: Binding(get: { state.scheduled }, set: { blocker.setScheduled($0) })) {
                Text("All the time").tag(false)
                Text("On a schedule").tag(true)
            }.pickerStyle(.segmented)
            if state.scheduled {
                ForEach(state.schedules) { schedule in
                    Button { editing = ScheduleDraft(schedule: schedule, isNew: false) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: schedule.on ? "calendar.badge.clock" : "calendar").font(.title3)
                                .foregroundStyle(schedule.on ? Color.fern : Color.quietInk).frame(width: 30)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(schedule.name).font(.headline).foregroundStyle(Color.ink)
                                Text(schedule.on ? schedule.summary : "Off · \(schedule.summary)").font(.subheadline).foregroundStyle(Color.quietInk)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(Color.quietInk)
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityHint("Edit this block time")
                }
                if state.schedules.count < BlockShared.maxSchedules {
                    Menu {
                        ForEach(BlockSchedule.presets) { preset in
                            Button { editing = ScheduleDraft(schedule: preset.copy(), isNew: true) } label: {
                                Text(preset.name); Text(preset.summary)
                            }
                        }
                        Button { editing = ScheduleDraft(schedule: BlockSchedule(name: "Block time"), isNew: true) } label: {
                            Label("Custom days and times", systemImage: "slider.horizontal.3")
                        }
                    } label: { Label("Add a block time", systemImage: "plus.circle.fill") }
                }
            }
        } header: { Text("When") } footer: {
            Text(state.scheduled ? "Outside these times your apps open normally. Overnight times run into the next morning."
                                 : "Your chosen apps ask for a question any time you open them.")
        }
    }

    private var pauseSection: some View {
        Section {
            if blocker.state.isPaused() {
                Button("Resume blocking now") { blocker.resume() }
            } else {
                Button("Pause for 1 hour") { blocker.pause(minutes: 60) }
                Button("Pause for 4 hours") { blocker.pause(minutes: 240) }
                DatePicker("Pause until", selection: $pauseUntil,
                           in: Date().addingTimeInterval(15 * 60)...Date().addingTimeInterval(7 * 86_400))
                Button("Pause until \(BlockStore.moment(pauseUntil))") { blocker.pause(until: pauseUntil) }
            }
        } header: { Text("Take a break") } footer: {
            Text("A pause opens your apps without a question. Blocking comes back on its own when it ends.")
        }
    }

    static func duration(_ minutes: Int) -> String {
        minutes < 60 ? "\(minutes) minutes" : minutes == 60 ? "1 hour" : minutes % 60 == 0 ? "\(minutes / 60) hours" : "\(minutes / 60) h \(minutes % 60) min"
    }
}

private extension BlockSchedule {
    /// A preset with its own identity, so adding the same preset twice makes two block times.
    func copy() -> BlockSchedule { var next = self; next.id = UUID(); return next }
}

struct ScheduleDraft: Identifiable {
    let schedule: BlockSchedule
    let isNew: Bool
    var id: UUID { schedule.id }
}

/// Edits one block time: its name, days and hours. Nothing changes until Save.
struct ScheduleEditor: View {
    @State private var draft: BlockSchedule
    let isNew: Bool
    let save: (BlockSchedule) -> Void
    let delete: (BlockSchedule) -> Void
    @Environment(\.dismiss) private var dismiss

    init(schedule: BlockSchedule, isNew: Bool, save: @escaping (BlockSchedule) -> Void, delete: @escaping (BlockSchedule) -> Void) {
        _draft = State(initialValue: schedule)
        self.isNew = isNew; self.save = save; self.delete = delete
    }

    private func time(_ key: WritableKeyPath<BlockSchedule, Int>) -> Binding<Date> {
        Binding(get: {
            Calendar.current.date(bySettingHour: draft[keyPath: key] / 60, minute: draft[keyPath: key] % 60, second: 0, of: Date()) ?? Date()
        }, set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            draft[keyPath: key] = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        })
    }

    private var problem: String? {
        if draft.days.isEmpty { return "Pick at least one day." }
        if draft.minutes < 15 { return "Make it at least 15 minutes long. Screen Time can’t run shorter blocks." }
        return nil
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Name") {
                    TextField("Name", text: $draft.name, prompt: Text("School nights"))
                }
                Section {
                    HStack(spacing: 6) {
                        ForEach(Calendar.current.orderedWeekdays, id: \.self) { day in
                            let on = draft.days.contains(day)
                            Button {
                                if on { draft.days.remove(day) } else { draft.days.insert(day) }
                                Haptics.tap()
                            } label: {
                                Text(Calendar.current.veryShortWeekdaySymbols[day - 1]).font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(on ? Color.fern : Color.mintPaper.opacity(0.5), in: Circle())
                                    .foregroundStyle(on ? Color.white : Color.pine)
                            }.buttonStyle(.plain)
                                .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                                .accessibilityAddTraits(on ? [.isSelected] : [])
                        }
                    }.padding(.vertical, 4)
                } header: { Text("Days") }
                Section {
                    DatePicker("Starts", selection: time(\.start), displayedComponents: .hourAndMinute)
                    DatePicker("Ends", selection: time(\.end), displayedComponents: .hourAndMinute)
                } header: { Text("Time") } footer: {
                    if let problem { FieldError(text: problem) }
                    else { Text(draft.overnight ? "Runs overnight and ends at \(BlockSchedule.clock(draft.end)) the next morning." : "Blocks for \(BlockSettings.duration(draft.minutes)) on each day you picked.") }
                }
                if !isNew {
                    Section {
                        Toggle("Use this block time", isOn: $draft.on).tint(.fern)
                    }
                    Section {
                        Button("Delete block time", role: .destructive) { delete(draft); dismiss() }
                    }
                }
            }
            .navigationTitle(isNew ? "New block time" : "Block time").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if draft.name.trimmingCharacters(in: .whitespaces).isEmpty { draft.name = "Block time" }
                        save(draft); Haptics.success(); dismiss()
                    }.disabled(problem != nil)
                }
            }
        }.navigationViewStyle(.stack).tint(.fern)
    }
}

struct BlockCard: View {
    @ObservedObject var blocker: BlockStore
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: blocker.state.enabled ? "lock.shield.fill" : "lock.shield").font(.title2).frame(width: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text("App blocking").font(.headline)
                    Text(blocker.state.enabled ? blocker.status : "Choose apps that ask for one question first.")
                        .font(.subheadline).foregroundStyle(Color.quietInk).multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(Color.quietInk)
            }.foregroundStyle(Color.pine).padding(16).frame(minHeight: 66)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 21))
                .overlay(RoundedRectangle(cornerRadius: 21).stroke(Color.line, lineWidth: 1))
                .contentShape(Rectangle())
        }.buttonStyle(TrailPress())
    }
}

/// The question (or short set) that opens blocked apps. Any answer, or a skip, opens them; "Not now" keeps them blocked.
struct UnlockQuestion: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var pick: String?
    @State private var asked = 0
    private let first: Int
    @Environment(\.accessibilityReduceMotion) private var still
    @AccessibilityFocusState private var headingFocused: Bool

    init(store: TrailStore, blocker: BlockStore) {
        self.store = store
        self.blocker = blocker
        first = blocker.state.nextQuestion
    }

    private var pool: [Item] {
        let subject = store.bank.filter { $0.section == store.book.subject.rawValue }
        return subject.isEmpty ? store.bank : subject
    }
    private var total: Int { min(blocker.state.questionsPerUnlock, pool.count) }
    private var item: Item? { pool.isEmpty ? nil : pool[(first + asked) % pool.count] }
    private var minutes: String { BlockSettings.duration(blocker.state.windowMinutes) }
    private var lastOne: Bool { asked + 1 >= total }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { blocker.notNow() } label: { Image(systemName: "xmark").font(.headline).frame(width: 48, height: 48) }
                    .accessibilityLabel("Not now, keep apps blocked")
                Text(total > 1 ? "Question \(asked + 1) of \(total)" : "One question, then your apps").font(.headline)
                Spacer()
                Button("Pause 1h") { blocker.pause(minutes: 60) }.frame(minHeight: 44)
                    .accessibilityLabel("Pause blocking for an hour")
            }.foregroundStyle(Color.pine).padding(.horizontal, 12)
            if total > 1 {
                ProgressView(value: Double(asked + (pick == nil ? 0 : 1)), total: Double(total)).tint(.fern)
                    .padding(.horizontal, 22).accessibilityHidden(true)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let item {
                        HStack(spacing: 10) {
                            Guide(name: Trail(rawValue: item.section)?.guide ?? "Pip", size: 58).id(asked)
                            Text(item.section).font(.subheadline.weight(.semibold)).foregroundStyle(Color.pine)
                            Spacer()
                        }
                        FieldTitle(text: item.topic).accessibilityFocused($headingFocused)
                        Text(item.prompt).font(.body).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                        if let pick {
                            AnswerPanel(item: item, pick: pick).transition(still ? .identity : .opacity)
                        } else {
                            ForEach(item.choices) { choice in ChoiceRow(choice: choice) { answer(choice.key, of: item) } }
                        }
                    } else {
                        FieldTitle(text: "Questions didn’t load").accessibilityFocused($headingFocused)
                        Text("That’s on us. You can open your apps now, and blocking picks up again after \(minutes).")
                            .foregroundStyle(Color.quietInk)
                    }
                }.padding(.horizontal, 22).padding(.bottom, 12).id(asked)
            }
            VStack(spacing: 4) {
                if item == nil || (pick != nil && lastOne) {
                    TrailAction(label: "Unlock apps for \(minutes)", icon: "lock.open") { open() }
                } else if pick != nil {
                    TrailAction(label: "Next question") {
                        withAnimation(still ? nil : .easeInOut(duration: 0.18)) { pick = nil; asked += 1 }
                        headingFocused = true
                    }
                    Button("Skip and unlock apps") { open() }.frame(maxWidth: .infinity, minHeight: 44)
                } else {
                    Button("Skip and unlock apps") { open() }.frame(maxWidth: .infinity, minHeight: 48)
                }
            }.padding(.horizontal, 22).padding(.vertical, 8)
        }.background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink)
            .onAppear { headingFocused = true }
    }

    private func answer(_ key: String, of item: Item) {
        guard pick == nil else { return }
        withAnimation(still ? nil : .easeOut(duration: 0.16)) { pick = key }
        store.finish(Entry(subject: Trail(rawValue: item.section) ?? store.book.subject, ids: [item.id], picks: [key]))
        UIAccessibility.post(notification: .announcement, argument: key == item.answer ? "Correct" : "Let’s look at that")
    }

    private func open() {
        Haptics.success()
        blocker.unlock(nextQuestion: first + asked + (pick == nil ? 0 : 1))
    }
}
