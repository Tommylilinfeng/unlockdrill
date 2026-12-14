import SwiftUI

/// Lighthouse coordinates follow the 2:1 postcard. Later episodes have a taller exploration view.
struct StoryScene: View {
    enum Beat: Equatable {
        case cover, arrive, teach(Int), question(Int), right, rethink, home
    }
    let chapter: Int
    let beat: Beat
    var lesson: HarborLesson = .lighthouse
    var paused = false
    var speaking = false
    var index = 0
    var activeSpeaker: String? = nil
    var target: String? = nil
    var interact: (() -> Void)? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    private var still: Bool { paused || reduceMotion }
    private var story: StoryChapter { lesson.chapters[chapter] }

    private var finchFacesDot: Bool {
        // Keep Finch turned toward the other person for both halves of the dialogue.
        let stop: Int
        if case .teach = beat { stop = story.start } else { stop = index }
        guard lesson.exchanges.indices.contains(stop) else { return true }
        let pair = lesson.exchanges[stop]
        if pair.first == "Finch" || pair.second == "Finch" {
            return pair.partner(of: "Finch") == "Dot"
        }
        return activeSpeaker != "Pip"
    }

    var body: some View {
        if lesson.isReading || lesson.number >= 3 {
            HarborStage(art: story.art, lesson: lesson, index: index, beat: beat,
                        still: still, speaker: activeSpeaker, target: target, interact: interact,
                        finchFacesDot: finchFacesDot)
        } else {
            lighthouse
        }
    }

