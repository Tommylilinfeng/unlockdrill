import SwiftUI
import FamilyControls

struct FieldEntry: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    var revisiting = false
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var account: AccountMode?
    @State private var joined = false
    @State private var subject: Trail?
    @State private var goal: Int?
    @AccessibilityFocusState private var headingFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.dynamicTypeSize) private var type

    private var trail: Trail { subject ?? store.book.subject }
    private var days: Int { goal ?? store.book.days }

    var body: some View {
        Group {
            if step == 3 {
                BlockSetup(blocker: blocker, joined: joined, finish: finish)
            } else {
                GeometryReader { bounds in
                    let compact = bounds.size.height < 710
                    VStack(spacing: 0) {
                        if step > 0 { header }
                        else if revisiting {
                            Button("Close") { dismiss() }.frame(minHeight: 44)
                                .frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal, 22)
                        }
                        ScrollView {
                            if step == 0 { welcome(compact).frame(minHeight: max(0, bounds.size.height - 158)) }
                            else { plan(compact) }
                        }.scrollIndicators(type.isAccessibilitySize ? .visible : .hidden).id(step)
                        footer
                    }.frame(maxWidth: 560).frame(maxWidth: .infinity)
                }
            }
        }.background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink)
            .task(id: step) {
                if step == 1 { await store.connect() }
            }
            .onChange(of: blocker.asking) { if $0 { account = nil } }
            .fullScreenCover(item: $account) { mode in
                FieldAuth(store: store, initial: mode, subject: step == 2 ? trail : nil, days: days) { done in
                    account = nil
                    guard let done, !store.book.onboarded else { return }
                    joined = done == .register
                    if step == 0 { advance(1) } else { afterAccount() }
                }
            }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button { advance(step - 1) } label: {
                Image(systemName: "chevron.left").font(.headline.bold()).frame(width: 44, height: 48)
            }.accessibilityLabel("Back").accessibilityIdentifier("intro.back")
            LessonMeter(value: step, total: 3).accessibilityHidden(true)
            Text("\(step)/3").font(.system(.headline, design: .rounded).weight(.heavy))
                .foregroundStyle(Color.pine)
        }.padding(.leading, 8).padding(.trailing, 24)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func welcome(_ compact: Bool) -> some View {
        VStack(spacing: compact ? 12 : 19) {
            Text("UnlockDrill").font(.system(.largeTitle, design: .rounded).weight(.black))
                .tracking(-1.1).foregroundStyle(Color.evergreen)
                .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
            HarborWelcome().frame(maxWidth: compact ? 288 : 416)
            VStack(spacing: 10) {
                Text("One question before\nyour next scroll.")
                    .font(.system(compact ? .title2 : .title, design: .rounded).weight(.heavy))
                    .foregroundStyle(Color.ink)
                Text("Practice SAT Math and Reading & Writing. Add a question before apps like Instagram.")
                    .font(.system(.body, design: .rounded).weight(.medium)).lineSpacing(2)
                    .foregroundStyle(Color.quietInk).padding(.horizontal, 8)
            }.fixedSize(horizontal: false, vertical: true)
        }.multilineTextAlignment(.center).padding(.horizontal, 18)
            .padding(.top, compact ? 10 : 28).padding(.bottom, 12)
            .frame(maxWidth: .infinity)
    }

    private func plan(_ compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 13 : 18) {
            GuideSays(guide: step == 1 ? "Finch" : "Dot",
                      line: step == 1 ? "I’m Finch! What should we practice first?" : "I’m Dot. How many days a week feel right?")
            WelcomeTitle(text: step == 1 ? "Pick a subject" : "Set a weekly goal").accessibilityFocused($headingFocused)
            if step == 1 {
                ForEach([Trail.math, .reading]) { option in
                    let math = option == .math
                    PlanTile(art: math ? "PathMath" : "PathQuill",
                             title: math ? "Math" : "Reading & Writing",
                             subtitle: math ? "Solve for a missing number" : "Find meaning in context",
                             selected: trail == option) {
                        subject = option
                        Haptics.tap()
                    }.accessibilityIdentifier(math ? "intro.math" : "intro.reading")
                }
                WarmUp(trail: trail).id(trail)
            } else {
                ForEach([2, 3, 5], id: \.self) { n in
                    PlanTile(art: n == 2 ? "PathBoat" : n == 3 ? "PathKite" : "PathSun",
                             title: "\(n) days a week", subtitle: "", selected: days == n) {
                        goal = n
                        Haptics.tap()
                    }.accessibilityIdentifier("intro.days.\(n)")
                }
                VStack(spacing: 9) {
                    GoalStars(days: days, size: 28)
                    Text("Any \(days) days count. Change your goal anytime in Settings.")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color.quietInk).multilineTextAlignment(.center)
                }.frame(maxWidth: .infinity).padding(.top, 4)
            }
        }.padding(.horizontal, 22).padding(.vertical, 12)
    }

    private var footer: some View {
        VStack(spacing: 11) {
            Button(step == 0 ? "Get started" : "Continue") {
                if step < 2 { advance(step + 1) }
                else if store.accountEmail == nil { account = .register }
                else { afterAccount() }
            }.buttonStyle(ChunkyButtonStyle()).keyboardShortcut(.defaultAction)
            if step == 0 && store.accountEmail == nil {
                Button("I already have an account") { account = .signIn }
                    .buttonStyle(ChunkyButtonStyle(prominent: false)).accessibilityIdentifier("intro.signin")
            }
        }.padding(.horizontal, 22).padding(.vertical, 12)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func afterAccount() {
        var plan = store.book
        plan.subject = trail
        plan.days = days
        store.book = plan
        if revisiting || blocker.state.enabled { finish() } else { advance(3) }
    }

    private func finish() {
        Haptics.tap()
        if revisiting { dismiss() } else { store.book.onboarded = true }
    }

    private func advance(_ next: Int) {
        Haptics.tap()
        step = next
        headingFocused = true
    }
}

