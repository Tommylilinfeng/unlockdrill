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
        case .teach(let step): return run.lesson.isLighthouse && step == 0 ? .arrive : .teach(step)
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
                            VStack(alignment: .leading, spacing: compact ? 9 : 14) {
                                Color.clear.frame(height: 1).id("scene")
                                if showsScene(compact) {
                                    scene(compact: compact)
                                        .clipped().transaction { $0.animation = nil }
                                }
                                Group {
                                    switch run.stage {
                                    case .explore: if let exchange = run.exchange { conversation(exchange) }
                                    case .teach(let step): example(step, compact: compact)
                                    case .ask: question(compact: compact).id("prompt")
                                    case .feedback: feedback(compact: compact)
                                    case .results: summary(compact: compact)
                                    case .unavailable: EmptyView()
                                    }
                                }
                                .fixedSize(horizontal: false, vertical: true)
                            }
                            .task(id: run.stage) { await cueSpeakers() }
                            .padding(.horizontal, 20).padding(.bottom, 16)
                            .frame(maxWidth: 560)
                        }
                        .background(alignment: .bottom) {
                            if run.stage == .feedback { feedbackTint }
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
                            if case .teach(let step) = stage, step > 0, !type.isAccessibilitySize, compact {
                                // On short screens reveal the new calculation and its explanation together.
                                reader.scrollTo("worked", anchor: .bottom)
                            } else if stage == .ask && (compact || type.isAccessibilitySize) {
                                reader.scrollTo("prompt", anchor: .top)
                            } else {
                                reader.scrollTo("scene", anchor: .top)
                            }
                            headingFocused = true
                        }
                    }
                }
                footer(compact: compact).padding(.horizontal, 20).padding(.vertical, 10).frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                    .background((run.stage == .feedback ? feedbackTint : Color.white).ignoresSafeArea(edges: .bottom))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }.background(Color.white).foregroundStyle(Color.ink)
            .preferredColorScheme(.light).tint(.fern)
            .onDisappear { voice.stop() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in voice.stop() }
    }

    private var feedbackTint: Color { run.correct ? Color.seaFoam : Color.sand }

    private func showsScene(_ compact: Bool) -> Bool {
        switch run.stage {
        case .explore: return true
        case .results: return !type.isAccessibilitySize
        case .teach(let step): return run.lesson.isLighthouse && step == 0 && !compact && type <= .large
        default: return false
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: exit) {
                Image(systemName: "xmark").font(.headline).frame(width: 44, height: 48)
            }.accessibilityLabel(run.finished ? "Close lesson" : "Save and exit").accessibilityIdentifier("story.exit")
            if results || run.stage == .unavailable {
                Text(results ? "Lesson results" : run.lesson.section).font(.headline)
                Spacer()
            } else {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 5) {
                        Text(run.retrying ? "Mistake review" : "\(run.lesson.section) · Lesson \(run.lesson.number)")
                        Spacer(minLength: 0)
                        Text("\(run.ordinal)/\(run.questionTotal)").monospacedDigit()
                            .accessibilityLabel("Question \(run.ordinal) of \(run.questionTotal)")
                    }.font(.system(.subheadline, design: .rounded).weight(.heavy))
                    LessonMeter(value: run.checked, total: run.questionTotal, tint: run.retrying ? .lagoon : .clover)
                        .accessibilityLabel(run.retrying ? "Mistakes retried" : "Questions answered")
                }
            }
            if !reduceMotion {
                Button { paused.toggle() } label: {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                        .font(.body.weight(.bold)).frame(width: 44, height: 48)
                }.accessibilityLabel(paused ? "Resume animation" : "Pause animation").accessibilityIdentifier("story.pause")
            }
        }.foregroundStyle(Color.pine).padding(.horizontal, 10).padding(.bottom, 4)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func example(_ index: Int, compact: Bool) -> some View {
        let step = chapter.steps[index]
        return VStack(alignment: .leading, spacing: compact || showsScene(compact) ? 8 : 14) {
            HStack(spacing: 8) {
                Label(chapter.setting, systemImage: "mappin.and.ellipse")
                    .font(.system(.subheadline, design: .rounded).bold())
                Spacer()
                Text("Step \(index + 1) of \(chapter.steps.count)").font(.subheadline.weight(.semibold))
            }.foregroundStyle(Color.fern)
            title(chapter.skill)
            HStack(alignment: .bottom, spacing: 9) {
                if !type.isAccessibilitySize && !showsScene(compact) {
                    actor(currentSpeaker, size: compact ? 78 : 96, pose: .pointing)
                }
                VStack(alignment: .leading, spacing: 1) {
                    HStack {
                        Text(currentSpeaker).font(.system(.headline, design: .rounded).weight(.heavy))
                            .foregroundStyle(speakerColor(currentSpeaker))
                        Spacer(minLength: 0)
                        Button { voice.toggle(step.line, as: currentSpeaker) } label: {
                            Image(systemName: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                                .font(.headline).foregroundStyle(Color.lagoon).frame(width: 44, height: 44)
                        }
                        .accessibilityLabel(voice.playing ? "Stop reading" : "Hear \(currentSpeaker)")
                        .accessibilityIdentifier("story.speak")
                    }
                    Text(step.line).font(.system(.body, design: .rounded).weight(.semibold)).lineSpacing(2)
                }.padding(.horizontal, 15).padding(.bottom, 15)
                    .background(Bubble(left: true, tail: !type.isAccessibilitySize && !showsScene(compact))
                        .fill(.white))
                    .overlay(Bubble(left: true, tail: !type.isAccessibilitySize && !showsScene(compact))
                        .stroke(Color.line, lineWidth: 2.2))
            }
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Worked example").font(.system(.headline, design: .rounded).weight(.heavy))
                    Spacer()
                    HStack(spacing: 5) {
                        ForEach(chapter.steps.indices, id: \.self) { n in
                            Capsule().fill(n <= index ? Color.fern : Color.line).frame(width: 18, height: 6)
                        }
                    }.accessibilityElement().accessibilityLabel("Step \(index + 1) of \(chapter.steps.count)")
                }.foregroundStyle(Color.pine)
                VStack(spacing: 9) {
                    if run.lesson.isReading {
                        ReadingMark(index: index, motion: motion)
                    } else if run.lesson.isMarket {
                        marketDiagram(index)
                    } else if run.lesson.isLighthouse {
                        TeachingDiagram(chapter: run.chapter, step: index, motion: motion)
                    } else {
                        HarborDiagram(lesson: run.lesson.number, chapter: run.chapter, step: index, motion: motion)
                    }
                    Text(step.example).font(.system(run.lesson.isReading ? .title2 : .title, design: .rounded).weight(.heavy))
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity).padding(.vertical, compact || showsScene(compact) ? 12 : 18).padding(.horizontal, 12)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 15))
                Text(step.note).font(.system(.body, design: .rounded).weight(.medium)).lineSpacing(2)
            }.padding(.top, 3).id("worked")
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.system(.title2, design: .rounded).weight(.heavy))
            .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
    }

    private func question(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 12 : 18) {
            HStack(spacing: 11) {
                if !type.isAccessibilitySize {
                    actor(currentSpeaker, size: compact ? 59 : 82, pose: .thinking)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(run.retrying ? "TRY AGAIN" : currentSpeaker.uppercased())
                        .font(.system(.caption, design: .rounded).weight(.black)).tracking(1.1)
                        .foregroundStyle(speakerColor(currentSpeaker))
                    Text(item.topic).font(.system(.title2, design: .rounded).weight(.heavy))
                }
            }
            if run.lesson.isMarket, run.index == 3 || run.index == 5 {
                Text(run.index == 3 ? "Jam chart · (jars, dollars)" : "Bread ticket · 3 loaves + $4 tin")
                    .font(.subheadline.bold()).foregroundStyle(Color.quietInk)
            }
            Group {
                if run.lesson.isReading { ReadingPrompt(text: item.prompt) }
                else { Text(item.prompt).font(.system(compact ? .headline : .title3, design: .rounded).weight(.bold)).lineSpacing(2) }
            }.accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
                .accessibilityIdentifier("story.q\(run.index + 1)")
            if run.retrying {
                Text("First answer · \(run.mode.display(run.entry.picks[run.index], for: item))")
                    .font(.subheadline.bold()).foregroundStyle(Color.quietInk)
            }
            if run.lesson.isMarket && (run.index == 3 || run.index == 5 || run.index == 6) && !type.isAccessibilitySize {
                marketEvidence
            }
            if run.lesson.isLighthouse, let equation = StoryCourse.substitution(for: item.id) {
                substitution(equation.left, equation.right)
            }
            if run.mode == .choice {
                // Keep every answer in the accessibility tree even when only one row fits.
                let short = type <= .large && !run.retrying && !run.lesson.isMarket &&
                    (compact ? item.prompt.count < 58 && run.lesson.number > 1 : item.prompt.count < 150)
                let columns = run.lesson.isReading || type >= .xxLarge || short ? 1 : 2
                Grid(horizontalSpacing: 12, verticalSpacing: 13) {
                    ForEach(Array(stride(from: 0, to: item.choices.count, by: columns)), id: \.self) { start in
                        GridRow {
                            ForEach(item.choices.dropFirst(start).prefix(columns)) { choice in tile(choice, row: columns == 1) }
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
                    .foregroundStyle(Color.deepSea).font(.system(.subheadline, design: .rounded).weight(.heavy)).frame(maxWidth: .infinity, minHeight: 44)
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

    private func tile(_ choice: Item.Choice, row: Bool) -> some View {
        let selected = run.selection == choice.key
        let shape = RoundedRectangle(cornerRadius: 18)
        return Button {
            Haptics.tap()
            run.choose(choice.key)
        } label: {
            HStack(spacing: 12) {
                if row && !type.isAccessibilitySize {
                    Text(choice.key)
                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                        .foregroundStyle(selected ? Color.white : Color.quietInk)
                        .frame(width: 33, height: 33)
                        .background(selected ? Color.lagoon : Color.line.opacity(0.5),
                                    in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityHidden(true)
                }
                Text(choice.text)
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(selected ? Color.deepSea : Color.ink)
                    .multilineTextAlignment(row ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: row ? .leading : .center)
            }
                .padding(.vertical, row ? 10 : 12).padding(.horizontal, row ? 14 : 20).padding(.trailing, row ? 27 : 0)
                .frame(maxWidth: .infinity, minHeight: row ? 56 : 65)
                .background(selected ? Color(red: 0.86, green: 0.95, blue: 1) : .white, in: shape)
                .overlay(shape.strokeBorder(selected ? Color.lagoon : .line, lineWidth: 2))
                .background(shape.fill(selected ? Color.lagoon : .line).offset(y: 4))
                .overlay(alignment: row ? .trailing : .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundStyle(Color.lagoon)
                            .background(.white, in: Circle()).offset(x: row ? -12 : 3, y: row ? 0 : -4)
                    }
                }
                .contentShape(shape)
        }.buttonStyle(TrailPress()).accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("story.choice.\(choice.key)")
    }

    private func feedback(compact: Bool) -> some View {
        let color = run.correct ? Color.pine : Trail.math.tint
        return VStack(alignment: .leading, spacing: compact ? 14 : 20) {
            HStack(spacing: 12) {
                if !type.isAccessibilitySize {
                    actor(currentSpeaker, size: compact ? 72 : 106, pose: run.correct ? .cheering : .thinking)
                        .overlay {
                            if run.correct && motion { AnswerStars() }
                        }
                }
                Label(run.correct ? "Correct!" : "Let’s work it out",
                      systemImage: run.correct ? "checkmark.circle.fill" : "lightbulb.fill")
                    .font(.system(.title2, design: .rounded).weight(.heavy))
                    .foregroundStyle(color).accessibilityAddTraits(.isHeader).accessibilityFocused($headingFocused)
            }
            VStack(alignment: .leading, spacing: 12) {
                Text(item.prompt).font(.system(.body, design: .rounded).weight(.semibold)).lineSpacing(2)
                Divider()
                if !run.correct, let key = run.selection {
                    Text("Your answer · \(run.mode.display(key, for: item))").foregroundStyle(Color.alert)
                        .font(.system(.body, design: .rounded).weight(.semibold))
                }
                Text("Answer · \(run.mode.display(item.answer, for: item))")
                    .font(.system(.title3, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
            }.padding(17).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 22))
                .background(RoundedRectangle(cornerRadius: 22).fill(color.opacity(0.14)).offset(y: 4))
            if run.lesson.isLighthouse && type <= .large {
                if let substitution = StoryCourse.substitution(for: item.id) {
                    equationCheck(substitution.left, item.text(for: item.answer), substitution.right)
                } else if item.id == "harbor-m-1" {
                    equationCheck("x + 4", "− 4", "= 11 − 4")
                }
            }
            Text(item.explanation).font(.system(.body, design: .rounded).weight(.medium)).lineSpacing(3)
            if let station = run.exchange {
                Divider()
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(currentSpeaker).font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(speakerColor(currentSpeaker))
                        Text(station.takeaway).font(.system(.body, design: .rounded).bold())
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    Button { voice.toggle(station.takeaway, as: currentSpeaker) } label: {
                        Image(systemName: voice.playing ? "stop.circle.fill" : "speaker.wave.2.fill")
                            .font(.headline).frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(voice.playing ? "Stop reading" : "Hear \(currentSpeaker)")
                    .accessibilityIdentifier("story.reaction")
                }
            }
        }
    }

    private func equationCheck(_ left: String, _ number: String, _ right: String) -> some View {
        HStack(spacing: 8) {
            if !left.isEmpty { Text(left) }
            Text(number).foregroundStyle(Color.white).padding(.horizontal, 10).padding(.vertical, 5)
                .background(Color.evergreen, in: RoundedRectangle(cornerRadius: 11))
            Text(right)
        }.font(.system(.title2, design: .rounded).weight(.heavy)).foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity).padding(.vertical, 6)
            .accessibilityElement(children: .combine)
    }

    private func summary(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 10 : 16) {
            title(run.lesson.ending)
            HStack(spacing: 12) {
                Stamp(name: "PathCrown", size: compact ? 46 : 54)
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(run.items.count - run.missed.count) of \(run.items.count) correct")
                        .font(.system(.title2, design: .rounded).weight(.heavy)).accessibilityIdentifier("story.score")
                    if !run.retryPicks.isEmpty {
                        Text(run.needsReview ? "Retry · \(run.corrected) of \(run.missed.count) correct" : "All mistakes corrected")
                            .font(.system(.headline, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
                            .accessibilityIdentifier("story.corrected")
                        Text("Your first score stays in the journal.").font(.footnote.weight(.medium))
                    } else {
                        Text("\(run.lesson.section) · Lesson \(run.lesson.number)").font(.subheadline.bold())
                    }
                }
            }.padding(compact ? 11 : 15).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 21))
            VStack(alignment: .leading, spacing: compact ? 6 : 11) {
                if !run.retryPicks.isEmpty {
                    Text("First attempt").font(.system(.headline, design: .rounded).weight(.heavy))
                }
                ForEach(run.lesson.chapters.indices, id: \.self) { n in
                    let group = run.items.indices.filter { run.lesson.chapter(at: $0) == n }
                    let correct = group.filter { !run.missed.contains($0) }.count
                    let fixed = group.count != correct && group.allSatisfy {
                        !run.missed.contains($0) || run.retryPicks[$0] == run.items[$0].answer
                    }
                    HStack(spacing: 10) {
                        Image(systemName: group.count == correct || fixed ? "checkmark.circle.fill" : "book.fill")
                            .foregroundStyle(group.count == correct || fixed ? Color.clover : Color.lagoon)
                            .frame(width: 24).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(run.lesson.chapters[n].skill)
                            if fixed { Text("Corrected on retry").font(.caption.bold()).foregroundStyle(Color.pine) }
                        }
                        Spacer(minLength: 0)
                        Text("\(correct)/\(group.count)").bold().fixedSize()
                    }
                }
            }.font(.system(.body, design: .rounded).weight(.semibold))
            Text(run.lesson.payoff).font(.system(compact ? .subheadline : .body, design: .rounded).weight(.medium)).lineSpacing(2)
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
            let row = (compact || run.lesson.isLighthouse) && type < .xxLarge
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
                if run.needsReview {
                    Button("Review mistakes") { run.retry() }
                        .buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("story.retry")
                }
                if let next = nextLesson {
                    Button("Next · " + next.title) {
                        let entry = store.pickUp(next)
                        run = StoryRun(items: store.entries(entry), entry: entry)
                    }
                    .buttonStyle(ChunkyButtonStyle(prominent: !run.needsReview))
                    .accessibilityIdentifier("story.continue")
                } else {
                    Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle(prominent: !run.needsReview))
                }
            }
        case .unavailable:
            Button("Back to trail", action: exit).buttonStyle(ChunkyButtonStyle())
        }
    }

    private var nextLesson: TrailLesson? {
        store.lessons(run.lesson.subject).first { $0.number == run.lesson.number + 1 && $0.isStory }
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
    private var speech: AVSpeechSynthesizer?
    private var current: AVSpeechUtterance?

    func toggle(_ line: String, as speaker: String) {
        if playing { stop(); return }
        self.speaker = speaker
        let text = AVSpeechUtterance(string: line)
        text.voice = AVSpeechSynthesisVoice(language: "en-US")
        text.pitchMultiplier = speaker == "Pip" ? 1.02 : speaker == "Finch" ? 1.15 : 0.94
        text.rate = 0.46
        current = text
        playing = true
        if speech == nil {
            speech = AVSpeechSynthesizer()
            speech?.delegate = self
        }
        speech?.speak(text)
    }

    func converse(_ question: String, _ first: String, _ reply: String, _ second: String) {
        followUp = (reply, second)
        toggle(question, as: first)
    }

    func stop() {
        current = nil
        speaker = nil
        followUp = nil
        speech?.stopSpeaking(at: .immediate)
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
    @State private var tab = 0
    @State private var visit: LessonVisit?
    @State private var open: Int? = {
        let args = ProcessInfo.processInfo.arguments
        if TrailStore.previewTrail { return nil }
        if let marker = args.firstIndex(of: "-lesson"), args.indices.contains(marker + 1) {
            return Int(args[marker + 1])
        }
        return 1
    }()
    var body: some View {
        if let open, let lesson = store.lessons(store.book.subject).first(where: { $0.isStory && $0.number == open }) {
            StoryLesson(store: store, visit: LessonVisit(entry: store.pickUp(lesson), reviewing: false)) {
                self.open = nil
            }
        } else {
            PracticeTabs(store: store, tab: $tab, blocker: nil, blocking: nil, open: { visit = $0 }) {
                NavigationStack {
                    List {
                        Section("Practice plan") {
                            Picker("Subject", selection: $store.book.subject) {
                                ForEach(Trail.allCases) { Text($0.rawValue).tag($0) }
                            }
                            Picker("Weekly goal", selection: $store.book.days) {
                                ForEach([2,3,5], id: \.self) { Text("\($0) days").tag($0) }
                            }
                        }
                        Text("Simulator preview. This notebook stays on this simulator.").foregroundStyle(Color.quietInk)
                    }.navigationTitle("Settings")
                }
            }.fullScreenCover(item: $visit) { attempt in
                if HarborLesson.matching(attempt.entry.ids) != nil {
                    StoryLesson(store: store, visit: attempt) { visit = nil }
                } else {
                    FieldLesson(store: store, visit: attempt) { visit = nil }
                }
            }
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
                        .font(.system(.subheadline, design: .rounded).weight(.heavy))
                        .fixedSize().foregroundStyle(Color.deepSea).padding(.horizontal, 12).frame(minHeight: 44)
                        .background(Color.lagoon.opacity(0.10), in: Capsule())
                }.accessibilityIdentifier(run.lesson.isMarket ? "market.listen" : "harbor.listen")
            }
            ForEach(0..<2, id: \.self) { line in
                let name = line == 0 ? station.first : station.second
                let left = line == 0
                let text = left ? station.opener : station.reply
                HStack(alignment: .bottom, spacing: 8) {
                    if left && !type.isAccessibilitySize { actor(name, size: 62, pose: .idle) }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(name).font(.system(.subheadline, design: .rounded).weight(.heavy))
                            .foregroundStyle(speakerColor(name))
                        Text(text).font(.system(.body, design: .rounded).weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10).padding(.horizontal, 14)
                    .background(Bubble(left: left, tail: !type.isAccessibilitySize)
                        .fill(speakerInScene == name ? speakerColor(name).opacity(0.08) : Color.white))
                    .overlay(Bubble(left: left, tail: !type.isAccessibilitySize)
                        .stroke(speakerInScene == name ? speakerColor(name) : Color.line,
                                style: StrokeStyle(lineWidth: 2, lineJoin: .round)))
                    if !left && !type.isAccessibilitySize { actor(name, size: 62, pose: .idle, right: false) }
                }.accessibilityElement(children: .combine)
                    .accessibilityIdentifier("story.line.\(line)")
                    .id(left ? "dialogue-opener" : "dialogue-reply")
            }
        }
    }

    func speakerColor(_ name: String) -> Color {
        switch name {
        case "Finch": return Color(red: 0.70, green: 0.26, blue: 0.17)
        case "Dot": return Trail.math.tint
        default: return .fern
        }
    }

    func actor(_ name: String, size: CGFloat, pose: StoryPose, right: Bool = true) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: !motion)) { tick in
            let t = motion ? tick.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 120) : 0
            let talking = (run.stage == .explore || pose == .pointing || voice.playing) && speakerInScene == name
            StoryActor(name: name, pose: talking && motion ? .talking : pose, time: t, facingRight: right)
        }.frame(width: size, height: size).accessibilityHidden(true).allowsHitTesting(false)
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

