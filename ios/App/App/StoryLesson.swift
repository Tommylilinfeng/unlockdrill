import SwiftUI
import AVFoundation

struct StoryLesson: View {
    @ObservedObject var store: TrailStore
    let close: () -> Void
    @State private var run: StoryRun
    @State private var activeLine = 0
    @State private var paused = false
    @StateObject private var voice = StoryVoice()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var type
    @AccessibilityFocusState private var headingFocused: Bool

    init(store: TrailStore, visit: LessonVisit, close: @escaping () -> Void) {
        self.store = store
        self.close = close
        _run = State(initialValue: StoryRun(items: store.entries(visit.entry), entry: visit.entry))
    }

    private var chapter: StoryChapter { run.lesson.chapters[run.chapter] }
    private var item: Item { run.items[run.index] }
    private var results: Bool { run.stage == .results }
    private var motion: Bool { !reduceMotion && !paused }

    private var beat: StoryScene.Beat {
        switch run.stage {
        case .explore: return .arrive
        case .teach(let step): return run.lesson.number == 1 && step == 0 ? .arrive : .teach(step)
        case .ask: return .question(run.index)
        case .feedback: return run.correct ? .right : .rethink
        case .results: return .home
        case .unavailable: return .cover
        }
    }

    var body: some View {
        GeometryReader { viewport in
            let compact = viewport.size.height < 720
            VStack(spacing: 0) {
                topBar
                if run.stage == .unavailable {
                    Text("This lesson couldn’t open. Return to your trail and try again later.").padding()
                    Spacer()
                } else {
                    ScrollViewReader { reader in
                        ScrollView {
                            VStack(alignment: .leading, spacing: compact ? 10 : 16) {
                                // Commit the new bounds before moving any actors. Sibling text must
                                // never share a frame with the outgoing illustration.
                                scene(compact: compact)
                                    .clipped()
                                    .transaction { $0.animation = nil }
                                    .id("scene")
                                    .task(id: run.stage) { await cueSpeakers() }
                                Group {
                                    switch run.stage {
                                    case .explore: if let exchange = run.exchange { conversation(exchange) }
                                    case .teach(let step): example(step, compact: compact)
                                    case .ask: question.id("prompt")
                                    case .feedback: feedback
                                    case .results: summary
                                    case .unavailable: EmptyView()
                                    }
                                }
                                .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.horizontal, 20).padding(.bottom, 16)
                            .frame(maxWidth: 560)
                        }
                        .onChange(of: voice.speaker) { name in
                            // On a short or enlarged screen the reply can start below the fold.
                            if run.stage == .explore, name != nil, name == run.exchange?.second,
                               compact || type >= .xxLarge {
                                reader.scrollTo("dialogue-reply", anchor: .bottom)
                            }
                        }
                        .onChange(of: run.stage) { stage in
                            voice.stop()
                            if case .teach(let step) = stage, step > 0, !type.isAccessibilitySize {
                                // On short screens reveal the new calculation and its explanation together.
                                reader.scrollTo("worked", anchor: .bottom)
                            } else if stage == .ask && (compact || type.isAccessibilitySize) {
                                reader.scrollTo("prompt", anchor: .top)
                            } else {
                                reader.scrollTo("scene", anchor: .top)
                            }
                            headingFocused = true
                            if stage == .feedback {
                                UIAccessibility.post(notification: .announcement,
                                                     argument: run.correct ? "Correct" : "Let’s work it out")
                            }
                        }
                    }
                }
                footer(compact: compact).padding(.horizontal, 20).padding(.vertical, 10).frame(maxWidth: 560)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }.background(Color.white).foregroundStyle(Color.ink)
            .preferredColorScheme(.light).tint(.fern)
            .onDisappear { voice.stop() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in voice.stop() }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: exit) {
                Image(systemName: "xmark").font(.headline).frame(width: 44, height: 48)
            }.accessibilityLabel(run.finished ? "Close lesson" : "Save and exit").accessibilityIdentifier("story.exit")
            if results || run.stage == .unavailable {
                Text(results ? "Lesson results" : "Math").font(.headline)
                Spacer()
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(run.retrying ? "Mistake review" : "Math · Lesson \(run.lesson.number)")
                        Spacer()
                        Text("\(run.index + 1) of \(run.items.count)").monospacedDigit()
                    }.font(.system(.subheadline, design: .rounded).bold())
                    ProgressView(value: Double(run.entry.picks.count), total: Double(run.items.count))
                        .accessibilityLabel("Questions answered")
                }
            }
            if !reduceMotion {
                Button { paused.toggle() } label: {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                        .font(.body.weight(.bold)).frame(width: 44, height: 48)
                }.accessibilityLabel(paused ? "Resume animation" : "Pause animation").accessibilityIdentifier("story.pause")
            }
        }.foregroundStyle(Color.pine).padding(.horizontal, 10).padding(.bottom, 10)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func example(_ index: Int, compact: Bool) -> some View {
        let step = chapter.steps[index]
        return VStack(alignment: .leading, spacing: compact ? 8 : 14) {
            HStack(spacing: 8) {
                Label(chapter.setting, systemImage: "mappin.and.ellipse")
                    .font(.system(.subheadline, design: .rounded).bold())
                Spacer()
                Text("Part \(run.chapter + 1) of \(run.lesson.chapters.count)").font(.subheadline.weight(.semibold))
            }.foregroundStyle(Color.fern)
            title(chapter.skill)
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(currentSpeaker).font(.system(.headline, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
                    Spacer()
                    Button { voice.toggle(step.line, as: currentSpeaker) } label: {
                        Image(systemName: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                            .font(.headline).foregroundStyle(Color.pine).frame(width: 48, height: 44)
                    }
                    .accessibilityLabel(voice.playing ? "Stop reading" : "Hear \(currentSpeaker)")
                    .accessibilityIdentifier("story.speak")
                }
                Text(step.line).font(.system(.body, design: .rounded).weight(.semibold)).lineSpacing(2)
            }.padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 16)
                .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 21))
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Worked example").font(.subheadline.bold())
                    Spacer()
                    HStack(spacing: 5) {
                        ForEach(chapter.steps.indices, id: \.self) { n in
                            Capsule().fill(n <= index ? Color.fern : Color.line).frame(width: 18, height: 6)
                        }
                    }.accessibilityElement().accessibilityLabel("Step \(index + 1) of \(chapter.steps.count)")
                }.foregroundStyle(Color.pine)
                VStack(spacing: 9) {
                    if run.lesson.isMarket {
                        marketDiagram(index)
                    } else if run.lesson.number == 1 {
                        TeachingDiagram(chapter: run.chapter, step: index, motion: motion)
                    } else {
                        HarborDiagram(lesson: run.lesson.number, chapter: run.chapter, step: index, motion: motion)
                    }
                    Text(step.math).font(.system(.title2, design: .rounded).weight(.heavy))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 13).padding(.horizontal, 12)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 15))
                Text(step.note).font(.body).lineSpacing(2)
            }.padding(.top, 3).id("worked")
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.system(.title2, design: .rounded).weight(.heavy))
            .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(run.retrying ? "Try again · \(item.topic)" : "\(currentSpeaker) · \(item.topic)",
                  systemImage: run.retrying ? "arrow.counterclockwise" : "bubble.left.fill")
                .font(.system(.subheadline, design: .rounded).bold()).foregroundStyle(Color.fern)
            if run.lesson.isMarket, run.index == 3 || run.index == 5 {
                Text(run.index == 3 ? "Jam chart · (jars, dollars)" : "Bread ticket · 3 loaves + $4 tin")
                    .font(.subheadline.bold()).foregroundStyle(Color.quietInk)
            }
            Text(item.prompt).font(.system(.title3, design: .rounded).weight(.bold)).lineSpacing(2)
                .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
                .accessibilityIdentifier("story.q\(run.index + 1)")
            if run.retrying {
                Text("First answer · \(run.mode.display(run.entry.picks[run.index], for: item))")
                    .font(.subheadline.bold()).foregroundStyle(Color.quietInk)
            }
            if run.lesson.isMarket && (run.index == 3 || run.index == 5 || run.index == 6) && !type.isAccessibilitySize {
                marketEvidence
            }
            if run.lesson.number == 1, let equation = StoryCourse.substitution(for: item.id) {
                substitution(equation.left, equation.right)
            }
            if run.mode == .choice {
                // Keep every answer in the accessibility tree even when only one row fits.
                let columns = type >= .xxLarge ? 1 : 2
                Grid(horizontalSpacing: 12, verticalSpacing: 13) {
                    ForEach(Array(stride(from: 0, to: item.choices.count, by: columns)), id: \.self) { start in
                        GridRow {
                            ForEach(item.choices.dropFirst(start).prefix(columns)) { choice in tile(choice) }
                        }
                    }
                }.padding(.top, 4)
            } else {
                StoryExercises(mode: run.mode, item: item, selection: run.selection, paused: paused) { run.choose($0) }
            }
            Button {
                run.showExample()
            } label: {
                Label("See worked example", systemImage: "lightbulb.fill")
                    .font(.subheadline.bold()).frame(maxWidth: .infinity, minHeight: 44)
            }.accessibilityIdentifier("story.example")
        }
    }

    private func substitution(_ left: String, _ right: String) -> some View {
        let value = run.selection.map { item.text(for: $0) }
        return HStack(spacing: 7) {
            if !left.isEmpty { Text(left) }
            Text(value ?? "?")
                .frame(minWidth: 46).padding(.vertical, 5)
                .background(.white, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9)
                    .stroke(Color.fern, style: StrokeStyle(lineWidth: 2, dash: value == nil ? [4, 3] : [])))
            Text(right)
        }
        .font(.system(.title3, design: .rounded).bold()).foregroundStyle(Color.pine)
        .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 15))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Try \(left) \(value ?? "blank") \(right)")
    }

    private func tile(_ choice: Item.Choice) -> some View {
        let selected = run.selection == choice.key
        let shape = RoundedRectangle(cornerRadius: 18)
        return Button {
            Haptics.tap()
            run.choose(choice.key)
        } label: {
            Text(choice.text)
                .font(.system(.headline, design: .rounded).weight(.bold)).multilineTextAlignment(.center)
                .foregroundStyle(selected ? Color.pine : Color.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12).padding(.horizontal, 20).frame(maxWidth: .infinity, minHeight: 65)
                .background(selected ? Color.mintPaper : .white, in: shape)
                .overlay(shape.strokeBorder(selected ? Color.fern : .line, lineWidth: 2))
                .background(shape.fill(selected ? Color.fern : .line).offset(y: 4))
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 18)).foregroundStyle(Color.fern)
                            .background(.white, in: Circle()).offset(x: 3, y: -4)
                    }
                }
                .contentShape(shape)
        }.buttonStyle(TrailPress()).accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("story.choice.\(choice.key)")
    }

    private var feedback: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(item.prompt).font(.system(.body, design: .rounded).weight(.semibold)).lineSpacing(2)
            VStack(alignment: .leading, spacing: 12) {
                Label(run.correct ? "Correct!" : "Let’s work it out",
                      systemImage: run.correct ? "checkmark.circle.fill" : "lightbulb.fill")
                    .font(.system(.title2, design: .rounded).weight(.heavy))
                    .foregroundStyle(run.correct ? Color.pine : Trail.math.tint)
                    .accessibilityAddTraits(.isHeader)
                if !run.correct, let key = run.selection {
                    Text("Your answer · \(run.mode.display(key, for: item))").foregroundStyle(Color.alert)
                }
                Text("Answer · \(run.mode.display(item.answer, for: item))").font(.headline.bold())
                Text(item.explanation).lineSpacing(3)
                if let station = run.exchange {
                    Divider()
                    HStack(alignment: .top, spacing: 10) {
                        if !type.isAccessibilitySize {
                            portrait(currentSpeaker, size: 36)
                        }
                        Text(currentSpeaker + " · " + station.takeaway)
                            .font(.system(.body, design: .rounded).bold())
                            .fixedSize(horizontal: false, vertical: true)
                        Button { voice.toggle(station.takeaway, as: currentSpeaker) } label: {
                            Image(systemName: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                                .font(.headline).frame(width: 44, height: 44)
                        }
                        .accessibilityLabel(voice.playing ? "Stop reading" : "Hear \(currentSpeaker)")
                        .accessibilityIdentifier("story.reaction")
                    }
                }
            }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(run.correct ? Color.mintPaper : .sand, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 16) {
            title(run.lesson.ending)
            Text(run.lesson.payoff).lineSpacing(2)
            VStack(alignment: .leading, spacing: 14) {
                Text("\(run.items.count - run.missed.count) of \(run.items.count) correct")
                    .font(.system(.title2, design: .rounded).weight(.heavy)).accessibilityIdentifier("story.score")
                ForEach(run.lesson.chapters.indices, id: \.self) { n in
                    let group = run.items.indices.filter { run.lesson.chapter(at: $0) == n }
                    let correct = group.filter { !run.missed.contains($0) }.count
                    HStack {
                        Image(systemName: group.count == correct ? "checkmark.circle.fill" : "book.fill")
                            .foregroundStyle(Color.fern).accessibilityHidden(true)
                        Text(run.lesson.chapters[n].skill)
                        Spacer()
                        Text("\(correct)/\(group.count)").bold()
                    }
                }
            }.padding(18).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 22))
            if !run.retryPicks.isEmpty {
                let solved = run.retryPicks.filter { run.items[$0.key].answer == $0.value }.count
                Text("Retry · \(solved) of \(run.retryPicks.count) correct. Your first score stays in the journal.")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Color.pine)
            } else if let first = run.missed.first {
                Text("Review \(run.items[first].topic.lowercased()) with \(run.lesson.chapters[run.lesson.chapter(at: first)].speaker).")
                    .foregroundStyle(Color.quietInk)
            }
        }
    }

    @ViewBuilder private func footer(compact: Bool) -> some View {
        switch run.stage {
        case .explore:
            if let station = run.exchange {
                Button(run.lesson.isMarket ? "Go to " + station.target.lowercased() : station.action) { run.arrive() }
                    .buttonStyle(ChunkyButtonStyle())
                    .accessibilityIdentifier(run.lesson.isMarket ? "market.go" : "harbor.go")
                    .keyboardShortcut(.defaultAction)
            }
        case .teach(let step):
            let row = compact && type < .xxLarge
            let layout = row ? AnyLayout(HStackLayout(spacing: 14)) : AnyLayout(VStackLayout(spacing: 4))
            layout {
                Button(row ? "Skip example" : "Skip to practice") { voice.stop(); run.skip() }
                    .font(.subheadline.bold()).frame(minHeight: 44).accessibilityIdentifier("story.skip")
                next(step == 0 ? "Show me how" : step + 1 == chapter.steps.count ? "Try it" : "Next step")
            }
        case .ask:
            Button("Check answer", action: check)
                .buttonStyle(ChunkyButtonStyle()).disabled(!run.canCheck).accessibilityIdentifier("story.check")
                .keyboardShortcut(.defaultAction)
        case .feedback:
            next((run.retrying ? run.missed.last == run.index : run.finished) ? "See results" : "Continue")
        case .results:
            VStack(spacing: 10) {
                if !run.missed.isEmpty {
                    Button("Review mistakes") { run.retry() }
                        .buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("story.retry")
                }
                if let next = nextLesson {
                    Button("Next · " + next.title) {
                        let entry = store.pickUp(next)
                        run = StoryRun(items: store.entries(entry), entry: entry)
                    }
                    .buttonStyle(ChunkyButtonStyle(prominent: run.missed.isEmpty))
                    .accessibilityIdentifier("story.continue")
                } else {
                    Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle(prominent: run.missed.isEmpty))
                }
            }
        case .unavailable:
            Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle())
        }
    }

    private var nextLesson: TrailLesson? {
        store.lessons(.math).first { $0.number == run.lesson.number + 1 && $0.isStory }
    }

    private func next(_ label: String) -> some View {
        Button {
            voice.stop()
            run.advance()
        } label: {
            Text(label).contentTransition(.identity)
        }.buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("story.next").keyboardShortcut(.defaultAction)
    }

    private func check() {
        guard run.check() else { return }
        if !run.retrying {
            if run.finished { store.finish(run.entry) }
            else { store.save(run.entry) }
        }
        if run.correct { Haptics.success() } else { Haptics.tap() }
    }

    private func exit() {
        voice.stop()
        if run.stage != .unavailable && !run.finished { store.save(run.entry) }
        close()
    }
}

