import SwiftUI

struct CourseGuide: View {
    @ObservedObject var store: TrailStore
    let panel: TrailPanel
    let units: [TrailUnit]
    let open: (LessonVisit) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch panel {
                    case .index:
                        FieldTitle(text: store.book.subject.rawValue)
                        ForEach(units) { section($0) }
                    case .guide(let unit):
                        Island(unit: unit, animated: !still).frame(height: 155)
                        section(unit, detailed: true)
                        NavigationLink {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 16) { notes(unit) }.padding(20)
                            }
                        } label: {
                            HStack {
                                Stamp(name: "PathChest", size: 52)
                                Text("Open field notes").font(.system(.headline, design: .rounded).weight(.heavy))
                                Spacer()
                                Image(systemName: "chevron.right").font(.headline.bold())
                            }.padding(.horizontal, 14).padding(.vertical, 5)
                                .background(Color.sand, in: RoundedRectangle(cornerRadius: 17))
                        }.buttonStyle(TrailPress()).accessibilityIdentifier("trail.examples")
                    case .notes(let unit):
                        notes(unit)
                    case .lesson(let lesson): detail(lesson)
                    case .goal:
                        Stamp(name: "PathFlame", size: 75)
                        FieldTitle(text: "Weekly goal")
                        Text("\(store.practiceDays) of \(store.book.days) practice days this week").font(.headline)
                        LessonMeter(value: store.practiceDays, total: store.book.days, tint: .sunshine)
                        WeekStrip(entries: store.book.finished)
                        Text("Finish a lesson to mark a day. Each day counts once, even if you practice more.")
                        ForEach([2, 3, 5], id: \.self) { n in
                            Button { store.book.days = n } label: {
                                HStack {
                                    Text("\(n) days")
                                    Spacer()
                                    if store.book.days == n { Image(systemName: "checkmark.circle.fill") }
                                }
                            }.buttonStyle(ChunkyButtonStyle(prominent: store.book.days == n))
                                .accessibilityAddTraits(store.book.days == n ? .isSelected : [])
                        }
                    }
                }.padding(20).frame(maxWidth: 540, alignment: .leading)
            }.navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }.accessibilityIdentifier("trail.done")
                    }
                }
                .navigationDestination(for: String.self) { id in
                    if let stop = units.flatMap(\.stops).first(where: { $0.id == id }) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 18) { detail(stop) }
                                .padding(20).frame(maxWidth: 540, alignment: .leading)
                        }
                    }
                }
        }.presentationDragIndicator(.visible).tint(.fern).foregroundStyle(Color.ink)
    }

    @ViewBuilder private func notes(_ unit: TrailUnit) -> some View {
        Label("Unit \(unit.id)  ·  \(unit.title)", systemImage: "book.fill").font(.headline).foregroundStyle(unit.edge)
        FieldTitle(text: "Field notes")
        ForEach(unit.stops) { stop in
            if let chapter = stop.story?.chapters.first, let first = chapter.steps.first {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Stamp(name: stop.artwork, size: 48)
                        Text(chapter.skill).font(.system(.title3, design: .rounded).weight(.heavy))
                    }
                    Text(first.line)
                    DisclosureGroup("Show the steps") {
                        ForEach(chapter.steps.indices, id: \.self) { i in
                            let step = chapter.steps[i]
                            VStack(alignment: .leading, spacing: 5) {
                                Text(step.example).font(.system(.headline, design: .rounded).weight(.heavy))
                                Text(step.note)
                            }.padding(.top, 8).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }.font(.body.weight(.medium)).tint(.pine)
                }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(unit.color.opacity(0.09), in: RoundedRectangle(cornerRadius: 19))
            } else {
                Text(stop.title).font(.headline)
                ForEach(stop.items) { item in
                    DisclosureGroup(item.topic) {
                        Text(item.prompt).padding(.vertical, 8)
                        Text(item.explanation).foregroundStyle(Color.pine)
                    }
                }
            }
        }
    }

    private func section(_ unit: TrailUnit, detailed: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("UNIT \(unit.id)").font(.system(.caption, design: .rounded).weight(.black))
                .tracking(1.1).foregroundStyle(unit.edge)
            Text(unit.title).font(.system(.title, design: .rounded).weight(.heavy)).accessibilityAddTraits(.isHeader)
            let next = store.book.recommended(in: units.flatMap(\.stops))
            ForEach(unit.stops) { stop in
                NavigationLink(value: stop.id) {
                    HStack(spacing: 12) {
                        if !type.isAccessibilitySize { Stamp(name: stop.artwork, size: 49) }
                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(stop.number). \(stop.title)").font(.system(.headline, design: .rounded).weight(.heavy))
                            if detailed {
                                Text(stop.story?.chapters.map(\.skill).joined(separator: " · ") ??
                                     stop.items.map(\.topic).joined(separator: " · "))
                                    .font(.subheadline.weight(.medium)).foregroundStyle(Color.quietInk)
                            }
                            if let partial = store.book.resume(stop) {
                                Text("Resume · \(partial.picks.count)/\(stop.items.count) answered")
                                    .font(.subheadline.bold()).foregroundStyle(unit.edge)
                            } else if stop.id == next?.id {
                                Label("Up next", systemImage: "star.fill")
                                    .font(.subheadline.bold()).foregroundStyle(unit.edge)
                            } else if let result = store.book.lastResult(stop) {
                                Label("\(store.score(result))/\(result.ids.count) correct", systemImage: "checkmark.seal.fill")
                                    .font(.subheadline.bold()).foregroundStyle(Color.pine)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right").font(.headline.bold()).foregroundStyle(unit.edge)
                    }.padding(14).background(unit.color.opacity(0.085), in: RoundedRectangle(cornerRadius: 17))
                }.buttonStyle(TrailPress()).accessibilityIdentifier("trail.pick.\(stop.number)")
            }
        }
    }

    private func detail(_ lesson: TrailLesson) -> some View {
        let progress = store.book.resume(lesson)?.picks.count ?? 0
        let previous = store.book.lastResult(lesson)
        return VStack(alignment: .leading, spacing: 14) {
            if let story = lesson.story { HarborCover(lesson: story) }
            Label("Lesson \(lesson.number)  ·  \(lesson.items.count) \(lesson.items.count == 1 ? "question" : "questions")", systemImage: "flag.fill")
                .font(.headline).foregroundStyle(Color.fern)
            FieldTitle(text: lesson.title)
            if let story = lesson.story { Text(story.blurb).font(.body.weight(.medium)) }
            if progress > 0 {
                LessonMeter(value: progress, total: lesson.items.count)
                Text("\(progress) of \(lesson.items.count) answered").font(.subheadline.bold())
            }
            Button(progress > 0 ? "Resume lesson" : previous == nil ? "Start lesson" : "Practice again") {
                open(LessonVisit(entry: store.pickUp(lesson), reviewing: false))
            }.buttonStyle(ChunkyButtonStyle()).accessibilityIdentifier("trail.play")
            if let previous {
                Button("Review last result · \(store.score(previous))/\(previous.ids.count)") {
                    open(LessonVisit(entry: previous, reviewing: true))
                }.buttonStyle(ChunkyButtonStyle(prominent: false)).accessibilityIdentifier("trail.review")
            }
            let skills = lesson.story?.chapters.map(\.skill) ?? lesson.items.map(\.topic)
            Text(previous == nil ? "What you’ll practice" : "Last attempt")
                .font(.system(.headline, design: .rounded).weight(.heavy)).padding(.top, 4)
            ForEach(skills.indices, id: \.self) { i in
                HStack(spacing: 11) {
                    Text("\(i + 1)").font(.system(.subheadline, design: .rounded).weight(.heavy))
                        .frame(minWidth: 30, minHeight: 30).background(Color.seaFoam, in: Circle())
                    Text(skills[i]).font(.system(.body, design: .rounded).weight(.semibold))
                    if let previous {
                        let indices = lesson.items.indices.filter { (lesson.story?.chapter(at: $0) ?? $0) == i }
                        let total = indices.filter { lesson.items[$0].answer == previous.picks[$0] }.count
                        Spacer(minLength: 0)
                        Text("\(total)/\(indices.count)").bold().fixedSize().foregroundStyle(Color.pine)
                    }
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CourseJournal: View {
    @ObservedObject var store: TrailStore
    let open: (LessonVisit) -> Void
    let practice: () -> Void
    @State private var goal = false
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                FieldTitle(text: "Field journal")
                Button { goal = true } label: {
                    VStack(spacing: 14) {
                        HStack(spacing: 15) {
                            Stamp(name: "PathFlame", size: 54)
                            VStack(alignment: .leading, spacing: 7) {
                                Text("This week").font(.system(.title3, design: .rounded).weight(.heavy))
                                Text("\(store.practiceDays) of \(store.book.days) practice days").font(.subheadline.bold())
                                LessonMeter(value: store.practiceDays, total: store.book.days, tint: .sunshine)
                            }
                            Image(systemName: "chevron.right").font(.headline.bold())
                        }
                        WeekStrip(entries: store.book.finished)
                    }.padding().background(Color.sand, in: RoundedRectangle(cornerRadius: 21))
                }.buttonStyle(TrailPress()).accessibilityHint("Edit weekly goal")
                    .sheet(isPresented: $goal) { CourseGuide(store: store, panel: .goal, units: [], open: open) }
                Text("Completed lessons").font(.system(.title2, design: .rounded).weight(.heavy))
                if store.book.finished.isEmpty {
                    Stamp(name: "PathJournal", size: 90).frame(maxWidth: .infinity)
                    Text("Finish a lesson to see your answers and revisit missed questions here.")
                        .foregroundStyle(Color.quietInk).multilineTextAlignment(.center)
                    Button("Go to practice", action: practice).buttonStyle(ChunkyButtonStyle())
                }
                let lessons = store.lessons(.math) + store.lessons(.reading)
                ForEach(store.book.finished) { entry in
                    Button { open(LessonVisit(entry: entry, reviewing: true)) } label: {
                        HStack(spacing: 12) {
                            let lesson = lessons.first { $0.subject == entry.subject && $0.items.map(\.id) == entry.ids }
                            Stamp(name: lesson?.artwork ?? entry.subject.badge, size: 46)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lesson?.title ?? store.entries(entry).first?.topic ?? entry.subject.rawValue)
                                    .font(.system(.headline, design: .rounded).weight(.heavy))
                                Text("\(store.score(entry)) of \(entry.ids.count) correct").font(.subheadline).foregroundStyle(Color.quietInk)
                                if let date = entry.date {
                                    Text(date, style: .date).font(.caption).foregroundStyle(Color.quietInk)
                                }
                            }
                            Spacer(); Image(systemName: "chevron.right").font(.footnote.bold())
                        }.padding(12).background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(TrailPress()).accessibilityIdentifier("trail.entry")
                }
                if !store.book.oldScores.isEmpty {
                    Text("Earlier scores").font(.headline)
                    ForEach(Trail.allCases) { trail in
                        if let score = store.book.oldScores[trail.rawValue] { Text("\(trail.rawValue) · \(score)").font(.subheadline).foregroundStyle(Color.quietInk) }
                    }
                }
            }.padding(22).frame(maxWidth: 560, alignment: .leading)
        }
    }
}

