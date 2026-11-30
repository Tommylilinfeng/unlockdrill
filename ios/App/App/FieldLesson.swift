import SwiftUI

struct FieldLesson: View {
    enum Stage: Hashable { case question, feedback(Int), results, review(Int) }
    @ObservedObject var store: TrailStore
    @State private var entry: Entry
    @State private var stage: Stage
    @Environment(\.accessibilityReduceMotion) private var still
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
                    .accessibilityLabel(ended || reviewing ? "Close lesson" : "Save and exit")
                if stage == .results || reviewing {
                    Text(reviewing ? "Mistake review" : "Lesson results").font(.headline)
                    Spacer()
                } else {
                    ProgressView(value: Double(entry.picks.count), total: Double(max(1,items.count))).tint(.fern)
                        .accessibilityLabel("Questions answered")
                    Text("\(index + 1) of \(items.count)").font(.subheadline.monospacedDigit().weight(.semibold))
                }
            }.foregroundStyle(Color.pine).padding(.horizontal, 12)
            if items.count != entry.ids.count || items.isEmpty {
                Text("This lesson is unavailable. You can return to your trail.").padding()
                TrailAction(label: "Back to trail", action: close).padding()
                Spacer()
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Color.clear.frame(height: 1).id("top")
                            if stage == .results { results } else { question(items[index]) }
                        }.padding(.horizontal, 22).padding(.bottom, 12)
                    }.onChange(of: stage) { _ in
                        reader.scrollTo("top", anchor: .top)
                        headingFocused = true
                    }
                }
                footer.padding(.horizontal, 22).padding(.vertical, 8)
            }
        }.background(Color.white).foregroundStyle(Color.ink)
    }
    @ViewBuilder private func question(_ item: Item) -> some View {
        HStack(spacing: 10) {
            Guide(name: entry.subject.guide, size: 58).id(stage)
            Text(entry.subject.rawValue).font(.subheadline.weight(.semibold)).foregroundStyle(Color.pine)
            Spacer()
        }
        FieldTitle(text: item.topic).accessibilityFocused($headingFocused)
        Text(item.prompt)
            .font(.body).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
        if stage == .question {
            ForEach(item.choices) { choice in
                Button { answer(choice.key) } label: {
                    HStack(spacing: 13) {
                        Text(choice.key).font(.headline).foregroundStyle(Color.pine).frame(width: 33, height: 33)
                            .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 10))
                        Text(choice.text).font(.body.weight(.semibold)).multilineTextAlignment(.leading)
                        Spacer()
                    }.padding(.horizontal, 13).padding(.vertical, 9).frame(minHeight: 54)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.line, lineWidth: 1.5))
                        .shadow(color: Color.line, radius: 0, y: 2)
                }.buttonStyle(TrailPress())
            }
        } else if entry.picks.indices.contains(index) {
            let pick = entry.picks[index]
            let correct = pick == item.answer
            VStack(alignment: .leading, spacing: 9) {
                Label(reviewing ? "Answer review" : correct ? "Correct" : "Let’s look at that",
                      systemImage: correct ? "checkmark.circle.fill" : "lightbulb.fill")
                    .font(.title3.bold()).foregroundStyle(correct ? Color.pine : Color.brown)
                Text("Your answer · \(item.text(for: pick))").font(.headline)
                if !correct { Text("Correct answer · \(item.text(for: item.answer))").font(.headline).foregroundStyle(Color.pine) }
                Text(item.explanation).font(.body).fixedSize(horizontal: false, vertical: true)
            }.padding(17).frame(maxWidth: .infinity,alignment: .leading)
                .background(correct ? Color.mintPaper : Color.sand, in: RoundedRectangle(cornerRadius: 20))
                .transition(still ? .identity : .opacity)
        }
    }

    private func answer(_ pick: String) {
        guard stage == .question, entry.picks.count < items.count,
              items[index].choices.contains(where: { $0.key == pick }) else { return }
        let answeredIndex = index
        entry.picks.append(pick)
        if ended { store.finish(entry) } else { store.save(entry) }
        withAnimation(still ? nil : .easeOut(duration: 0.16)) { stage = .feedback(answeredIndex) }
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
            Button("Save and exit") { store.save(entry); close() }.frame(maxWidth: .infinity,minHeight: 48)
        case .feedback:
            TrailAction(label: ended ? "See results" : "Continue") { stage = ended ? .results : .question }
        case .review:
            TrailAction(label: "Back to results", icon: "arrow.uturn.backward") { stage = .results }
        case .results:
            TrailAction(label: "Done", icon: "checkmark", action: close)
        }
    }
}