    private var lighthouse: some View {
        Image(story.art).resizable().aspectRatio(2, contentMode: .fit)
            .overlay {
                GeometryReader { box in
                    TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still)) { frame in
                        let t = still ? 0 : max(0, frame.date.timeIntervalSince(start))
                        ZStack {
                            StoryWater(chapter: chapter, lit: beat == .home, time: t)
                            let friends = ["Pip", "Finch", "Dot"].filter { $0 != story.speaker }
                            actor(friends[0], side: -1, size: box.size, elapsed: t)
                            actor(friends[1], side: 1, size: box.size, elapsed: t)
                            actor(story.speaker, side: 0, size: box.size, elapsed: t)
                            if !still && (beat == .right || beat == .home) && t < 1.25 {
                                StarShower(time: t)
                            }
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .accessibilityHidden(true)
            .onAppear { start = Date() }
            .onChange(of: beat) { _ in start = Date() }
            .onChange(of: chapter) { _ in start = Date() }
    }

    private func actor(_ name: String, side: Int, size: CGSize, elapsed t: Double) -> some View {
        let lead = side == 0
        let scale = size.height * (lead ? 0.68 : 0.50)
        let delay = lead ? 0.0 : (side < 0 ? 0.17 : 0.04)
        let progress = min(1, max(0, (t - delay) / 1.26))
        let walk = beat == .arrive && !still ? 1 - progress * progress * (3 - 2 * progress) : 0
        let direction = side == 1 ? -1.0 : 1.0
        let distance = scale * (lead ? 0.88 : 1.32)
        let x = size.width * (0.48 + Double(side) * 0.266) - direction * distance * walk
        let y = size.height * (lead ? 0.955 : 0.90)
        let pose: StoryPose
        if walk > 0 { pose = .walking }
        else if speaking && lead { pose = .talking }
        else if beat == .right || beat == .home { pose = t < 1.26 || still ? .cheering : .idle }
        else if !lead { pose = .idle }
        else {
            switch beat {
            case .arrive, .cover: pose = t < 4 ? .talking : .idle
            case .teach: pose = t < 3.5 ? .pointing : .idle
            case .rethink: pose = .thinking
            case .question: pose = t < 1.8 ? .talking : .idle
            default: pose = .idle
            }
        }
        return ZStack {
            Ellipse().fill(.black.opacity(0.22))
                .frame(width: scale * 0.63, height: scale * 0.09)
                .position(x: x, y: y + 1)
            StoryActor(name: name, pose: pose, time: still ? 0 : t + delay, facingRight: side <= 0,
                       walkDistance: (lead ? 0.88 : 1.32) * (1 - walk))
                .frame(width: scale, height: scale)
                .position(x: x, y: y - scale * 0.41)
        }
    }
}

private struct StoryWater: View {
    let chapter: Int
    let lit: Bool
    let time: Double

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 480, y: size.height / 240)
            if lit {
                let lamp = CGPoint(x: 376, y: 55)
                let reach = 90 + 64 * sin(time * 0.95)
                var beam = Path()
                beam.move(to: lamp)
                beam.addLine(to: CGPoint(x: -10, y: reach - 48))
                beam.addLine(to: CGPoint(x: -10, y: reach + 45))
                beam.closeSubpath()
                context.fill(beam, with: .linearGradient(Gradient(colors: [.yellow.opacity(0.04), .yellow.opacity(0.86)]),
                                                        startPoint: .zero, endPoint: lamp))
                context.fill(Path(ellipseIn: CGRect(x: 314, y: -7, width: 124, height: 124)),
                             with: .radialGradient(Gradient(colors: [.white, .yellow, .orange.opacity(0)]),
                                                   center: lamp, startRadius: 3, endRadius: 60))
                context.fill(Path(ellipseIn: CGRect(x: 365, y: 44, width: 22, height: 22)), with: .color(.white))
                ferry(in: &context)
            }
            for i in 0..<16 {
                let n = Double(i)
                let x = 30 + (n * 121).truncatingRemainder(dividingBy: 410)
                let pulse = 0.48 + 0.33 * sin(time * 2.5 + n * 1.37)
                if chapter == 0 {
                    let y = 145 + (n * 23).truncatingRemainder(dividingBy: 42)
                    context.fill(Path(roundedRect: CGRect(x: x + 5 * sin(time * 2 + n), y: y, width: 4 + 11 * pulse, height: 1.6),
                                      cornerRadius: 1), with: .color(.white.opacity(pulse)))
                } else {
                    let y = 19 + (n * 97).truncatingRemainder(dividingBy: 165)
                    context.fill(Path(ellipseIn: CGRect(x: x + 7 * cos(time + n), y: y + 8 * sin(time + n), width: 3, height: 3)),
                                 with: .color(.yellow.opacity(pulse)))
                }
            }
        }
    }

    private func ferry(in context: inout GraphicsContext) {
        var boat = context
        boat.translateBy(x: 12 + 35 * (1 - exp(-time / 4)), y: 173 + sin(time * 2))
        boat.fill(Path(roundedRect: CGRect(x: 6, y: -9, width: 23, height: 9), cornerRadius: 2), with: .color(.white))
        boat.fill(Path(CGRect(x: 11, y: -13, width: 7, height: 4)), with: .color(.red))
        for x in [9, 15, 21] {
            boat.fill(Path(CGRect(x: x, y: -7, width: 4, height: 5)), with: .color(.yellow))
        }
        var hull = Path()
        hull.addLines([.zero, CGPoint(x: 38, y: 0), CGPoint(x: 32, y: 7), CGPoint(x: 4, y: 7)])
        hull.closeSubpath()
        boat.fill(hull, with: .color(.orange))
        boat.fill(Path(ellipseIn: CGRect(x: -4, y: 7, width: 44, height: 2)), with: .color(.white.opacity(0.8)))
    }
}

private struct StarShower: View {
    let time: Double
    var body: some View {
        Canvas { context, size in
            let p = min(1, time / 1.25)
            for i in 0..<18 {
                let n = Double(i)
                let angle = n * 2.4
                let reach = 0.12 + (0.23 + 0.11 * sin(n * 3.55)) * (1 - pow(1 - p, 3))
                let x = size.width * (0.5 + reach * cos(angle))
                let y = size.height * (0.5 + 1.25 * reach * sin(angle) - 0.65 * p + p * p)
                var spark = context
                spark.opacity = min(1, (1 - p) * 3)
                spark.translateBy(x: x, y: y)
                spark.rotate(by: .radians(p * 4 + n))
                var star = Path()
                star.addLines([CGPoint(x: 0, y: -9), CGPoint(x: 2, y: -2), CGPoint(x: 7, y: 0), CGPoint(x: 2, y: 2),
                               CGPoint(x: 0, y: 9), CGPoint(x: -2, y: 2), CGPoint(x: -7, y: 0), CGPoint(x: -2, y: -2)])
                star.closeSubpath()
                spark.fill(star, with: .color([Color.yellow, .white, .mintPaper][i % 3]))
            }
        }
    }
}

