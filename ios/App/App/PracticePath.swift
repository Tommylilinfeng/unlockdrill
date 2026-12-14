import SwiftUI

struct TrailUnit: Identifiable {
    let id: Int
    let title, island, guide: String
    let color, edge: Color
    let stops: [TrailLesson]

    static func groups(_ lessons: [TrailLesson]) -> [TrailUnit] {
        var units: [TrailUnit] = []
        if lessons.first?.subject == .reading {
            for start in stride(from: 0, to: lessons.count, by: 3) {
                let stops = Array(lessons.dropFirst(start).prefix(3))
                units.append(TrailUnit(id: units.count + 1, title: "Reading & Writing",
                                       island: "PathReading", guide: "Finch",
                                       color: .lagoon, edge: .deepSea, stops: stops))
            }
        } else {
            func unit(_ id: Int, _ range: ClosedRange<Int>, _ title: String,
                      _ island: String, _ guide: String, _ color: Color, _ edge: Color) {
                let stops = lessons.filter { range.contains($0.number) && $0.isStory }
                if !stops.isEmpty {
                    units.append(TrailUnit(id: id, title: title, island: island, guide: guide,
                                           color: color, edge: edge, stops: stops))
                }
            }
            unit(1, 1...3, "Harbor helpers", "PathHarbor", "Pip", .clover, .evergreen)
            unit(2, 4...5, "Kite festival", "PathFair", "Finch", .lagoon, .deepSea)
            unit(3, 6...7, "Lantern night", "PathNight", "Dot",
                 Color(red: 0.47, green: 0.35, blue: 0.84), Color(red: 0.32, green: 0.22, blue: 0.67))
        }
        return units
    }

    func completed(_ book: Notebook) -> Int {
        stops.filter { book.lastResult($0) != nil }.count
    }
}

extension TrailLesson {
    var artwork: String {
        guard let story else {
            if subject == .math { return "PathMath" }
            switch number {
            case 1: return "PathQuill"
            case 2: return "PathJournal"
            default: return "PathBoat"
            }
        }
        switch story.number {
        case 1: return "PathBoat"
        case 2: return "MarketItem1"
        case 3: return "HarborProp3_1"
        case 4: return "HarborProp4_4"
        case 5: return "HarborProp5_1"
        case 6: return "HarborProp6_4"
        default: return "HarborProp7_3"
        }
    }
}

extension Color {
    static let clover = Color(red: 0.035, green: 0.53, blue: 0.347)
    static let evergreen = Color(red: 0.01, green: 0.41, blue: 0.27)
    static let lagoon = Color(red: 0.014, green: 0.466, blue: 0.73)
    static let deepSea = Color(red: 0.01, green: 0.32, blue: 0.55)
    static let sunshine = Color(red: 1, green: 0.75, blue: 0.10)
    static let honey = Color(red: 0.86, green: 0.48, blue: 0.016)
    static let seaFoam = Color(red: 0.86, green: 0.97, blue: 0.95)
}

enum TrailPanel: Identifiable {
    case guide(TrailUnit), notes(TrailUnit), lesson(TrailLesson), goal, index
    var id: String {
        switch self {
        case .guide(let unit): return "guide-\(unit.id)"
        case .notes(let unit): return "notes-\(unit.id)"
        case .lesson(let lesson): return lesson.id
        case .goal: return "goal"
        case .index: return "index"
        }
    }
}

