import SwiftUI
import FamilyControls

struct FieldEntry: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var step = 0
    @State private var account: AccountMode?
    /// True right after a new account is made, so the next screen can say so.
    @State private var joined = false
    @Environment(\.accessibilityReduceMotion) private var still
    private let headings = ["Welcome to\nField Notes Club", "Choose your trail", "Set your pace", "Your field pass"]
    var body: some View {
        Group {
            if step >= BlockSetup.first {
                BlockSetup(blocker: blocker, joined: joined, email: store.accountEmail, finish: finish)
            } else { intro }
        }.background(Color.white.ignoresSafeArea())
            .fullScreenCover(item: $account) { mode in
                FieldAuth(store: store, initial: mode) { done in
                    // The next screen is in place before the sheet slides away, so the hand-off feels like one motion.
                    if let done {
                        joined = done == .register
                        if step == 0 { advance(1) } else { afterAccount() }
                    }
                    account = nil
                }
            }
    }

    private var intro: some View {
        VStack(spacing: 0) {
            HStack {
                if step > 0 {
                    Button { advance(step - 1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }.accessibilityLabel("Back")
                    ProgressView(value: Double(step), total: 3).tint(.fern)
                    Text("\(step) of 3").font(.caption.weight(.semibold))
                } else {
                    HStack(spacing: 8) { Stamp(name: "Pip", size: 34); Text("UnlockDrill").font(.system(.headline, design: .rounded).weight(.heavy)) }
                    Spacer()
                }
            }.foregroundStyle(Color.pine).padding(.horizontal, 20).frame(minHeight: 52)
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    if step == 0 {
                        TrailScene().frame(height: 270)
                        FieldTitle(text: headings[0])
                        Text("Find your trail through SAT Math and Reading and Writing, two questions at a time.").font(.title3).foregroundStyle(Color.quietInk)
                    } else {
                        Guide(name: step == 1 ? "Finch" : step == 2 ? "Dot" : "Pip", size: 104).id(step)
                        FieldTitle(text: headings[step])
                        if step == 1 {
                            Text("Pick a subject for your first lesson. You can switch anytime.").foregroundStyle(Color.quietInk)
                            ForEach(Trail.allCases) { trail in
                                OptionRow(title: trail.rawValue, detail: trail == .math ? "Start with linear equations" : "Start with words in context", art: trail.badge, selected: store.book.subject == trail) { store.book.subject = trail; Haptics.tap() }
                            }
                        } else if step == 2 {
                            Text("How many days a week feel right for you?").foregroundStyle(Color.quietInk)
                            ForEach([2, 3, 5], id: \.self) { days in
                                OptionRow(title: "\(days) days a week", detail: days == 2 ? "A small start" : days == 3 ? "A steady rhythm" : "A weekday habit", symbol: days == 2 ? "leaf" : days == 3 ? "sun.horizon" : "sun.max", selected: store.book.days == days) { store.book.days = days; Haptics.tap() }
                            }
                        } else {
                            HStack {
                                Stamp(name: store.book.subject.badge)
                                VStack(alignment: .leading) {
                                    Text(store.book.subject.rawValue).font(.headline)
                                    Text("\(store.book.days) days a week").foregroundStyle(Color.quietInk)
                                }
                            }.padding().frame(maxWidth: .infinity, alignment: .leading).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 20))
                            Text(store.accountEmail.map { "Signed in as \($0). Your trail and journal are saved to your account." }
                                 ?? "Create a free account to start. Your trail and journal are saved to it, so they come back on any phone. Next, you’ll choose which apps ask for a question.")
                                .font(.subheadline).foregroundStyle(Color.quietInk)
                        }
                    }
                }.padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 14)
            }
            VStack(spacing: 10) {
                Button(step == 0 ? "Get started" : step == 3 ? (store.accountEmail == nil ? "Create account" : "Continue") : "Continue") {
                    if step < 3 { advance(step + 1) }
                    else if store.accountEmail == nil { account = .register }
                    else { afterAccount() }
                }.buttonStyle(ChunkyButtonStyle())
                if (step == 0 || step == 3) && store.accountEmail == nil {
                    Button("I already have an account") { account = .signIn }.buttonStyle(ChunkyButtonStyle(prominent: false))
                }
            }.padding(.horizontal, 24).padding(.vertical, 10)
        }
    }

    /// Invites the student to set up blocking, unless it's already on.
    private func afterAccount() {
        if blocker.state.enabled { finish() } else { advance(BlockSetup.first) }
    }

    private func finish() {
        Haptics.tap()
        withAnimation(still ? nil : .easeInOut(duration: 0.3)) { store.book.onboarded = true }
    }

    private func advance(_ next: Int) {
        withAnimation(still ? nil : .easeInOut(duration: 0.18)) { step = next }
    }
}