/// An optional sample. No score, account, persisted answer, or gate on Continue.
private struct WarmUp: View {
    let trail: Trail
    @State private var pick: Int?
    private var math: Bool { trail == .math }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TRY ONE  ·  OPTIONAL").tracking(0.9)
                .font(.system(.caption, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
            Text(math ? "If x + 3 = 8, what is x?" : "We took a brisk walk. What does brisk mean?")
                .font(.system(.headline, design: .rounded).weight(.bold))
            HStack(spacing: 12) {
                ForEach(0..<2, id: \.self) { i in
                    let answer = math ? ["4", "5"][i] : ["Quick", "Slow"][i]
                    let correct = i == (math ? 1 : 0)
                    let marked = pick != nil && (correct || pick == i)
                    let ink = correct ? Color.pine : .alert
                    Button {
                        pick = i
                        Haptics.tap()
                        UIAccessibility.post(notification: .announcement, argument: explanation(i))
                    } label: {
                        HStack(spacing: 6) {
                            if marked { Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill").accessibilityHidden(true) }
                            Text(answer)
                        }.font(.system(.headline, design: .rounded).weight(.heavy))
                            .padding(5).frame(maxWidth: .infinity, minHeight: 46)
                            .foregroundStyle(marked ? ink : .pine)
                            .background(marked ? (correct ? Color.mintPaper : Color(red: 1, green: 0.92, blue: 0.9)) : Color.white, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(marked ? ink : .clear, lineWidth: 2))
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.fern.opacity(0.24)).offset(y: 3))
                    }.buttonStyle(TrailPress()).accessibilityIdentifier("sample.\(i)")
                        .accessibilityValue(marked ? (correct ? "Correct answer" : "Try again") : "")
                        .accessibilityAddTraits(pick == i ? .isSelected : [])
                }
            }
            if let pick {
                Label(explanation(pick), systemImage: pick == (math ? 1 : 0) ? "checkmark.circle.fill" : "lightbulb.fill")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.pine).padding(.top, 2).accessibilityIdentifier("sample.feedback")
            }
        }.padding(16).background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 20))
    }
    private func explanation(_ n: Int) -> String {
        if math { return n == 1 ? "Yes! 5 + 3 = 8." : "Subtract 3 from 8 to get 5." }
        return n == 0 ? "Yes! A brisk walk is quick." : "Brisk means quick and energetic."
    }
}
/// The blocking invitation that follows account creation: why it matters, Apple's permission, the apps and
/// times, then a short confirmation. "Not now" stays visible on every screen.
struct BlockSetup: View {
    enum Stage { case invite, choose, done }
    enum When: Hashable { case always, saved, preset(Int) }