/// On-demand system speech. The written example is always available.
private final class StoryVoice: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var playing = false
    @Published private(set) var speaker: String?
    private var followUp: (String, String)?
    private let speech = AVSpeechSynthesizer()
    private var current: AVSpeechUtterance?

    override init() {
        super.init()
        speech.delegate = self
    }

    func toggle(_ line: String, as speaker: String) {
        if playing { stop(); return }
        self.speaker = speaker
        let text = AVSpeechUtterance(string: line)
        text.voice = AVSpeechSynthesisVoice(language: "en-US")
        text.pitchMultiplier = speaker == "Pip" ? 1.02 : speaker == "Finch" ? 1.15 : 0.94
        text.rate = 0.46
        current = text
        playing = true
        speech.speak(text)
    }

    func converse(_ question: String, _ first: String, _ reply: String, _ second: String) {
        followUp = (reply, second)
        toggle(question, as: first)
    }

    func stop() {
        current = nil
        speaker = nil
        followUp = nil
        speech.stopSpeaking(at: .immediate)
        playing = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard utterance === current else { return }
        playing = false
        current = nil
        speaker = nil
        if let (line, name) = followUp {
            followUp = nil
            toggle(line, as: name)
        }
    }
}

#if DEBUG && targetEnvironment(simulator)
/// An isolated launch for simulator QA. No login, connected account or Screen Time controls.
struct MathStoryPreview: View {
    @ObservedObject var store: TrailStore
    @State private var open: Int? = {
        let args = ProcessInfo.processInfo.arguments
        if let marker = args.firstIndex(of: "-lesson"), args.indices.contains(marker + 1) {
            return Int(args[marker + 1])
        }
        return 1
    }()
    var body: some View {
        let lessons = store.lessons(.math).filter(\.isStory)
        if let open, let lesson = lessons.first(where: { $0.number == open }) {
            StoryLesson(store: store, visit: LessonVisit(entry: store.pickUp(lesson), reviewing: false)) {
                self.open = nil
            }
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("FIELD NOTES CLUB    /    MATH").font(.footnote.bold()).foregroundStyle(Color.fern)
                    FieldTitle(text: "The lantern festival")
                    Text("Seven lessons along the harbor").foregroundStyle(Color.quietInk)
                    ForEach(lessons) { stop in
                        if let lesson = stop.story {
                            Button { open = stop.number } label: {
                                HStack(spacing: 14) {
                                    HarborCover(lesson: lesson).frame(width: 112)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Lesson \(lesson.number)").font(.caption.bold()).foregroundStyle(Color.fern)
                                        Text(lesson.title).font(.system(.headline, design: .rounded).bold())
                                        Text(store.book.checkpoint[stop.id] != nil ? "Resume" : store.completed(stop) ? "Play again" : "Start")
                                            .font(.subheadline).foregroundStyle(Color.quietInk)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption.bold())
                                }.padding(10).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 19))
                            }.buttonStyle(TrailPress()).accessibilityIdentifier("story.start.\(lesson.number)")
                        }
                    }
                }.padding(20)
            }.foregroundStyle(Color.ink).preferredColorScheme(.light)
        }
    }
}
#endif