/// The blocking invitation that follows account creation: why it matters, Apple's permission, the apps and
/// times, then a short confirmation. "Not now" stays visible on every screen.
struct BlockSetup: View {
    static let first = 4
    enum Stage { case invite, choose, done }
    enum When: Hashable { case always, preset(Int) }

    @ObservedObject var blocker: BlockStore
    let joined: Bool
    let email: String?
    let finish: () -> Void
    @State private var stage = Stage.invite
    @State private var picking = false
    @State private var selection = FamilyActivitySelection()
    @State private var when = When.preset(0)
    @State private var busy = false
    @State private var badgeIn = false
    @State private var sealIn = false
    @Environment(\.accessibilityReduceMotion) private var still
    @AccessibilityFocusState private var headingFocused: Bool

    /// Presets offered here; every time and day can be changed later in Settings › App blocking.
    private let presets = [BlockSchedule.presets[0], BlockSchedule.presets[1]]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if stage == .choose {
                    Button { go(.invite) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }.accessibilityLabel("Back")
                }
                Spacer()
                if stage != .done {
                    Button("Not now") { finish() }.font(.body.weight(.semibold)).frame(minHeight: 44).disabled(busy)
                        .accessibilityHint("Skip app blocking. You can turn it on later in Settings.")
                }
            }.foregroundStyle(Color.pine).padding(.horizontal, 20).frame(minHeight: 52)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    switch stage {
                    case .invite: invite
                    case .choose: choose
                    case .done: done
                    }
                    if !blocker.notice.isEmpty {
                        Label(blocker.notice, systemImage: "info.circle.fill").font(.callout.weight(.semibold)).foregroundStyle(Color.pine)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 14))
                    }
                }.padding(.horizontal, 24).padding(.top, 4).padding(.bottom, 14)
                    .transition(still ? .opacity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
                    .id(stage)
            }
            footer.padding(.horizontal, 24).padding(.vertical, 10)
        }.background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink)
            .familyActivityPicker(isPresented: $picking, selection: $selection)
            .onChange(of: selection) { picked in blocker.choose(picked); if blocker.state.hasSelection { Haptics.tap() } }
            .onAppear {
                selection = blocker.state.selection
                headingFocused = true
                withAnimation(still ? nil : .interpolatingSpring(stiffness: 170, damping: 13).delay(0.15)) { badgeIn = true }
            }
    }

    @ViewBuilder private var invite: some View {
        if joined {
            Label(email.map { "Account created · \($0)" } ?? "Account created", systemImage: "checkmark.seal.fill")
                .font(.subheadline.weight(.bold)).foregroundStyle(Color.pine).lineLimit(1).truncationMode(.middle)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color.mintPaper, in: Capsule())
                .scaleEffect(badgeIn ? 1 : 0.6).opacity(badgeIn ? 1 : 0)
                .accessibilityAddTraits(.isStaticText)
        }
        HStack { Spacer(); Guide(name: "Pip", size: 112); Spacer() }
        FieldTitle(text: "Make your apps ask first").accessibilityFocused($headingFocused)
        Text("This is the heart of UnlockDrill: one SAT question at the moment you reach for a distracting app.")
            .font(.title3).foregroundStyle(Color.quietInk)
        VStack(alignment: .leading, spacing: 14) {
            SetupPoint(symbol: "apps.iphone", title: "You pick the apps", detail: "Only the ones you choose, only at the times you choose.")
            SetupPoint(symbol: "questionmark.bubble", title: "Opening one asks one question", detail: "Right or wrong, it counts. Skip is always there.")
            SetupPoint(symbol: "lock.open", title: "Then the apps open", detail: "For \(BlockSettings.duration(blocker.state.windowMinutes)), or however long you set.")
        }.padding(16).background(Color.mintPaper.opacity(0.6), in: RoundedRectangle(cornerRadius: 20))
        Text("Apple asks for Screen Time access next. UnlockDrill gets private tokens for the apps you pick, never their names or how you use them.")
            .font(.footnote).foregroundStyle(Color.quietInk)
    }

    @ViewBuilder private var choose: some View {
        FieldTitle(text: "Choose apps and times").accessibilityFocused($headingFocused)
        Button { selection = blocker.state.selection; picking = true } label: {
            HStack(spacing: 13) {
                Image(systemName: blocker.state.hasSelection ? "checkmark.circle.fill" : "plus.circle.fill").font(.title2)
                    .foregroundStyle(Color.fern).frame(width: 42)
                VStack(alignment: .leading, spacing: 4) {
                    Text(blocker.state.hasSelection ? "Apps chosen" : "Choose apps").font(.headline)
                    Text(blocker.state.hasSelection ? chosenText : "Social, games, video — whatever pulls you in.")
                        .font(.subheadline).foregroundStyle(Color.quietInk)
                }
                Spacer(minLength: 2)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(Color.quietInk)
            }.padding(14).frame(minHeight: 66)
                .background(blocker.state.hasSelection ? Color.mintPaper : Color.white, in: RoundedRectangle(cornerRadius: 21))
                .overlay(RoundedRectangle(cornerRadius: 21).stroke(blocker.state.hasSelection ? Color.fern : .line, lineWidth: blocker.state.hasSelection ? 2 : 1))
                .contentShape(Rectangle())
        }.buttonStyle(TrailPress()).foregroundStyle(Color.ink)
        Text("When should they ask?").font(.headline).padding(.top, 4)
        OptionRow(title: "All the time", detail: "Every time you open them", symbol: "infinity", selected: when == .always) { when = .always; Haptics.tap() }
        ForEach(presets.indices, id: \.self) { index in
            OptionRow(title: presets[index].name, detail: presets[index].summary, symbol: index == 0 ? "moon.stars" : "graduationcap",
                      selected: when == .preset(index)) { when = .preset(index); Haptics.tap() }
        }
        Text("Fine-tune days and times, unlock length and pauses anytime in Settings › App blocking. Turning it on asks to send notifications, which is how a blocked app hands you your question.")
            .font(.footnote).foregroundStyle(Color.quietInk)
    }

    @ViewBuilder private var done: some View {
        HStack {
            Spacer()
            ZStack {
                Circle().fill(Color.mintPaper).frame(width: 132, height: 132)
                Image(systemName: "lock.shield.fill").font(.system(size: 58, weight: .bold)).foregroundStyle(Color.fern)
                    .scaleEffect(sealIn ? 1 : 0.4).rotationEffect(.degrees(sealIn ? 0 : -20))
            }.accessibilityHidden(true)
            Spacer()
        }.padding(.top, 20)
        FieldTitle(text: "Blocking is on").accessibilityFocused($headingFocused)
        Text(blocker.status).font(.title3).foregroundStyle(Color.quietInk)
        Text("Try it: open one of your apps, tap Send my question, then tap the notification.")
            .font(.body).foregroundStyle(Color.ink)
    }

    @ViewBuilder private var footer: some View {
        switch stage {
        case .invite:
            Button(busy ? "One moment…" : blocker.authorized ? "Set up app blocking" : "Allow Screen Time access") {
                Task { await allow() }
            }.buttonStyle(ChunkyButtonStyle()).disabled(busy)
        case .choose:
            VStack(spacing: 6) {
                Button(busy ? "One moment…" : "Turn on blocking") { Task { await turnOn() } }
                    .buttonStyle(ChunkyButtonStyle()).disabled(busy || !blocker.state.hasSelection)
                if !blocker.state.hasSelection {
                    Text("Choose at least one app first.").font(.footnote).foregroundStyle(Color.quietInk)
                }
            }
        case .done:
            Button("Open my trail") { finish() }.buttonStyle(ChunkyButtonStyle())
        }
    }

    private var chosenText: String {
        let picked = blocker.state.selection
        let parts = [(picked.applicationTokens.count, "app"), (picked.categoryTokens.count, "category"), (picked.webDomainTokens.count, "website")]
            .filter { $0.0 > 0 }
            .map { "\($0.0) \($0.0 == 1 ? $0.1 : $0.1 == "category" ? "categories" : $0.1 + "s")" }
        return parts.joined(separator: ", ") + " · Tap to change"
    }

    private func allow() async {
        busy = true
        defer { busy = false }
        if !blocker.authorized { await blocker.requestAccess() }
        if blocker.authorized { go(.choose) } else { Haptics.error() }
    }

    private func turnOn() async {
        busy = true
        defer { busy = false }
        switch when {
        case .always: blocker.setScheduled(false)
        case .preset(let index):
            // Only this preset, so earlier experiments don't quietly add more block times.
            for old in blocker.state.schedules { blocker.delete(old) }
            var schedule = presets[index]
            schedule.id = UUID()
            blocker.save(schedule)
            blocker.setScheduled(true)
        }
        await blocker.setEnabled(true)
        guard blocker.state.enabled else { Haptics.error(); return }
        Haptics.success()
        go(.done)
        withAnimation(still ? nil : .interpolatingSpring(stiffness: 140, damping: 9).delay(0.1)) { sealIn = true }
    }

    private func go(_ next: Stage) {
        withAnimation(still ? nil : .easeInOut(duration: 0.25)) { stage = next }
        headingFocused = true
    }
}

private struct SetupPoint: View {
    let symbol: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title3.weight(.semibold)).foregroundStyle(Color.fern).frame(width: 30)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(Color.quietInk)
            }
        }.accessibilityElement(children: .combine)
    }
}
