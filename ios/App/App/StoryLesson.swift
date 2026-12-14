import SwiftUI
import AVFoundation

struct StoryLesson: View {
    @ObservedObject var store: TrailStore
    let close: () -> Void
    @State private var run: StoryRun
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

    private var chapter: StoryChapter { StoryCourse.chapters[run.chapter] }
    private var item: Item { run.items[run.index] }
    private var results: Bool { run.stage == .results }
    private var motion: Bool { !reduceMotion && !paused }

    private var beat: StoryScene.Beat {
        switch run.stage {
        case .teach(let step): return step == 0 ? .arrive : .teach(step)
        case .ask: return .question(run.index)
        case .feedback: return run.correct ? .right : .rethink
        case .results: return .home
        case .unavailable: return .cover
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if run.stage == .unavailable {
                Text("This lesson couldn’t open. Return to your trail and try again later.").padding()
                Spacer()
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            StoryScene(chapter: results ? StoryCourse.chapters.count - 1 : run.chapter,
                                       beat: beat, paused: paused, speaking: voice.playing)
                                .id("scene")
                            Group {
                                switch run.stage {
                                case .teach(let step): example(step)
                                case .ask: question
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
                    .onChange(of: run.stage) { stage in
                        reader.scrollTo("scene", anchor: .top)
                        headingFocused = true
                        if stage == .feedback {
                            UIAccessibility.post(notification: .announcement,
                                                 argument: run.correct ? "Correct" : "Let’s work it out")
                        }
                    }
                }
            }
            footer.padding(.horizontal, 20).padding(.vertical, 10).frame(maxWidth: 560)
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
                        Text(run.retrying ? "Mistake review" : "Math · Lesson 1")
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
    }

    private func example(_ index: Int) -> some View {
        let step = chapter.steps[index]
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label(chapter.setting, systemImage: "mappin.and.ellipse")
                    .font(.system(.subheadline, design: .rounded).bold())
                Spacer()
                Text("Part \(run.chapter + 1) of \(StoryCourse.chapters.count)").font(.subheadline.weight(.semibold))
            }.foregroundStyle(Color.fern)
            title(chapter.skill)
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(chapter.speaker).font(.system(.headline, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
                    Spacer()
                    Button { voice.toggle(step.line, chapter: run.chapter) } label: {
                        Image(systemName: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                            .font(.headline).foregroundStyle(Color.pine).frame(width: 48, height: 44)
                    }
                    .accessibilityLabel(voice.playing ? "Stop reading" : "Hear \(chapter.speaker)")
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
                    TeachingDiagram(chapter: run.chapter, step: index, motion: motion)
                    Text(step.math).font(.system(.title2, design: .rounded).weight(.heavy))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 13).padding(.horizontal, 12)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 15))
                Text(step.note).font(.body).lineSpacing(2)
            }.padding(.top, 3)
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.system(.title2, design: .rounded).weight(.heavy))
            .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(run.retrying ? "Try again · \(item.topic)" : "\(chapter.speaker) · \(item.topic)",
                  systemImage: run.retrying ? "arrow.counterclockwise" : "bubble.left.fill")
                .font(.system(.subheadline, design: .rounded).bold()).foregroundStyle(Color.fern)
            Text(item.prompt).font(.system(.title3, design: .rounded).weight(.bold)).lineSpacing(2)
                .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
                .accessibilityIdentifier("story.q\(run.index + 1)")
            if run.retrying {
                Text("First answer · \(item.text(for: run.entry.picks[run.index]))")
                    .font(.subheadline.bold()).foregroundStyle(Color.quietInk)
            }
            if let equation = StoryCourse.substitution(for: item.id) {
                substitution(equation.left, equation.right)
            }
            // Keep every answer in the accessibility tree even when only one row fits.
            let columns = type >= .xxLarge ? 1 : 2
            Grid(horizontalSpacing: 12, verticalSpacing: 13) {
                ForEach(Array(stride(from: 0, to: item.choices.count, by: columns)), id: \.self) { start in
                    GridRow {
                        ForEach(item.choices.dropFirst(start).prefix(columns)) { choice in tile(choice) }
                    }
                }
            }.padding(.top, 4)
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
                .id(value).transition(motion ? .scale.combined(with: .opacity) : .identity)
            Text(right)
        }
        .font(.system(.title3, design: .rounded).bold()).foregroundStyle(Color.pine)
        .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 15))
        .animation(motion ? .easeOut(duration: 0.18) : nil, value: value)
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
                .padding(.vertical, 10).padding(.horizontal, 10).frame(maxWidth: .infinity, minHeight: 65)
                .background(selected ? Color.mintPaper : .white, in: shape)
                .overlay(shape.strokeBorder(selected ? Color.fern : .line, lineWidth: 2))
                .background(shape.fill(selected ? Color.fern : .line).offset(y: 4))
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.fern)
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
                    Text("Your answer · \(item.text(for: key))").foregroundStyle(Color.alert)
                }
                Text("Answer · \(item.text(for: item.answer))").font(.headline.bold())
                Text(item.explanation).lineSpacing(3)
            }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(run.correct ? Color.mintPaper : .sand, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 16) {
            title("The ferry made it home!")
            Text("You used equations to pack supplies, climb the trail and light the beacon.").lineSpacing(2)
            VStack(alignment: .leading, spacing: 14) {
                Text("\(run.items.count - run.missed.count) of \(run.items.count) correct")
                    .font(.system(.title2, design: .rounded).weight(.heavy)).accessibilityIdentifier("story.score")
                ForEach(StoryCourse.chapters.indices, id: \.self) { n in
                    let group = run.items.indices.filter { StoryCourse.chapterIndex(for: $0) == n }
                    let correct = group.filter { !run.missed.contains($0) }.count
                    HStack {
                        Image(systemName: group.count == correct ? "checkmark.circle.fill" : "book.fill")
                            .foregroundStyle(Color.fern).accessibilityHidden(true)
                        Text(StoryCourse.chapters[n].skill)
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
                Text("Review \(run.items[first].topic.lowercased()) with \(StoryCourse.chapters[StoryCourse.chapterIndex(for: first)].speaker).")
                    .foregroundStyle(Color.quietInk)
            }
        }
    }

    @ViewBuilder private var footer: some View {
        switch run.stage {
        case .teach(let step):
            VStack(spacing: 4) {
                Button("Skip to practice") { voice.stop(); run.skip() }
                    .font(.subheadline.bold()).frame(minHeight: 44).accessibilityIdentifier("story.skip")
                next(step == 0 ? "Show me how" : step + 1 == chapter.steps.count ? "Try it" : "Next step")
            }
        case .ask:
            Button("Check answer", action: check)
                .buttonStyle(ChunkyButtonStyle()).disabled(run.selection == nil).accessibilityIdentifier("story.check")
                .keyboardShortcut(.defaultAction)
        case .feedback:
            next((run.retrying ? run.missed.last == run.index : run.finished) ? "See results" : "Continue")
        case .results:
            VStack(spacing: 10) {
                if !run.missed.isEmpty {
                    Button("Review mistakes") { run.retry() }
                        .buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("story.retry")
                }
                Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle(prominent: run.missed.isEmpty))
            }
        case .unavailable:
            Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle())
        }
    }

    private func next(_ label: String) -> some View {
        Button(label) {
            voice.stop()
            run.advance()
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
    private let speech = AVSpeechSynthesizer()
    private var current: AVSpeechUtterance?

    override init() {
        super.init()
        speech.delegate = self
    }

    func toggle(_ line: String, chapter: Int) {
        if playing { stop(); return }
        let text = AVSpeechUtterance(string: line)
        text.voice = AVSpeechSynthesisVoice(language: "en-US")
        text.pitchMultiplier = [1.02, 1.15, 0.94][chapter]
        text.rate = 0.46
        current = text
        playing = true
        speech.speak(text)
    }

    func stop() {
        current = nil
        speech.stopSpeaking(at: .immediate)
        playing = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if utterance === current { playing = false; current = nil }
    }
}

#if DEBUG && targetEnvironment(simulator)
/// An isolated launch for simulator QA. No login, connected account or Screen Time controls.
struct MathStoryPreview: View {
    @ObservedObject var store: TrailStore
    @State private var open = true
    var body: some View {
        if let lesson = store.lessons(.math).first(where: \.isStory) {
            if open {
                StoryLesson(store: store, visit: LessonVisit(entry: store.pickUp(lesson), reviewing: false)) {
                    open = false
                }
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    StoryScene(chapter: 0, beat: .cover)
                    Text("Math · Lesson 1").font(.headline).foregroundStyle(Color.fern)
                    FieldTitle(text: lesson.title)
                    Text("Learn to solve linear equations in three parts with eight practice questions.")
                    Button(store.book.checkpoint[lesson.id] == nil ? "Start lesson" : "Resume lesson") { open = true }
                        .buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("story.start")
                }.padding(22).preferredColorScheme(.light)
            }
        } else { Text("Couldn’t load the bundled Math lesson.") }
    }
}
#endif