/// Physical quantities in the worked examples. Group boundaries stay visible without color.
struct TeachingDiagram: View {
    let chapter: Int
    let step: Int
    let motion: Bool

    var body: some View {
        Group {
            switch chapter {
            case 0:
                HStack(spacing: 12) {
                    bulbs(7, known: step == 2)
                    bulbs(5, known: true).opacity(step == 1 ? 0.35 : 1)
                }
            case 1:
                HStack(alignment: .bottom, spacing: 10) {
                    stairs(6, base: 0)
                    stairs(6, base: 6).opacity(step == 2 ? 0.3 : 1)
                    stairs(3, base: 12).opacity(step == 0 ? 1 : 0.3)
                }
            default:
                HStack(spacing: 5) {
                    ForEach(0..<4) { n in
                        let active = n == 0 || step == 2
                        RoundedRectangle(cornerRadius: 6)
                            .fill(active ? Color.fern : Color.white)
                            .overlay {
                                Text(n == 0 ? "8" : step == 0 ? "?" : "+4")
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundStyle(active ? .white : Color.pine)
                            }
                            .frame(maxWidth: n == 0 ? 88 : 44)
                            .animation(motion ? .easeOut(duration: 0.22).delay(Double(n) * 0.14) : nil, value: active)
                    }
                }
                .padding(3).overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.pine, lineWidth: 2))
                .frame(height: 26)
            }
        }
        .frame(height: 28)
        .accessibilityHidden(true)
    }

    private func bulbs(_ count: Int, known: Bool) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { n in
                Image(systemName: known ? "lightbulb.fill" : "lightbulb")
                    .resizable().scaledToFit().frame(maxWidth: 16, maxHeight: 21)
                    .foregroundStyle(known ? Color.fern : Trail.math.tint)
                    .scaleEffect(known ? 1 : 0.85)
                    .animation(motion ? .spring(response: 0.3, dampingFraction: 0.55).delay(Double(n) * 0.075) : nil,
                               value: known)
            }
        }
    }

    private func stairs(_ count: Int, base: Int) -> some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<count, id: \.self) { n in
                RoundedRectangle(cornerRadius: 2)
                    .fill(base == 12 ? Trail.math.tint : Color.fern)
                    .frame(maxWidth: 14).frame(height: 6 + CGFloat(n + base) * 1.5)
            }
        }
        .animation(motion ? .easeOut(duration: 0.24) : nil, value: step)
    }
}

struct HarborCover: View {
    let lesson: HarborLesson

    var body: some View {
        if lesson.isMarket {
            Color.clear.aspectRatio(1.85, contentMode: .fit)
                .overlay { MarketScene(index: 0, moment: .cover, paused: false, interact: {}) }
                .clipShape(RoundedRectangle(cornerRadius: 21)).accessibilityHidden(true)
        } else {
            StoryScene(chapter: 0, beat: .cover, lesson: lesson)
        }
    }
}

private struct HarborWeather: View {
    let lesson: Int
    let time: Double
    let finished: Bool