struct PracticeTabs<Settings: View>: View {
    @ObservedObject var store: TrailStore
    @Binding var tab: Int
    let blocker: BlockStore?
    let blocking: (() -> Void)?
    let open: (LessonVisit) -> Void
    @ViewBuilder let settings: () -> Settings
    @State private var jump = 0
    @State private var showReturn = false
    private let tabs = [("Practice", "PathHouse"), ("Journal", "PathJournal"), ("Settings", "PathGear")]

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case 1: CourseJournal(store: store, open: open, practice: { tab = 0 })
                case 2: settings()
                default: PracticePath(jump: jump, showReturn: $showReturn, store: store, blocker: blocker, blocking: blocking, open: open)
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            Rectangle().fill(Color.line).frame(height: 2)
            HStack(spacing: 12) {
                ForEach(tabs.indices, id: \.self) { n in
                    let active = tab == n
                    let returning = n == 0 && active && showReturn
                    let shape = RoundedRectangle(cornerRadius: 17)
                    Button {
                        if tab != n { Haptics.tap(); tab = n }
                        else if n == 0 { jump += 1 }
                    } label: {
                        VStack(spacing: 2) {
                            Stamp(name: returning ? "PathStar" : tabs[n].1, size: 34)
                                .overlay(alignment: .bottomTrailing) {
                                    if returning {
                                        Image(systemName: "arrow.uturn.left.circle.fill")
                                            .font(.system(size: 17, weight: .bold)).foregroundStyle(Color.deepSea)
                                            .background(Color.white, in: Circle()).offset(x: 6)
                                            .accessibilityHidden(true)
                                    }
                                }
                            Text(returning ? "Up next" : tabs[n].0).font(.system(.caption, design: .rounded).weight(.heavy))
                                .foregroundStyle(active ? Color.pine : .quietInk)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 5)
                        .background(active ? Color.seaFoam : .clear, in: shape)
                        .overlay { if active { shape.strokeBorder(Color.clover.opacity(0.52), lineWidth: 2) } }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(TrailPress())
                    .accessibilityAddTraits(active ? .isSelected : [])
                    .accessibilityIdentifier("trail.tab.\(n)")
                    .accessibilityHint(returning ? "Returns to the recommended lesson" : "")
                }
            }.padding(.horizontal, 18).padding(.top, 8).padding(.bottom, 3)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }.background(Color.white).foregroundStyle(Color.ink).tint(.fern)
            .preferredColorScheme(.light)
    }
}

/// The marker and navigation never have to cover a lesson or a line of text.
private struct ActiveStopBounds: PreferenceKey {
    static let defaultValue: CGRect? = nil
    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        if let next = nextValue() { value = next }
    }
}