private struct WeekStrip: View {
    let entries: [Entry]
    var body: some View {
        let calendar = Calendar.autoupdatingCurrent
        let today = Date()
        let days = Set(entries.compactMap(\.date).map { calendar.startOfDay(for: $0) })
        if let week = calendar.dateInterval(of: .weekOfYear, for: today) {
            HStack(spacing: 3) {
                ForEach(0..<7, id: \.self) { offset in
                    if let date = calendar.date(byAdding: .day, value: offset, to: week.start) {
                        let done = days.contains(calendar.startOfDay(for: date))
                        let current = calendar.isDate(date, inSameDayAs: today)
                        VStack(spacing: 5) {
                            Text(date.formatted(.dateTime.weekday(.narrow)))
                                .font(.system(.caption, design: .rounded).weight(.heavy))
                            ZStack {
                                Circle().fill(done ? Color.clover : .white)
                                Circle().strokeBorder(current ? Color.pine : .line, lineWidth: current ? 2.5 : 1.5)
                                if done {
                                    Image(systemName: "checkmark").font(.system(size: 14, weight: .black)).foregroundStyle(.white)
                                }
                            }.frame(width: 28, height: 28)
                        }.frame(maxWidth: .infinity)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(date.formatted(.dateTime.weekday(.wide)) + (done ? ", practiced" : ", no lesson yet"))
                    }
                }
            }
        }
    }
}
