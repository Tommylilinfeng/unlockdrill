import SwiftUI

struct FieldLesson: View {
    enum Stage: Hashable { case question, feedback(Int), results, review(Int) }
    @ObservedObject var store: TrailStore
    @State private var entry: Entry
    @State private var stage: Stage
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.dynamicTypeSize) private var type
    @AccessibilityFocusState private var headingFocused: Bool
    let close: () -> Void
    init(store: TrailStore, visit: LessonVisit, close: @escaping () -> Void) {
        self.store = store
        _entry = State(initialValue: visit.entry)
        _stage = State(initialValue: visit.reviewing ? .results : .question)
        self.close = close
    }
    private var items: [Item] { store.entries(entry) }
    private var ended: Bool { entry.picks.count == items.count }
    private var index: Int {
        switch stage { case .feedback(let n), .review(let n): return n
        default: return min(entry.picks.count, max(0,items.count-1)) }
    }
    private var reviewing: Bool { if case .review = stage { return true }; return false }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    if stage != .results && !reviewing && !ended { store.save(entry) }
                    close()
                } label: { Image(systemName: "xmark").font(.headline).frame(width: 48,height: 48) }
                    .accessibilityLabel(ended || reviewing ? "Close lesson" : "Save and exit").accessibilityIdentifier("reading.exit")
                if stage == .results || reviewing {
                    Text(reviewing ? "Mistake review" : "Lesson results").font(.headline)
                    Spacer()
                } else {
                    LessonMeter(value: entry.picks.count, total: items.count)
                        .accessibilityLabel("Questions answered")
                    Text("\(index + 1)/\(items.count)").font(.system(.headline, design: .rounded).weight(.heavy))
                }
            }.foregroundStyle(Color.pine).padding(.horizontal, 12)
            if items.count != entry.ids.count || items.isEmpty {
                Text("This lesson is unavailable. You can return to your trail.").padding()
                TrailAction(label: "Back to trail", action: close).padding()
                Spacer()
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 11) {
                            Color.clear.frame(height: 1).id("top")
                            if stage == .results { results } else { question(items[index]) }
                        }.padding(.horizontal, 22).padding(.bottom, 12)
                    }.onChange(of: stage) { _ in
                        reader.scrollTo("top", anchor: .top)
                        headingFocused = true
                    }
                }
                if stage != .question { footer.padding(.horizontal, 22).padding(.vertical, 8) }
            }
        }.background(Color.white).foregroundStyle(Color.ink)
    }
    @ViewBuilder private func question(_ item: Item) -> some View {
        HStack(spacing: 12) {
            if !type.isAccessibilitySize { Guide(name: entry.subject.guide, size: 54).id(stage) }
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.subject.rawValue).font(.system(.subheadline, design: .rounded).bold()).foregroundStyle(Color.pine)
                Text(item.topic).font(.system(.title2, design: .rounded).weight(.heavy)).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($headingFocused)
            }
        }
        Text(item.prompt).font(.system(.body, design: .rounded).weight(.medium))
            .lineSpacing(3).fixedSize(horizontal: false, vertical: true).padding(.vertical, 4)
        if stage == .question {
            ForEach(item.choices) { choice in ChoiceRow(choice: choice) { answer(choice.key) }.accessibilityIdentifier("reading.choice.\(choice.key)") }
        } else if entry.picks.indices.contains(index) {
            AnswerPanel(item: item, pick: entry.picks[index], reviewing: reviewing)
                .transition(still ? .identity : .opacity)
        }
    }

    private func answer(_ pick: String) {
        guard stage == .question, entry.picks.count < items.count,
              items[index].choices.contains(where: { $0.key == pick }) else { return }
        let answeredIndex = index
        entry.picks.append(pick)
        if ended { store.finish(entry) } else { store.save(entry) }
        stage = .feedback(answeredIndex)
        UIAccessibility.post(notification: .announcement, argument: pick == items[answeredIndex].answer ? "Correct" : "Let’s look at that")
    }

    @ViewBuilder private var results: some View {
        HStack { Spacer(); Guide(name: "Pip", size: 104); Spacer() }
        FieldTitle(text: "Lesson complete").accessibilityFocused($headingFocused)
        HStack {
            Stamp(name: entry.subject.badge, size: 54)
            VStack(alignment: .leading) {
                Text("\(store.score(entry)) of \(items.count) correct").font(.system(.title2, design: .rounded).bold())
                Text(entry.subject.rawValue).font(.subheadline).foregroundStyle(Color.quietInk)
            }
        }.padding().frame(maxWidth: .infinity,alignment: .leading).background(entry.subject.wash,in: RoundedRectangle(cornerRadius: 20))
        Text("By skill").font(.headline)
        ForEach(items.indices.filter { i in !items.prefix(i).contains { $0.topic == items[i].topic } }, id: \.self) { i in
            let group = items.indices.filter { items[$0].topic == items[i].topic }
            HStack {
                Text(items[i].topic)
                Spacer()
                Text("\(group.filter { entry.picks.indices.contains($0) && entry.picks[$0] == items[$0].answer }.count) of \(group.count)").fontWeight(.semibold)
            }
            Divider()
        }
        ForEach(items.indices.filter { entry.picks.indices.contains($0) && entry.picks[$0] != items[$0].answer }, id: \.self) { i in
            Button { stage = .review(i) } label: {
                HStack { Image(systemName: "arrow.uturn.backward.circle"); Text("Review \(items[i].topic)"); Spacer(); Image(systemName: "chevron.right") }
                    .padding(14).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 16))
            }.buttonStyle(.plain).foregroundStyle(Color.pine)
        }
    }

    @ViewBuilder private var footer: some View {
        switch stage {
        case .question:
            EmptyView()
        case .feedback:
            Button(ended ? "See results" : "Continue") { stage = ended ? .results : .question }.buttonStyle(ChunkyButtonStyle())
        case .review:
            Button("Back to results") { stage = .results }.buttonStyle(ChunkyButtonStyle())
        case .results:
            Button("Done", action: close).buttonStyle(ChunkyButtonStyle())
        }
    }
}