private struct PracticePath: View {
    let jump: Int
    @Binding var showReturn: Bool
    @ObservedObject var store: TrailStore
    let blocker: BlockStore?
    let blocking: (() -> Void)?
    let open: (LessonVisit) -> Void
    @State private var panel: TrailPanel?
    @State private var pending: LessonVisit?
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        let lessons = store.lessons(store.book.subject)
        let units = TrailUnit.groups(lessons)
        let course = units.flatMap(\.stops)
        let next = store.book.recommended(in: course)
        let count = units.reduce(0) { $0 + $1.completed(store.book) }
        VStack(spacing: 0) {
            stats(done: count, total: course.count)
            GeometryReader { viewport in
                ScrollViewReader { reader in
                    ScrollView {
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                            if course.isEmpty {
                                Text("This course couldn’t open. Choose the other subject or try again later.").padding()
                            } else if next == nil {
                                Label("Course complete · Pick a lesson to revisit", systemImage: "checkmark.seal.fill")
                                    .font(.headline).foregroundStyle(Color.pine).padding(12)
                            }
                            ForEach(units) { unit in
                                Section {
                                    UnitRoute(unit: unit, book: store.book, next: next?.id) { stop in
                                        Haptics.tap()
                                        if let stop {
                                            if stop.id == next?.id {
                                                open(LessonVisit(entry: store.pickUp(stop), reviewing: false))
                                            } else { panel = .lesson(stop) }
                                        } else { panel = .notes(unit) }
                                    }
                                    if units.count > 1 && unit.id == units.last?.id {
                                        finishLine(course).frame(minHeight: max(135, viewport.size.height - 520))
                                    }
                                } header: {
                                    banner(unit).id(unit.id)
                                }
                            }
                            ForEach(lessons.filter { $0.subject == .math && !$0.isStory }) { earlier in
                                Button("Resume earlier practice · \(earlier.title)") {
                                    open(LessonVisit(entry: store.pickUp(earlier), reviewing: false))
                                }.buttonStyle(ChunkyButtonStyle(prominent: false)).padding()
                            }
                            if let blocker, let blocking {
                                BlockCard(blocker: blocker, action: blocking).padding(18)
                            }
                        }.frame(maxWidth: 560).padding(.bottom, 12)
                    }.scrollIndicators(.hidden)
                        .coordinateSpace(name: "route")
                        .onPreferenceChange(ActiveStopBounds.self) { bounds in
                            let offscreen = bounds.map { $0.midY < 95 || $0.midY > viewport.size.height } ?? true
                            showReturn = next != nil && offscreen
                        }
                        .task(id: "\(next?.id ?? "")-\(jump)-\(type)") {
                            guard let next, let unit = units.first(where: { $0.stops.contains { $0.id == next.id } })
                            else {
                                if jump > 0, let first = units.first { reader.scrollTo(first.id, anchor: .top) }
                                return
                            }
                            await Task.yield()
                            guard !Task.isCancelled else { return }
                            if type >= .xxLarge && unit.stops.first?.id != next.id { reader.scrollTo(next.id, anchor: .center) }
                            else { reader.scrollTo(unit.id, anchor: .top) }
                        }
                }
            }.id(store.book.subject)
        }
        .sheet(item: $panel, onDismiss: {
            if let visit = pending { pending = nil; open(visit) }
        }) { panel in
            CourseGuide(store: store, panel: panel, units: units) { attempt in
                pending = attempt
                self.panel = nil
            }
        }
    }

    private func stats(done: Int, total: Int) -> some View {
        let math = store.book.subject == .math
        return HStack(spacing: 5) {
            Menu {
                Picker("Practice subject", selection: $store.book.subject) {
                    ForEach(Trail.allCases) { subject in Text(subject.rawValue).tag(subject) }
                }
            } label: {
                HStack(spacing: 5) {
                    Stamp(name: math ? "PathMath" : "PathQuill", size: 32)
                    Text(math ? "Math" : "R&W").foregroundStyle(Color.ink)
                    Image(systemName: "chevron.down").font(.caption.bold())
                }.frame(minHeight: 46)
            }.accessibilityLabel("Practice subject, \(store.book.subject.rawValue)")
                .accessibilityIdentifier("trail.subject")
            Spacer(minLength: 2)
            stat("PathFlame", store.practiceDays, store.book.days, Color(red: 0.79, green: 0.27, blue: 0.04)) {
                panel = .goal
            }.accessibilityLabel("This week, \(store.practiceDays) of \(store.book.days) practice days")
                .accessibilityIdentifier("trail.goal")
            Spacer(minLength: 2)
            stat("PathCrown", done, total, Color(red: 0.66, green: 0.40, blue: 0.01)) { panel = .index }
                .accessibilityLabel("Lesson index, \(done) of \(total) complete")
                .accessibilityIdentifier("trail.index")
            if let blocking {
                Spacer(minLength: 2)
                Button(action: blocking) {
                    Stamp(name: "PathShield", size: 32).frame(width: 44, height: 46)
                }.accessibilityLabel("App blocking, \(blocker?.status ?? "")").accessibilityIdentifier("trail.blocking")
            }
        }.font(.system(.headline, design: .rounded).weight(.heavy)).lineLimit(1).minimumScaleFactor(0.8)
            .buttonStyle(TrailPress()).dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.horizontal, 18).padding(.vertical, 3).frame(maxWidth: 560)
    }

    private func stat(_ icon: String, _ number: Int, _ total: Int, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Stamp(name: icon, size: 33)
                VStack(alignment: .leading, spacing: -1) {
                    Text("\(number)/\(total)").monospacedDigit().foregroundStyle(color)
                    Text(icon == "PathFlame" ? "DAYS" : "LESSONS")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(0.4).foregroundStyle(Color.quietInk)
                }.fixedSize()
            }.frame(minHeight: 46).contentShape(Rectangle())
        }
    }

    /// Let the last guidebook reach the top even on tall phones.
    private func finishLine(_ course: [TrailLesson]) -> some View {
        let complete = course.filter { store.book.lastResult($0) != nil }.count
        return Button { panel = .index } label: {
            VStack(spacing: 9) {
                HStack(spacing: 12) {
                    Capsule().fill(Color.line).frame(height: 2)
                    Image(systemName: "sparkles").foregroundStyle(Color.sunshine)
                    Stamp(name: "PathCrown", size: 55)
                    Image(systemName: "sparkles").foregroundStyle(Color.sunshine)
                    Capsule().fill(Color.line).frame(height: 2)
                }
                HStack(spacing: 6) {
                    ForEach(course) { lesson in
                        Capsule().fill(store.book.lastResult(lesson) == nil ? Color.line : .sunshine)
                            .frame(height: 10)
                    }
                }.frame(maxWidth: 218)
                HStack(spacing: 5) {
                    Text(complete == course.count ? "Course complete" : "\(complete) of \(course.count) lessons complete")
                    Image(systemName: "chevron.right").font(.caption.bold())
                }.font(.system(.subheadline, design: .rounded).weight(.heavy)).foregroundStyle(Color.pine)
            }.padding(.horizontal, 32).padding(.vertical, 10).contentShape(Rectangle())
        }.buttonStyle(TrailPress()).accessibilityElement(children: .ignore)
            .accessibilityLabel("\(complete) of \(course.count) lessons complete. Open lesson index")
            .accessibilityIdentifier("trail.finish")
    }

    private func banner(_ unit: TrailUnit) -> some View {
        let done = unit.completed(store.book)
        let shape = RoundedRectangle(cornerRadius: 20)
        return Button { panel = .guide(unit) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("UNIT \(unit.id)  •  \(done)/\(unit.stops.count) COMPLETE")
                        .font(.system(.caption, design: .rounded).weight(.heavy)).tracking(0.7)
                    Text(unit.title).font(.system(.title2, design: .rounded).weight(.heavy))
                }.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Capsule().fill(unit.edge.opacity(0.55)).frame(width: 2, height: 43)
                Stamp(name: "PathBook", size: 43)
            }.foregroundStyle(.white).padding(.vertical, 13).padding(.horizontal, 18)
                .background(unit.color, in: shape).background(shape.fill(unit.edge).offset(y: 5))
                .padding(.bottom, 5)
        }.buttonStyle(TrailPress()).padding(.horizontal, 15).padding(.vertical, 5)
            .background(Color.white).dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityLabel("Unit \(unit.id), \(unit.title), \(done) of \(unit.stops.count) complete. Open guidebook")
            .accessibilityIdentifier("trail.guide.\(unit.id)")
    }
}

