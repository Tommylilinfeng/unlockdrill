import SwiftUI
import FamilyControls

extension BlockStore {
    var status: String {
        let state = self.state
        let time: (Date) -> String = { $0.formatted(date: .omitted, time: .shortened) }
        if !state.enabled { return "Off. Nothing is blocked." }
        if let until = state.pausedUntil, state.isPaused() { return "Paused until \(time(until))." }
        if let until = state.unlockedUntil, state.isUnlocked() { return "Open until \(time(until)), then blocked again." }
        return "On. Opening a chosen app asks for one question first."
    }
}

struct BlockSettings: View {
    @ObservedObject var blocker: BlockStore
    @State private var picking = false
    @State private var selection = FamilyActivitySelection()

    var body: some View {
        List {
            Section {
                Text("Pick the apps that pull you in. When you open one, UnlockDrill asks one SAT question first. Answer it or skip it, and those apps open for the time you choose.")
                    .foregroundStyle(Color.quietInk)
            }
            if !blocker.authorized {
                Section {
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
                Section {
                    Toggle("Block these apps", isOn: Binding(get: { blocker.state.enabled },
                                                            set: { on in Task { await blocker.setEnabled(on) } }))
                        .tint(.fern).disabled(!blocker.state.hasSelection)
                    Picker("After a question, open them for", selection: Binding(get: { blocker.state.windowMinutes },
                                                                                  set: { blocker.setWindow($0) })) {
                        ForEach(BlockShared.windows, id: \.self) { Text("\($0) minutes").tag($0) }
                    }
                } footer: {
                    Text(blocker.status + (blocker.state.enabled ? " UnlockDrill asks to send a notification so the shield can open your question; blocking works without it." : ""))
                }
                if blocker.state.enabled {
                    Section("Take a break") {
                        if blocker.state.isPaused() {
                            Button("Resume blocking now") { blocker.resume() }
                        } else {
                            Button("Pause for 1 hour") { blocker.pause(hours: 1) }
                            Button("Pause for 4 hours") { blocker.pause(hours: 4) }
                        }
                    }
                }
            }
            if !blocker.notice.isEmpty { Section { Text(blocker.notice) } }
        }
        .navigationTitle("App blocking").tint(.fern)
        .familyActivityPicker(isPresented: $picking, selection: $selection)
        .onChange(of: selection) { blocker.choose($0) }
        .onAppear { blocker.refresh() }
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

/// The one question that opens blocked apps. Any answer, or a skip, opens them; "Not now" keeps them blocked.
struct UnlockQuestion: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var pick: String?
    @State private var number: Int
    @Environment(\.accessibilityReduceMotion) private var still
    @AccessibilityFocusState private var headingFocused: Bool

    init(store: TrailStore, blocker: BlockStore) {
        self.store = store
        self.blocker = blocker
        _number = State(initialValue: blocker.state.nextQuestion)
    }

    private var item: Item? {
        let subject = store.bank.filter { $0.section == store.book.subject.rawValue }
        let pool = subject.isEmpty ? store.bank : subject
        return pool.isEmpty ? nil : pool[number % pool.count]
    }
    private var minutes: Int { blocker.state.windowMinutes }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { blocker.notNow() } label: { Image(systemName: "xmark").font(.headline).frame(width: 48, height: 48) }
                    .accessibilityLabel("Not now, keep apps blocked")
                Text("One question, then your apps").font(.headline)
                Spacer()
            }.foregroundStyle(Color.pine).padding(.horizontal, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let item {
                        HStack(spacing: 10) {
                            Guide(name: Trail(rawValue: item.section)?.guide ?? "Pip", size: 58)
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
                        Text("That’s on us. You can open your apps now, and blocking picks up again after \(minutes) minutes.")
                            .foregroundStyle(Color.quietInk)
                    }
                }.padding(.horizontal, 22).padding(.bottom, 12)
            }
            VStack(spacing: 4) {
                if item == nil || pick != nil {
                    TrailAction(label: "Open my apps for \(minutes) minutes", icon: "lock.open") { open() }
                } else {
                    Button("Skip and open my apps") { open() }.frame(maxWidth: .infinity, minHeight: 48)
                }
            }.padding(.horizontal, 22).padding(.vertical, 8)
        }.background(Color.white).foregroundStyle(Color.ink)
            .onAppear { headingFocused = true }
    }

    private func answer(_ key: String, of item: Item) {
        guard pick == nil else { return }
        withAnimation(still ? nil : .easeOut(duration: 0.16)) { pick = key }
        store.finish(Entry(subject: Trail(rawValue: item.section) ?? store.book.subject, ids: [item.id], picks: [key]))
        UIAccessibility.post(notification: .announcement, argument: key == item.answer ? "Correct" : "Let’s look at that")
    }

    private func open() {
        blocker.unlock(nextQuestion: number + 1)
        blocker.asking = false
    }
}