/// Tail and border use the same path. The tail fits in the gap beside the speaker.
struct Bubble: Shape {
    let left: Bool
    let tail: Bool
    func path(in rect: CGRect) -> Path {
        guard tail else { return Path(roundedRect: rect, cornerRadius: 19) }
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: 0, y: 19))
        p.addQuadCurve(to: CGPoint(x: 19, y: 0), control: .zero)
        p.addLine(to: CGPoint(x: w - 19, y: 0))
        p.addQuadCurve(to: CGPoint(x: w, y: 19), control: CGPoint(x: w, y: 0))
        p.addLine(to: CGPoint(x: w, y: h - 19))
        p.addQuadCurve(to: CGPoint(x: w - 19, y: h), control: CGPoint(x: w, y: h))
        p.addLine(to: CGPoint(x: 19, y: h))
        p.addQuadCurve(to: CGPoint(x: 0, y: h - 19), control: CGPoint(x: 0, y: h))
        p.addLine(to: CGPoint(x: 0, y: h - 22))
        p.addLine(to: CGPoint(x: -10, y: h - 28))
        p.addLine(to: CGPoint(x: 0, y: h - 36))
        p.closeSubpath()
        return left ? p : p.applying(CGAffineTransform(translationX: w, y: 0).scaledBy(x: -1, y: 1))
    }
}