    var body: some View {
        Canvas { g, size in
            g.scaleBy(x: size.width / 480, y: size.height / 240)
            switch lesson {
            case 3:
                for i in 0..<5 {
                    let t = (time * 0.36 + Double(i) * 0.21).truncatingRemainder(dividingBy: 1)
                    let x = (i.isMultiple(of: 2) ? 65.0 : 417.0) + 10 * sin(time + Double(i))
                    var steam = Path()
                    steam.move(to: CGPoint(x: x, y: 126 - t * 65))
                    steam.addCurve(to: CGPoint(x: x + 4, y: 99 - t * 65),
                                   control1: CGPoint(x: x - 14, y: 118 - t * 65),
                                   control2: CGPoint(x: x + 16, y: 109 - t * 65))
                    g.stroke(steam, with: .color(.white.opacity(0.65 * sin(.pi * t))),
                             style: StrokeStyle(lineWidth: 4, lineCap: .round))
                }
            case 4:
                var kite = g
                kite.translateBy(x: 229 + 48 * sin(time * 0.65), y: 69 + 12 * cos(time * 1.4))
                kite.rotate(by: .degrees(14 + 11 * sin(time)))
                var string = Path()
                string.move(to: .zero)
                string.addCurve(to: CGPoint(x: 30, y: 92), control1: CGPoint(x: -24, y: 46),
                                control2: CGPoint(x: 31 + 15 * cos(time), y: 59))
                kite.stroke(string, with: .color(.white.opacity(0.86)), lineWidth: 2)
                for side in [-1.0, 1.0] {
                    var diamond = Path()
                    diamond.addLines([CGPoint(x: 0, y: -17), CGPoint(x: 16 * side, y: 0),
                                      CGPoint(x: 0, y: 24), CGPoint(x: 0, y: -17)])
                    kite.fill(diamond, with: .color(side < 0 ? .red : .orange))
                }
            case 5:
                for i in 0..<7 {
                    let n = Double(i)
                    let y = 220 - (time * 21 + n * 73).truncatingRemainder(dividingBy: 275)
                    let x = 28 + n * 68 + sin(n + time) * 8
                    g.fill(Path(CGRect(x: x, y: y, width: 1, height: 36)), with: .color(.white.opacity(0.85)))
                    g.fill(Path(ellipseIn: CGRect(x: x - 10, y: y - 24, width: 20, height: 25)),
                           with: .color([Color.orange, .pink, .teal][i % 3]))
                    g.fill(Path(ellipseIn: CGRect(x: x - 6, y: y - 20, width: 4, height: 7)), with: .color(.white.opacity(0.7)))
                }
            case 6:
                for i in 0..<4 {
                    let x = 420 - (time * 23 + Double(i) * 53).truncatingRemainder(dividingBy: 350)
                    var gull = g
                    gull.translateBy(x: x, y: 49 + 13 * sin(time + Double(i)))
                    let wing = -6 + 4 * cos(3 * time + Double(i))
                    var shape = Path()
                    shape.addLines([CGPoint(x: -9, y: wing), .zero, CGPoint(x: 9, y: wing)])
                    gull.stroke(shape, with: .color(.white), lineWidth: 2)
                }
            default:
                for i in 0..<12 {
                    let n = Double(i), t = (n * 0.27 + time / 9).truncatingRemainder(dividingBy: 1)
                    let x = 78 + n * 28 + 12 * sin(time + n)
                    let y = 175 - t * 180
                    var lamp = g
                    lamp.opacity = sin(t * .pi)
                    lamp.fill(Path(roundedRect: CGRect(x: x, y: y, width: 9, height: 12), cornerRadius: 3),
                              with: .color(.orange))
                    lamp.fill(Path(ellipseIn: CGRect(x: x + 2, y: y + 5, width: 5, height: 6)), with: .color(.yellow))
                }
                if finished {
                    for i in 0..<3 {
                        let p = (time * 0.45 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1)
                        let radius = 48 * (1 - (1 - p) * (1 - p))
                        for j in 0..<18 {
                            let a = Double(j) * .pi / 9
                            let x = 135 + Double(i) * 108 + radius * cos(a)
                            let y = 40 + radius * sin(a) + 15 * p * p
                            g.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 4, height: 4)),
                                   with: .color([Color.yellow, .white, .orange][i].opacity(sin(p * .pi))))
                        }
                    }
                }
            }
        }
    }
}

/// Place the moving scenery in a fixed viewport. Only the illustrated badge is
/// interactive; its accessible hit area stays put while the characters approach.
private struct HarborStage: View {
    let art: String
    let lesson: HarborLesson
    let index: Int
    let beat: StoryScene.Beat
    let still: Bool
    let speaker, target: String?
    let interact: (() -> Void)?
    let finchFacesDot: Bool

    @State private var opened = Date()
    @State private var frozen: Date?
    @State private var beatStart = 0.0
    @State private var walkStart = 0.0
    @State private var origin: CGFloat?
    @State private var previous: CGFloat?

    private var exploring: Bool { target != nil }
    private var destination: CGFloat { CGFloat(index) * 144 + (exploring ? 0 : 72) }
    private var prop: String {
        lesson.isReading ? "SignalBadge\(lesson.number)" : "HarborProp\(lesson.number)_\(index + 1)"
    }
    private var symbol: String? {
        guard lesson.isReading, index > 0, lesson.exchanges.indices.contains(index) else { return nil }
        return lesson.exchanges[index].symbol
    }

