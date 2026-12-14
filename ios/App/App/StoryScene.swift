import SwiftUI

/// All positions use the 2:1 postcard's coordinate system, including the lantern window.
struct StoryScene: View {
    enum Beat: Equatable {
        case cover, arrive, teach(Int), question(Int), right, rethink, home
    }
    let chapter: Int
    let beat: Beat
    var paused = false
    var speaking = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    private var still: Bool { paused || reduceMotion }
    private var story: StoryChapter { StoryCourse.chapters[chapter] }

    var body: some View {
        Image(story.art).resizable().aspectRatio(2, contentMode: .fit)
            .overlay {
                GeometryReader { box in
                    TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still)) { frame in
                        let t = still ? 0 : max(0, frame.date.timeIntervalSince(start))
                        ZStack {
                            StoryWater(chapter: chapter, lit: beat == .home, time: t)
                            let friends = StoryCourse.chapters.map(\.speaker).filter { $0 != story.speaker }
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
        let walk = beat == .arrive && !still && !speaking ? max(0, 1 - max(0, t - delay) / 0.95) : 0
        let direction = side == 1 ? -1.0 : 1.0
        let x = size.width * (0.48 + Double(side) * 0.266 - direction * walk * (lead ? 0.115 : 0.16))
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
            StoryActor(name: name, pose: pose, time: still ? 0 : t + delay, facingRight: side <= 0)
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