private extension StoryLesson {
    var currentSpeaker: String {
        guard let stop = run.exchange else { return chapter.speaker }
        switch run.stage {
        case .teach(let step): return run.lesson.teacher(at: run.index, step: step)
        case .explore: return activeLine == 0 ? stop.first : stop.second
        case .feedback: return run.lesson.isMarket ? "Pip" : stop.first
        case .ask: return stop.second
        default: return chapter.speaker
        }
    }

    var speakerInScene: String? {
        if let name = voice.speaker { return name }
        if !motion || activeLine >= 2 || results { return nil }
        return currentSpeaker
    }

    func cueSpeakers() async {
        activeLine = 0
        guard motion, let stop = run.exchange else { return }
        do {
            if run.stage == .explore {
                try await Task.sleep(nanoseconds: UInt64(max(2, min(5, Double(stop.opener.count) / 18)) * 1_000_000_000))
                activeLine = 1
            }
            try await Task.sleep(nanoseconds: 2_900_000_000)
            activeLine = 2
        } catch { return }
    }

    var moment: MarketMoment {
        switch run.stage {
        case .explore: return .explore
        case .teach(let step): return step == 1 ? .point : .talk
        case .ask: return .point
        case .feedback: return run.correct ? .cheer : .think
        case .results: return .complete
        case .unavailable: return .cover
        }
    }