    private func elapsed(_ now: Date) -> Double {
        max(0, (frozen ?? now).timeIntervalSince(opened))
    }

    var body: some View {
        Color.clear.aspectRatio(exploring ? 1.5 : 2, contentMode: .fit)
            .overlay {
                GeometryReader { bounds in
                    let size = bounds.size
                    TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { clock in
                        stage(size: size, time: elapsed(clock.date))
                    }
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
                    if let target, let interact {
                        let diameter = max(48, min(size.width * 0.195, size.height * 0.32))
                        Button(action: interact) {
                            HarborPin(prop: prop, symbol: symbol, diameter: diameter, highlighted: true)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Explore \(target)")
                        .accessibilityIdentifier("harbor.target")
                        .position(x: size.width * markerX, y: size.height * 0.207)
                    } else if beat != .cover && beat != .home {
                        HarborPin(prop: prop, symbol: symbol, diameter: size.height * 0.212, highlighted: false)
                            .position(x: size.width * markerX, y: size.height * 0.15)
                            .accessibilityHidden(true)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .onAppear {
                opened = Date()
                frozen = still ? opened : nil
                previous = destination
                origin = still || !exploring ? nil : destination - 72
                beatStart = 0
                walkStart = 0
            }
            .onChange(of: beat) { _ in beatStart = elapsed(Date()) }
            .onChange(of: destination) { point in
                let now = elapsed(Date())
                let here = track(to: previous ?? point, time: now).feet
                // A review can jump past several stops. Cut straight to that setting.
                origin = !still && point > here && point - here <= 150 ? here : nil
                previous = point
                walkStart = now
            }
            .onChange(of: still) { paused in
                let now = Date()
                if paused {
                    frozen = now
                } else if let frozen {
                    opened = opened.addingTimeInterval(now.timeIntervalSince(frozen))
                    self.frozen = nil
                }
            }
    }

    private var markerX: CGFloat {
        switch index % 3 {
        case 0: return 0.34
        case 1: return 0.66
        default: return 0.5
        }
    }

    /// The camera trails the walkers slightly. Floor detail and each foot use
    /// the same distance in a 480-point world, including a tap during a pan.
    private func track(to point: CGFloat, time: Double) -> (feet: CGFloat, camera: CGFloat) {
        guard let origin else { return (point, point) }
        let distance = point - origin
        let duration = min(1.1, max(0.55, abs(distance) / 122))
        let t = min(1, max(0, (time - walkStart) / duration))
        let progress = t * t * (3 - 2 * t)
        let feet = origin + distance * progress
        let lead = min(12, max(0, distance * 0.16)) * sin(.pi * progress)
        return (feet, feet - lead)
    }

    private func stage(size: CGSize, time: Double) -> some View {
        let position = track(to: previous ?? destination, time: time)
        let unit = size.width / 480
        let height = size.height / max(unit, 0.001)
        let pan = min(1, max(0, (position.camera + 72) / 1152))
        let walking = abs(position.feet - destination) > 0.5
        let x = position.feet - position.camera
        let reaction = max(0, time - beatStart)
        return ZStack(alignment: .topLeading) {
            Color.clear.overlay(alignment: .topLeading) {
                Image(art).resizable().frame(width: 640, height: 320)
                    .offset(x: -160 * pan, y: (height - 320) * 0.73)
            }
            if lesson.isReading {
                SignalMotion(episode: lesson.number, time: time, finished: beat == .home)
            } else {
                HarborWeather(lesson: lesson.number, time: time, finished: beat == .home)
            }
            if exploring && !still {
                // Glints sit outside the hit area. The target itself never shifts under a tap.
                ForEach([-1, 1], id: \.self) { side in
                    let phase = time * 3.6 + Double(side)
                    Image(systemName: "sparkle")
                        .font(.system(size: 21))
                        .foregroundStyle(Color.sand)
                        .shadow(color: .pine, radius: 1.5)
                        .scaleEffect(0.78 + 0.24 * sin(phase))
                        .position(x: 480 * markerX + CGFloat(side * 60),
                                  y: height * 0.207 + CGFloat(side * 18))
                }
            }
            floorMarks(camera: position.camera)
            actor("Pip", x: 92 + x, feet: height - 27, scale: 159,
                  travel: position.feet, walking: walking, time: time, reaction: reaction)
            actor("Dot", x: 383 + x, feet: height - 27, scale: 157,
                  travel: position.feet, walking: walking, time: time, reaction: reaction)
            actor("Finch", x: 238 + x, feet: height - 18, scale: 163,
                  travel: position.feet, walking: walking, time: time, reaction: reaction)
            if !still && (beat == .right || beat == .home) && reaction < 1.25 {
                StarShower(time: reaction)
            }
        }
        .frame(width: 480, height: height, alignment: .topLeading)
        .scaleEffect(unit, anchor: .topLeading)
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func actor(_ name: String, x: CGFloat, feet: CGFloat, scale: CGFloat,
                       travel: CGFloat, walking: Bool, time: Double, reaction: Double) -> some View {
        let right = walking || name == "Pip" || (name == "Finch" && finchFacesDot)
        let talking = name == speaker && !walking
        let delay = name == "Pip" ? 0 : (name == "Dot" ? 0.24 : 0.14)
        let pose: StoryPose
        if walking { pose = .walking }
        else if talking {
            if case .teach = beat { pose = .pointing } else { pose = .talking }
        } else if beat == .rethink { pose = .thinking }
        else if (beat == .right || beat == .home) && reaction < 1.26 { pose = .cheering }
        else { pose = .idle }
        return ZStack {
            Ellipse().fill(Color.black.opacity(0.22))
                .frame(width: scale * 0.65, height: scale * 0.09)
                .offset(y: scale * 0.42)
            if talking {
                Ellipse().stroke(Color.sand, lineWidth: 3.5)
                    .frame(width: scale * 0.71, height: scale * 0.126)
                    .offset(y: scale * 0.42)
            }
            StoryActor(name: name, pose: pose, time: time + delay, facingRight: right,
                       walkDistance: travel / scale + delay)
            if talking {
                // A pulsing three-stroke accent by the speaker stays inside the drawing.
                Canvas { g, _ in
                    let side: CGFloat = name == "Pip" ? 0.85 : (right ? 0.80 : 0.20)
                    g.translateBy(x: scale * side, y: scale * 0.196)
                    g.scaleBy(x: right ? 1 : -1, y: 1)
                    for n in -1...1 {
                        var mark = Path()
                        mark.move(to: CGPoint(x: 5, y: CGFloat(n * 7)))
                        mark.addLine(to: CGPoint(x: 13 + 2 * sin(time * 9), y: CGFloat(n * 13)))
                        g.stroke(mark, with: .color(Color.pine), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        g.stroke(mark, with: .color(.white), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    }
                }
            }
        }
        .frame(width: scale, height: scale)
        .position(x: x, y: feet - scale * 0.41)
    }

    private func floorMarks(camera: CGFloat) -> some View {
        Canvas { g, size in
            // Inlaid pegs on the boards move with the feet, faster than the distant scenery.
            for i in 0..<8 {
                let offset = CGFloat(i * 76) - camera.truncatingRemainder(dividingBy: 76)
                let y = size.height - 9
                g.fill(Path(ellipseIn: CGRect(x: offset, y: y, width: 6, height: 3)),
                       with: .color(.brown.opacity(0.42)))
                g.fill(Path(ellipseIn: CGRect(x: offset, y: y + 2, width: 6, height: 1.5)),
                       with: .color(Color.sand.opacity(0.55)))
            }
        }
    }
}

private struct HarborPin: View {
    let prop: String
    let symbol: String?
    let diameter: CGFloat
    let highlighted: Bool

    var body: some View {
        ZStack {
            if highlighted {
                RoundedRectangle(cornerRadius: 3).fill(Color.pine)
                    .frame(width: diameter * 0.24, height: diameter * 0.24)
                    .rotationEffect(.degrees(45)).offset(y: diameter * 0.48)
            }
            Circle().fill(Color.pine).offset(y: highlighted ? 3 : 1)
            Circle().fill(.white).padding(highlighted ? 3 : 1.5)
            Circle().fill(Color.sand).padding(highlighted ? 6 : 3)
            if let symbol {
                Image(systemName: symbol).symbolRenderingMode(.palette)
                    .foregroundStyle(Color.deepSea, Color.clover, Color.honey)
                    .font(.system(size: diameter * 0.43, weight: .bold))
            } else {
                Image(prop).renderingMode(.original).resizable().scaledToFit()
                    .frame(width: diameter * 0.79, height: diameter * 0.79)
            }
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
    }
}

/// Foreground effects are drawn separately from the illustrated backdrops and the actors.
private struct SignalMotion: View {
    let episode: Int
    let time: Double
    let finished: Bool

    var body: some View {
        Canvas { g, size in
            g.scaleBy(x: size.width / 480, y: size.height / 240)
            switch episode {
            case 1, 7:
                for i in 0..<3 {
                    let t = (time * 0.46 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    for side in [0.0, 180.0] {
                        var wave = Path()
                        wave.addArc(center: CGPoint(x: 241, y: 50), radius: 12 + 62 * t,
                                    startAngle: .degrees(side - 34), endAngle: .degrees(side + 34), clockwise: false)
                        g.stroke(wave, with: .color(.white.opacity(0.83 * (1 - t))), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    }
                }
            case 2:
                for i in 0..<6 {
                    let t = (time * 0.28 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
                    var sparkle = g
                    sparkle.opacity = sin(t * .pi)
                    sparkle.translateBy(x: 54 + Double(i) * 73, y: 75 + 24 * sin(Double(i) * 3.4) - t * 22)
                    sparkle.draw(Image(systemName: "sparkle"), at: .zero)
                }
            case 3:
                for i in 0..<8 {
                    let t = (time * 0.14 + Double(i) / 8).truncatingRemainder(dividingBy: 1)
                    var leaf = g
                    leaf.translateBy(x: 35 + Double(i) * 58 + 30 * sin(9 * t), y: t * 211)
                    leaf.rotate(by: .degrees(t * 360))
                    leaf.fill(Path(ellipseIn: CGRect(x: -4, y: -9, width: 8, height: 18)),
                              with: .color((i.isMultiple(of: 2) ? Color.sunshine : Color.clover).opacity(0.85)))
                }
            case 4:
                let x = 530 - (time * 74).truncatingRemainder(dividingBy: 850)
                for i in 0..<3 {
                    let left = x + Double(i) * 88
                    g.fill(Path(roundedRect: CGRect(x: left, y: 88, width: 85, height: 47), cornerRadius: 7),
                           with: .color(.deepSea))
                    for j in 0..<4 {
                        g.fill(Path(roundedRect: CGRect(x: left + 6 + Double(j) * 19, y: 95, width: 15, height: 16), cornerRadius: 4),
                               with: .color(.sand))
                    }
                }
            case 5:
                for side in [-1.0, 1.0] {
                    var light = Path()
                    let end = 240 + side * (82 + 76 * sin(time * 0.85))
                    light.move(to: CGPoint(x: 240 + side * 158, y: 0))
                    light.addLine(to: CGPoint(x: end - 55, y: 213))
                    light.addLine(to: CGPoint(x: end + 55, y: 213))
                    light.closeSubpath()
                    g.fill(light, with: .color(.sand.opacity(0.24)))
                }
            default:
                let center = CGPoint(x: 240, y: 58)
                g.fill(Path(ellipseIn: CGRect(x: 203, y: 21, width: 74, height: 74)), with: .color(.sand))
                for i in 0..<2 {
                    let a = time * (i == 0 ? 0.7 : 0.07) + .pi * (i == 0 ? 1.0 : 0.5)
                    let r = i == 0 ? 28.0 : 21.0
                    var hand = Path()
                    hand.move(to: center)
                    hand.addLine(to: CGPoint(x: 240 + r * sin(a), y: 58 - r * cos(a)))
                    g.stroke(hand, with: .color(.pine), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                }
            }
            if finished {
                for i in 0..<14 {
                    let x = 16 + Double(i) * 34
                    let y = 25 + 15 * cos(time * 2.4 + Double(i))
                    g.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 6, height: 6)), with: .color(.sunshine))
                }
            }
        }
    }
}