private struct UnitRoute: View {
    let unit: TrailUnit
    let book: Notebook
    let next: String?
    let select: (TrailLesson?) -> Void
    @Environment(\.dynamicTypeSize) private var type
    @Environment(\.accessibilityReduceMotion) private var still

    private var reversed: Bool { unit.id.isMultiple(of: 2) }
    private var active: Bool { unit.stops.contains { $0.id == next } }
    private var pitch: CGFloat { type >= .xLarge ? 148 : 120 }
    private var activeIndex: Int? { unit.stops.firstIndex { $0.id == next } }
    private var headroom: CGFloat { activeIndex == 0 ? 47 : 0 }
    private var extra: CGFloat { active && activeIndex != 0 ? 52 : 0 }

    var body: some View {
        if type >= .xxLarge {
            VStack(spacing: 24) {
                Island(unit: unit, animated: false).frame(width: 156, height: 156)
                ForEach(unit.stops) { lesson in
                    stop(lesson, stacked: true).id(lesson.id)
                }
                notes
            }.padding(16)
        } else {
            GeometryReader { geo in
                let width = geo.size.width
                let size = min(width * 0.465, unit.stops.count == 2 ? 182 : 204)
                let points = locations(width)
                let chest = points[unit.stops.count]
                ZStack(alignment: .topLeading) {
                    marks(points, width: width)
                    Island(unit: unit, animated: active && !still)
                        .frame(width: size, height: size)
                        .position(x: width * (reversed ? 0.26 : 0.74), y: (unit.stops.count == 2 ? 100 : 88) + pitch + headroom + extra * 0.56)
                    ForEach(Array(unit.stops.enumerated()), id: \.element.id) { i, lesson in
                        stop(lesson, stacked: false)
                            .position(points[i])
                    }
                    notes.position(chest)
                    if unit.stops.count > 2 {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: "bird.fill").resizable().scaledToFit()
                                .foregroundStyle(Color.lagoon.opacity(0.24))
                                .frame(width: [12, 18, 11][i])
                                .rotationEffect(.degrees(i == 0 ? -12 : 10))
                                .position(x: width * (0.74 + CGFloat(i) * 0.06), y: chest.y - [72, 86, 81][i])
                                .allowsHitTesting(false).accessibilityHidden(true)
                        }
                    }
                }
            }.frame(height: (unit.stops.count == 2 ? 205 : 164) + headroom + extra + pitch * CGFloat(unit.stops.count))
        }
    }

    private func locations(_ width: CGFloat) -> [CGPoint] {
        let nodes: [CGFloat] = [0.50, 0.24, 0.31]
        return (0...unit.stops.count).map { i in
            let x: CGFloat = i == unit.stops.count ? (i == 2 ? 0.475 : 0.56) : nodes[i]
            let y = 73 + headroom + CGFloat(i) * pitch + (i >= (activeIndex ?? 0) ? extra : 0)
            let clearance: CGFloat = unit.stops.count == 2 && i == 2 ? 44 : 0
            return CGPoint(x: width * (reversed ? 1 - x : x), y: y + clearance)
        }
    }

    private func marks(_ points: [CGPoint], width: CGFloat) -> some View {
        ZStack {
            Canvas { context, _ in
                for i in 1..<points.count {
                    let from = points[i - 1], to = points[i]
                    let bend: CGFloat = (reversed ? 1 : -1) * min(77, width * 0.195)
                    let isDone = book.lastResult(unit.stops[i-1]) != nil
                    var path = Path()
                    path.move(to: from)
                    path.addCurve(to: to,
                                  control1: CGPoint(x: from.x + bend, y: from.y + 32),
                                  control2: CGPoint(x: to.x + bend * 0.3, y: to.y - 37))
                    context.stroke(path, with: .color(isDone ? .sunshine.opacity(0.48) : unit.color.opacity(0.19)),
                                   style: StrokeStyle(lineWidth: 9, lineCap: .round, dash: [1, 17]))
                }
            }
            let x = width * (reversed ? 0.88 : 0.12)
            let prop = unit.island == "PathReading" ? "PathQuill" :
                unit.id == 1 ? "PathBoat" : unit.id == 2 ? "HarborProp5_4" : "HarborProp7_3"
            TimelineView(.animation(minimumInterval: 1.0 / 20, paused: still || !active)) { tick in
                let wave = still || !active ? 0 : sin(tick.date.timeIntervalSinceReferenceDate * 2)
                Stamp(name: prop, size: 37)
                    .rotationEffect(.degrees(-8 + wave * 4)).offset(x: wave * 3, y: wave * 2)
            }.position(x: x, y: 75)
            ForEach(0..<2, id: \.self) { j in
                HStack(spacing: 4) {
                    Capsule().frame(width: j == 0 ? 26 : 15)
                    Capsule().frame(width: 6)
                }.frame(height: 4).foregroundStyle(Color.lagoon.opacity(0.18))
                 .position(x: x + CGFloat(j) * 11, y: CGFloat(99 + j * 8))
            }
            ForEach(0..<3, id: \.self) { i in
                Image(systemName: "sparkle").font(.system(size: i == 0 ? 19 : 12, weight: .bold))
                    .foregroundStyle(i == 2 ? unit.color.opacity(0.30) : Color.sunshine)
                    .position(x: (i == 1) != reversed ? width * 0.11 : width * 0.86, y: [95, 131, (points.last?.y ?? 21) - 21][i])
            }
        }.allowsHitTesting(false).accessibilityHidden(true)
    }

    private func stop(_ lesson: TrailLesson, stacked: Bool) -> some View {
        let count = book.resume(lesson)?.picks.count ?? 0
        let done = book.lastResult(lesson) != nil
        let current = next == lesson.id
        let status = count > 0 ? "Resume" : done ? "Completed" : "Start"
        let label = lesson.subject == .math ? lesson.title :
            (lesson.number == 1 ? "Word meaning" : lesson.number == 2 ? "Sentences" : "Agreement")
        return Button { select(lesson) } label: {
            VStack(spacing: 6) {
                if stacked && current {
                    Text(status.uppercased()).font(.headline.bold()).foregroundStyle(unit.edge)
                }
                ZStack {
                    if current || count > 0 {
                        Ellipse().stroke(Color.line, lineWidth: 7)
                        if count > 0 {
                            Ellipse().trim(from: 0, to: CGFloat(count) / CGFloat(lesson.items.count))
                                .stroke(Color.sunshine, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                .rotationEffect(.degrees(-90)).frame(width: 87, height: 97)
                        }
                    }
                    ZStack {
                        let tint = done && count == 0 ? Color.sunshine : current ? unit.color : unit.color.opacity(0.115)
                        let lip = done && count == 0 ? Color.honey : current ? unit.edge : unit.color.opacity(0.30)
                        Ellipse().fill(lip).offset(y: 8)
                        Ellipse().fill(.white)
                        Ellipse().fill(tint)
                        Ellipse().trim(from: 0.60, to: 0.76).stroke(Color.white.opacity(0.44),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)).padding(6)
                        if done && count == 0 {
                            Image(systemName: "checkmark").font(.system(size: 33, weight: .black, design: .rounded))
                                .foregroundStyle(.white).shadow(color: .honey, radius: 0, y: 2)
                        } else {
                            Stamp(name: current ? "PathStar" : lesson.artwork, size: lesson.number == 3 ? 55 : 48)
                        }
                    }.frame(width: 78, height: 63).offset(y: -4)
                }
                .frame(width: 97, height: 87)
                .overlay(alignment: .top) {
                    if current && !stacked {
                        Text(status.uppercased()).tracking(0.7).font(.system(.headline, design: .rounded).weight(.black))
                            .fixedSize().foregroundStyle(unit.edge).padding(.horizontal, 18).padding(.vertical, 8)
                            .background(.white, in: RoundedRectangle(cornerRadius: 15))
                            .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(Color.line, lineWidth: 2))
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(.white).frame(width: 12, height: 12)
                                    .overlay(alignment: .trailing) { Color.line.frame(width: 2) }
                                    .overlay(alignment: .bottom) { Color.line.frame(height: 2) }
                                    .rotationEffect(.degrees(45)).offset(y: 6)
                            }
                            .shadow(color: Color.ink.opacity(0.13), radius: 2, y: 3)
                            .offset(y: -48)
                    }
                }
                Text(stacked ? lesson.title : label)
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(current ? unit.edge : .quietInk)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4).background(.white, in: Capsule())
            }.frame(width: stacked ? nil : 151)
                .padding(.top, current && !stacked ? 48 : 0)
                .contentShape(Rectangle())
                .offset(y: current && !stacked ? -24 : 0)
        }.buttonStyle(TrailPress())
            .background {
                if current {
                    GeometryReader { node in
                        Color.clear.preference(key: ActiveStopBounds.self, value: node.frame(in: .named("route")))
                    }
                }
            }
            .accessibilityLabel("Lesson \(lesson.number), \(lesson.title). \(status)" +
                                (count > 0 ? ", \(count) of \(lesson.items.count) answered" : ""))
            .accessibilityHint(current ? "Opens the lesson" : "Opens the lesson details")
            .accessibilityIdentifier((lesson.subject == .math ? "story" : "reading") + ".start.\(lesson.number)")
    }

    private var notes: some View {
        Button { select(nil) } label: {
            VStack(spacing: 0) {
                Stamp(name: "PathChest", size: 86)
                Text("Field notes").font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(Trail.math.tint).background(.white)
            }.contentShape(Rectangle())
        }.buttonStyle(TrailPress()).accessibilityLabel("Unit \(unit.id) field notes")
            .accessibilityIdentifier("trail.notes.\(unit.id)")
    }
}

struct Island: View {
    let unit: TrailUnit
    let animated: Bool
    var body: some View {
        GeometryReader { geo in
            let w = min(geo.size.width, geo.size.height)
            Image(unit.island).resizable().scaledToFit()
                .overlay {
                    TimelineView(.animation(minimumInterval: 1.0 / 24, paused: !animated)) { frame in
                        let t = animated ? frame.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 120) : 0
                        StoryActor(name: unit.guide, pose: animated && t.truncatingRemainder(dividingBy: 6) < 2.5 ? .cheering : .pointing,
                                   time: t, facingRight: unit.id.isMultiple(of: 2))
                            .frame(width: w * 0.58, height: w * 0.58)
                            .offset(x: -w * 0.055, y: w * 0.015)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
        }.accessibilityHidden(true).allowsHitTesting(false)
    }
}