    @ObservedObject var blocker: BlockStore
    let joined: Bool
    let finish: () -> Void
    @State private var stage = Stage.invite
    @State private var picking = false
    @State private var selection = FamilyActivitySelection()
    @State private var when: When?
    private var savedTimes: [BlockSchedule] { blocker.state.schedules.filter { $0.on && $0.isValid } }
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
            }.id(stage)
            footer.padding(.horizontal, 24).padding(.vertical, 10)
        }.background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink)
            .familyActivityPicker(isPresented: $picking, selection: $selection)
            .onChange(of: selection) { picked in
                guard picked != blocker.state.selection else { return }
                blocker.choose(picked)
                if blocker.state.hasSelection { Haptics.tap() }
            }
            .onAppear {
                blocker.refresh()
                selection = blocker.state.selection
                headingFocused = true
                withAnimation(still ? nil : .interpolatingSpring(stiffness: 170, damping: 13).delay(0.15)) { badgeIn = true }
            }
    }

    @ViewBuilder private var invite: some View {
        if joined {
            Label("Account created", systemImage: "checkmark.seal.fill")
                .font(.subheadline.weight(.bold)).foregroundStyle(Color.pine).lineLimit(1).truncationMode(.middle)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color.mintPaper, in: Capsule())
                .scaleEffect(badgeIn ? 1 : 0.6).opacity(badgeIn ? 1 : 0)
                .accessibilityAddTraits(.isStaticText)
        }
        GuideSays(guide: "Pip", line: "Want a practice break before you scroll?")
        WelcomeTitle(text: "App blocking").accessibilityFocused($headingFocused)
        BlockingGuide(minutes: blocker.state.windowMinutes)
    }

    @ViewBuilder private var choose: some View {
        WelcomeTitle(text: "Choose apps and times").accessibilityFocused($headingFocused)
        Text("For Instagram alone, expand its category in Apple’s picker and select just Instagram.").font(.subheadline).foregroundStyle(Color.quietInk)
        Button { selection = blocker.state.selection; picking = true } label: {
            HStack(spacing: 13) {
                Image(systemName: blocker.state.hasSelection ? "checkmark.circle.fill" : "plus.circle.fill").font(.title2)
                    .foregroundStyle(Color.fern).frame(width: 42)
                VStack(alignment: .leading, spacing: 4) {
                    Text(blocker.state.hasSelection ? "Apps chosen" : "Choose apps").font(.headline)
                    Text(blocker.state.hasSelection ? chosenText : "Open Apple’s app picker")
                        .font(.subheadline).foregroundStyle(Color.quietInk)
                }
                Spacer(minLength: 2)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(Color.quietInk)
            }.padding(14).frame(minHeight: 66)
                .background(blocker.state.hasSelection ? Color.mintPaper : Color.white, in: RoundedRectangle(cornerRadius: 21))
                .overlay(RoundedRectangle(cornerRadius: 21).stroke(blocker.state.hasSelection ? Color.fern : .line, lineWidth: blocker.state.hasSelection ? 2 : 1))
                .contentShape(Rectangle())
        }.buttonStyle(TrailPress()).foregroundStyle(Color.ink)
        if blocker.state.hasSelection {
            let picked = blocker.state.selection
            ForEach(Array(picked.applicationTokens), id: \.self) { Label($0) }
            ForEach(Array(picked.categoryTokens), id: \.self) { Label($0) }
            ForEach(Array(picked.webDomainTokens), id: \.self) { Label($0) }
        }
        Text("When should they ask?").font(.headline).padding(.top, 4)
        PlanTile(art: "PathSun", title: "All the time", subtitle: "Except during pauses and unlocks", selected: when == .always) {
            when = .always; Haptics.tap()
        }
        if blocker.state.schedules.isEmpty {
            ForEach(presets.indices, id: \.self) { index in
                PlanTile(art: index == 0 ? "PathMoon" : "PathKite", title: presets[index].name, subtitle: presets[index].summary,
                         selected: when == .preset(index)) { when = .preset(index); Haptics.tap() }
            }
        } else if !savedTimes.isEmpty {
            PlanTile(art: "PathMoon", title: "My saved times", subtitle: savedTimes.map { $0.summary }.joined(separator: "\n"),
                     selected: when == .saved) { when = .saved; Haptics.tap() }
        } else {
            Text("Your saved times are off. To edit them later, tap Not now and open Settings → App blocking.").font(.subheadline)
        }
        Text("Edit times or pause anytime in Settings › App blocking. Notifications are optional. If they’re off, tap Prepare question on the blocked screen and open UnlockDrill yourself.")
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
        WelcomeTitle(text: blocker.state.shouldShield() ? "Blocking is on" : "Schedule saved").accessibilityFocused($headingFocused)
        Text(blocker.status).font(.title3).foregroundStyle(Color.quietInk)
        Text(blocker.notificationsOff
             ? "During a block, tap Prepare question on the blocked screen, then open UnlockDrill yourself. Notifications are off."
             : "During a block, tap Send my question, then tap the notification. After you answer or skip, switch back to your app.")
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
                    .buttonStyle(ChunkyButtonStyle()).disabled(busy || !blocker.state.hasSelection || when == nil || !blocker.authorized)
                if !blocker.state.hasSelection || when == nil {
                    Text("Choose apps and a time first.").font(.footnote).foregroundStyle(Color.quietInk)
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
        guard let when, blocker.authorized, blocker.state.hasSelection else { return }
        switch when {
        case .always: blocker.setScheduled(false)
        case .saved:
            guard !savedTimes.isEmpty else { return }
            blocker.setScheduled(true)
        case .preset(let index):
            guard blocker.state.schedules.isEmpty else { return }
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
        stage = next
        headingFocused = true
    }
}

struct BlockingGuide: View {
    let minutes: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            SetupPoint(art: "PathShield", title: "Pick your apps", detail: "Choose Instagram or other apps. Set your own hours.")
            SetupPoint(art: "PathMail", title: "Get a question", detail: "Tap the shield button, then open UnlockDrill from the alert or by hand.")
            SetupPoint(art: "PathUnlock", title: "Answer or skip", detail: "Any answer counts. Switch back to your apps for \(BlockSettings.duration(minutes)).")
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 20))
        Text("Optional. Apple shares private tokens for your choices. They stay on this iPhone. Pause or turn off blocking anytime in Settings.")
            .font(.footnote).foregroundStyle(Color.quietInk).fixedSize(horizontal: false, vertical: true)
    }
}

private struct SetupPoint: View {
    let art: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Stamp(name: art, size: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(.headline, design: .rounded).weight(.heavy))
                Text(detail).font(.system(.subheadline, design: .rounded).weight(.medium)).foregroundStyle(Color.quietInk)
            }
        }.accessibilityElement(children: .combine)
    }
}