/// Short, non-blocking accent. Its bounds never intrude into the explanation.
private struct AnswerStars: View {
    @State private var lifted = false
    var body: some View {
        GeometryReader { geo in
            ForEach(0..<3, id: \.self) { i in
                Stamp(name: "PathStar", size: i == 1 ? 18 : 14)
                    .scaleEffect(lifted ? 1 : 0.3)
                    .opacity(lifted ? 0 : 1)
                    .position(x: geo.size.width * [0.12, 0.74, 0.88][i],
                              y: geo.size.height * (lifted ? 0.12 : (i == 2 ? 0.84 : 0.46)))
                    .animation(.easeOut(duration: 0.88).delay(Double(i) * 0.11), value: lifted)
            }
        }.clipped().allowsHitTesting(false).accessibilityHidden(true)
            .onAppear { lifted = true }
    }
}

/// Keep passage text and the task in reading order. Only the illustration above can move.
private struct ReadingPrompt: View {
    let text: String
    var body: some View {
        let sections = text.components(separatedBy: "\n\n")
        let instructionFirst = sections.first?.hasPrefix("Which choice completes") == true
        VStack(alignment: .leading, spacing: 12) {
            if sections.count == 2 {
                Text(sections[instructionFirst ? 1 : 0])
                    .font(.system(.title3, design: .serif)).lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.sand.opacity(0.8), in: RoundedRectangle(cornerRadius: 16))
            }
            Text(sections.count == 2 ? sections[instructionFirst ? 0 : 1] : text)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .lineSpacing(2).fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct ReadingMark: View {
    let index: Int
    let motion: Bool

    var body: some View {
        HStack(spacing: 9) {
            ForEach(0..<3) { i in
                if i > 0 {
                    Capsule().fill(i <= index ? Color.honey : .white).frame(width: 17, height: 4)
                }
                Image(systemName: ["text.magnifyingglass", "pencil", "checkmark"][i])
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(i == index ? Color.white : .pine)
                    .frame(width: 37, height: 37)
                    .background(i == index ? Color.fern : Color.white, in: Circle())
                    .scaleEffect(index == i ? 1.08 : 0.88)
                    .animation(motion ? .spring(response: 0.28, dampingFraction: 0.72) : nil, value: index)
            }
        }.accessibilityHidden(true)
    }
}
