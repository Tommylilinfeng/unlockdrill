import SwiftUI

/// The iOS launch screen is static. Motion starts here on the real, tappable first page.
/// Only the scene reads the animation clock. The final pose has no running timer.
struct HarborWelcome: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    @State private var settled = false

    var body: some View {
        Image("PathArrival").resizable().aspectRatio(370.0 / 276.0, contentMode: .fit)
            .overlay {
                GeometryReader { bounds in
                    let scale = bounds.size.width / 370
                    TimelineView(.animation(minimumInterval: 1.0 / 60, paused: settled || reduceMotion)) { tick in
                        let t = reduceMotion || settled ? 3.6 : min(3.6, max(0, tick.date.timeIntervalSince(start)))
                        stage(t).frame(width: 370, height: 276)
                            .scaleEffect(scale, anchor: .topLeading)
                    }
                }
            }
            .clipped().allowsHitTesting(false).accessibilityHidden(true)
            .task(id: reduceMotion) {
                guard !settled, !reduceMotion else { settled = true; return }
                start = Date()
                do { try await Task.sleep(nanoseconds: 3_600_000_000); settled = true }
                catch { settled = true }
            }
    }

    private func ramp(_ t: Double) -> Double {
        let n = min(1, max(0, t))
        return n * n * (3 - 2 * n)
    }

    private func stage(_ time: Double) -> some View {
        let walk = ramp(time / 1.05)
        let travel = walk * 84
        let beam = ramp((time - 0.75) / 0.46)
        let glow = ramp((time - 0.9) / 0.45) * (1 - ramp((time - 1.35) / 0.76))
        let bounce = sin(ramp((time - 1.02) / 0.64) * .pi)
        return ZStack(alignment: .topLeading) {
            Path { p in
                p.move(to: CGPoint(x: 299, y: 63))
                p.addLine(to: CGPoint(x: 364, y: 44))
                p.addLine(to: CGPoint(x: 364, y: 94))
                p.addLine(to: CGPoint(x: 299, y: 74))
                p.closeSubpath()
            }.fill(LinearGradient(colors: [.sunshine.opacity(0.76), .yellow.opacity(0.01)],
                                  startPoint: .leading, endPoint: .trailing))
                .opacity(beam).rotationEffect(.degrees(-18 * (1 - beam)), anchor: UnitPoint(x: 0.81, y: 0.25))
            Circle().fill(Color.sunshine.opacity(0.23)).frame(width: 77,height: 77)
                .scaleEffect(0.25 + glow).opacity(glow).position(x: 278, y: 68)
            friend("Finch", time < 1.8 ? .pointing : .idle, t: time, x: 89, feet: 194, size: 118,
                   right: true, arrival: ramp((time - 0.54) / 0.47))
            friend("Dot", time < 1.96 ? .cheering : .idle, t: time, x: 276, feet: 195, size: 115,
                   right: false, arrival: ramp((time - 0.22) / 0.48))
            friend("Pip", walk < 1 ? .walking : time < 1.85 ? .cheering : time < 2.88 ? .talking : .pointing,
                   t: time, x: 98 + travel, feet: 210, size: 166, right: true, travel: travel)
            let star = ramp((time - 0.68) / 0.50)
            Stamp(name: "PathStar", size: 42)
                .scaleEffect(star + 0.17 * bounce).rotationEffect(.degrees(-12 + 18 * bounce))
                .position(x: 179 + (1 - star) * 95, y: 37 + (1 - star) * 32 - bounce * 8)
            ForEach(0..<4, id: \.self) { i in
                Image(systemName: "sparkle").font(.system(size: i == 2 ? 23 : 16, weight: .bold))
                    .foregroundStyle(i == 1 ? Color.white : Color.sunshine)
                    .scaleEffect(star + bounce * (i.isMultiple(of: 2) ? 0.55 : -0.32))
                    .position(x: [56, 229, 338, 132][i], y: [99, 70, 139, 57][i])
            }
            Stamp(name: "PathBoat", size: 51)
                .rotationEffect(.degrees(-5 + 5 * sin(time * 4)))
                .position(x: 276 + 42 * ramp(time / 3.6), y: 228 + 2 * sin(time * 4))
        }
    }

    private func friend(_ name: String, _ pose: StoryPose, t: Double, x: CGFloat, feet: CGFloat,
                        size: CGFloat, right: Bool, arrival: CGFloat = 1, travel: CGFloat = 0) -> some View {
        ZStack {
            Ellipse().fill(Color.pine.opacity(0.16)).frame(width: size * 0.51, height: size * 0.075)
                .position(x: x, y: feet)
            StoryActor(name: name, pose: pose, time: t, facingRight: right, walkDistance: travel / size)
                .frame(width: size, height: size)
                .position(x: x, y: feet - size * 0.41 - 18 * sin(arrival * .pi))
        }.opacity(arrival)
    }
}

struct Coach: View {
    let name: String
    var size: CGFloat = 92
    var pose: StoryPose = .pointing
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var began = Date()
    @State private var done = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still || done)) { tick in
            let time = still || done ? 1.8 : min(1.8, max(0, tick.date.timeIntervalSince(began)))
            StoryActor(name: name, pose: time < 1.4 && pose == .pointing ? .talking : pose,
                       time: time, facingRight: true)
        }.frame(width: size, height: size).accessibilityHidden(true)
            .task(id: name) {
                began = Date()
                done = false
                do { try await Task.sleep(nanoseconds: 1_800_000_000); done = true } catch { return }
            }
    }
}

struct WelcomeTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.system(.title, design: .rounded).weight(.heavy))
            .foregroundStyle(Color.ink).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Shared between the plan and the sign-up screen. No weekdays are implied by the goal.
struct GoalStars: View {
    let days: Int
    var size: CGFloat = 24
    @Environment(\.accessibilityReduceMotion) private var still
    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<7) { i in
                ZStack {
                    Image(systemName: "star.fill").resizable().scaledToFit().foregroundStyle(Color.line).padding(2)
                    Stamp(name: "PathStar", size: size)
                        .scaleEffect(i < days ? 1 : 0.01).opacity(i < days ? 1 : 0)
                        .animation(still ? nil : .spring(response: 0.34, dampingFraction: 0.62)
                            .delay(Double(i) * 0.027), value: days)
                }.frame(width: size, height: size)
            }
        }.accessibilityHidden(true)
    }
}

struct PlanTile: View {
    let art, title, subtitle: String
    let selected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20)
        let border = selected ? Color.lagoon : .line
        Button(action: action) {
            HStack(spacing: 12) {
                if !type.isAccessibilitySize { Stamp(name: art, size: 50) }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(selected ? Color.deepSea : Color.ink)
                    if !subtitle.isEmpty {
                        Text(subtitle).font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(selected ? Color.deepSea : .quietInk)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2.bold()).foregroundStyle(selected ? Color.lagoon : .line).accessibilityHidden(true)
            }.multilineTextAlignment(.leading).padding(.horizontal, 16).padding(.vertical, 13)
                .frame(minHeight: 68)
                .background(selected ? Color(red: 0.87, green: 0.95, blue: 1) : .white, in: shape)
                .overlay(shape.strokeBorder(border, lineWidth: 2))
                .background(shape.fill(border).offset(y: 4))
                .padding(.bottom, 4).contentShape(shape)
        }.buttonStyle(TrailPress()).accessibilityAddTraits(selected ? .isSelected : [])
    }
}