    @ViewBuilder func scene(compact: Bool) -> some View {
        if run.lesson.isMarket {
            let exploring = run.stage == .explore
            Color.clear
                .aspectRatio(exploring ? (compact ? 1.58 : 1.12) : 1.85, contentMode: .fit)
                .overlay {
                    MarketScene(index: results ? run.items.count - 1 : run.index,
                                moment: moment, paused: paused, interact: { run.arrive() },
                                speaker: speakerInScene)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        } else {
            let exploring = run.stage == .explore
            StoryScene(chapter: results ? run.lesson.chapters.count - 1 : run.chapter,
                       beat: beat, lesson: run.lesson, paused: paused, speaking: voice.playing,
                       index: results ? run.items.count - 1 : run.index,
                       activeSpeaker: speakerInScene,
                       target: exploring ? run.exchange?.target : nil,
                       interact: exploring ? { run.arrive() } : nil)
        }
    }

    func conversation(_ station: StoryExchange) -> some View {
        let narrow = type >= .xxLarge
        let layout = narrow ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                            : AnyLayout(HStackLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 10) {
            layout {
                Text(run.lesson.title).font(.system(.title2, design: .rounded).weight(.heavy))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
                if !narrow { Spacer(minLength: 0) }
                Button {
                    if voice.playing { voice.stop() }
                    else {
                        activeLine = 2
                        voice.converse(station.opener, station.first, station.reply, station.second)
                    }
                } label: {
                    Label(voice.playing ? "Stop" : "Listen", systemImage: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                        .font(.subheadline.bold()).fixedSize().frame(minHeight: 44)
                }.accessibilityIdentifier(run.lesson.isMarket ? "market.listen" : "harbor.listen")
            }
            ForEach(0..<2, id: \.self) { line in
                let name = line == 0 ? station.first : station.second
                let left = line == 0
                let text = left ? station.opener : station.reply
                HStack(alignment: .bottom, spacing: 8) {
                    if left && !type.isAccessibilitySize { portrait(name) }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(name).font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(left ? Color.pine : Trail.math.tint)
                        Text(text).font(.system(.body, design: .rounded).weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10).padding(.horizontal, 14)
                    .background(left ? Color.mintPaper : .sand, in: RoundedRectangle(cornerRadius: 19))
                    .overlay {
                        if speakerInScene == name {
                            RoundedRectangle(cornerRadius: 19).strokeBorder(left ? Color.fern : Trail.math.tint,
                                                                            lineWidth: 1.5)
                        }
                    }
                    if !left && !type.isAccessibilitySize { portrait(name) }
                }.accessibilityElement(children: .combine)
                    .accessibilityIdentifier("story.line.\(line)")
                    .id(left ? "dialogue-opener" : "dialogue-reply")
            }
        }
    }

    func portrait(_ name: String, size: CGFloat = 48) -> some View {
        Image(name).resizable().scaledToFit().frame(width: size, height: size * 1.125).accessibilityHidden(true)
    }

    var marketEvidence: some View {
        Group {
            if run.index == 3 {
                Canvas { g, size in
                    let x = size.width * 0.22, w = size.width * 0.56
                    for i in 0...4 {
                        let a = x + CGFloat(i) * w / 4
                        g.fill(Path(CGRect(x: a, y: 6, width: 1, height: 52)), with: .color(.line))
                    }
                    for i in 0...5 {
                        let b = 8 + CGFloat(i) * 10
                        g.fill(Path(CGRect(x: x, y: b, width: w, height: 1)), with: .color(.line))
                    }
                    let a = CGPoint(x: x, y: 48), b = CGPoint(x: x + w, y: 8)
                    var path = Path()
                    path.move(to: a)
                    path.addLine(to: b)
                    g.stroke(path, with: .color(.fern), lineWidth: 3)
                    for p in [a, b] {
                        g.fill(Path(ellipseIn: CGRect(x: p.x - 5, y: p.y - 5, width: 10, height: 10)),
                               with: .color(.pine))
                    }
                    g.draw(Text("(0, 2)").font(.footnote.bold()), at: CGPoint(x: a.x - 10, y: 47), anchor: .trailing)
                    g.draw(Text("(4, 10)").font(.footnote.bold()), at: CGPoint(x: b.x + 10, y: 11), anchor: .leading)
                }.frame(height: 62)
            } else if run.index == 5 {
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { _ in
                        Image("MarketItem6").resizable().scaledToFit().frame(width: 36, height: 36)
                    }
                    Text("+ $4 = $19").font(.system(.headline, design: .rounded).bold())
                }
            } else {
                HStack(spacing: 3) {
                    ForEach([1, 2, 4, 5, 6], id: \.self) { n in
                        VStack(spacing: 2) {
                            Image("MarketItem\(n)").resizable().scaledToFit().frame(width: 32, height: 32)
                            Text([1: "6 × $1", 2: "$4", 4: "$2", 5: "$4", 6: "$5"][n] ?? "")
                                .font(.system(.footnote, design: .rounded).bold())
                        }.frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity).padding(9)
        .background(Color.sand, in: RoundedRectangle(cornerRadius: 17))
        .accessibilityHidden(true)
    }

    @ViewBuilder func marketDiagram(_ step: Int) -> some View {
        HStack(spacing: 5) {
            if run.chapter == 0 {
                ForEach(0..<7, id: \.self) { i in
                    Image(systemName: i < 2 || step == 2 ? "leaf.fill" : "leaf")
                        .foregroundStyle(Color.fern).opacity(i < 2 && step == 1 ? 0.32 : 1)
                        .font(.system(size: 20))
                }
            } else if run.chapter == 1 {
                ForEach(0..<5, id: \.self) { i in
                    Image("MarketItem4").resizable().scaledToFit().frame(width: 32, height: 32)
                        .opacity(i < 2 && step > 0 ? 0.24 : 1)
                }
            } else {
                Image("MarketItem6").resizable().frame(width: 30, height: 30)
                Image("MarketItem6").resizable().frame(width: 30, height: 30)
                Text("+").bold()
                Image("MarketItem2").resizable().frame(width: 30, height: 30)
            }
        }.accessibilityHidden(true)
    }
}
