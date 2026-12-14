import SwiftUI

enum StoryPose {
    case idle, talking, walking, pointing, thinking, cheering, reach
}

/// Coordinates in the 200-unit rig. During support the foot travels back by exactly
/// the world displacement of the actor, so a moving camera cannot cause skating.
struct StoryStride {
    static let cycle: CGFloat = 88
    private static let support: CGFloat = 0.56
    let phase: CGFloat
    let x, lift, roll: CGFloat
    var planted: Bool { phase <= Self.support }

    init(distance: CGFloat, far: Bool) {
        let u = distance / Self.cycle + (far ? 0.5 : 0)
        phase = u - floor(u)
        let reach = Self.cycle * Self.support / 2
        if phase <= Self.support {
            x = reach - phase * Self.cycle
            lift = 0
            roll = -0.18 * max(0, 1 - phase / 0.075) + 0.32 * max(0, (phase - 0.47) / 0.09)
        } else {
            let progress = (phase - Self.support) / (1 - Self.support)
            let ease = progress * progress * (3 - 2 * progress)
            x = reach * (2 * ease - 1)
            lift = sin(.pi * progress) * (14 + 3 * cos(.pi * progress))
            roll = 0.32 - 0.50 * ease + 0.12 * sin(2 * .pi * progress)
        }
    }
}

/// Articulated versions of the three illustrations in public/field-club.
/// The scene owns the clock, so speech, movement and the background can pause together.
struct StoryActor: View {
    let name: String
    let pose: StoryPose
    let time: Double
    let facingRight: Bool
    var walkDistance: CGFloat? = nil

    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 200
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: facingRight ? unit : -unit, y: unit)
            context.translateBy(x: -100, y: -100)
            ActorRig(name: name, pose: pose, seconds: time,
                     travel: walkDistance.map { $0 * 200 } ?? CGFloat(time) * 109).draw(in: context)
        }
        .accessibilityHidden(true)
    }
}

private struct ActorRig {
    let name: String
    let pose: StoryPose
    let seconds: Double
    let travel: CGFloat

    // Hip positions stay inside the body. The soles share a baseline at 182.
    private var isPip: Bool { name == "Pip" }
    private var isDot: Bool { name == "Dot" }
    private var beat: CGFloat { CGFloat(seconds) * .pi * 2 }
    private var breath: CGFloat { sin(beat * 0.48) }
    private var gait: CGFloat { travel / StoryStride.cycle * 2 * .pi }
    private var stride: CGFloat { pose == .walking ? cos(gait - 0.15) : 0 }
    private var jump: CGFloat { pose == .cheering ? 11 * pow(max(0, sin(beat * 1.35)), 2) : 0 }
    private var bodyLift: CGFloat {
        switch pose {
        case .walking: return 5 - 3.5 * cos(2 * gait - 0.5)
        case .cheering: return jump
        case .talking: return 1.8 * sin(beat * 1.8) + breath
        default: return 1.6 * breath
        }
    }

    func draw(in canvas: GraphicsContext) {
        leg(-1, in: canvas)
        leg(1, in: canvas)
        var upper = canvas
        upper.translateBy(x: 0, y: -bodyLift)
        arm(-1, in: upper)
        let crossesBody = pose == .thinking || pose == .walking
        if !crossesBody { arm(1, in: upper) }

        var body = upper
        body.translateBy(x: 100, y: 100)
        let restingAngle: Double = isPip ? -7 : isDot ? 7 : 12
        let lean: Double = pose == .thinking ? -6 : pose == .walking ? 3 + Double(stride * 2.4) : pose == .reach ? 7 : 0
        body.rotate(by: .degrees(restingAngle + lean))
        body.translateBy(x: -100, y: -100)
        if isPip { backpack(body) }
        else if isDot { compass(body) }
        else { pencil(body) }
        if crossesBody { arm(1, in: upper) }
    }

    private func leg(_ side: CGFloat, in canvas: GraphicsContext) {
        let walking = pose == .walking
        let stance: CGFloat = walking ? 4 : isPip ? 25 : isDot ? 21 : 13
        let hipX = (isPip || isDot ? 100 : 88) + stance * side
        let hipY: CGFloat = isDot ? 140 : 147
        let step = StoryStride(distance: travel, far: side < 0)
        let angle: CGFloat = walking ? step.roll : -side * jump * .pi / 120
        let pivot: CGFloat = walking && angle > 0 ? (isPip ? 15 : 9) : 0
        let heelX = hipX + (walking ? step.x - 4 : side * (7 + jump * 0.45)) + pivot * (1 - cos(angle))
        let heelY = 175 - (walking ? step.lift : jump) - pivot * sin(angle)
        let boot: UInt32 = walking && side < 0 ? 0x172D2C : (isPip ? 0x253D36 : isDot ? 0x493E30 : 0x384336)
        let hip = point(hipX, hipY - bodyLift)
        let heel = point(heelX, heelY)
        let dx = heel.x - hip.x, dy = heel.y - hip.y
        let span = max(1, hypot(dx, dy))
        let segment: CGFloat = isDot ? 23 : 21
        let flex = walking ? min(17, sqrt(max(0, segment * segment - span * span / 4))) : 0
        let knee = point((hip.x + heel.x) / 2 + flex * dy / span, (hip.y + heel.y) / 2 - flex * dx / span)
        let joint = point(0.18 * hip.x + 0.82 * knee.x, 0.18 * hip.y + 0.82 * knee.y)
        canvas.line(hip, joint, boot, isPip ? 10 : 8)
        canvas.curve(joint, knee, heel, boot, isPip ? 10 : 8)
        var foot = canvas
        foot.translateBy(x: heelX, y: heelY)
        foot.rotate(by: .radians(Double(angle)))
        let toe: CGFloat = walking ? 1 : side
        foot.scaleBy(x: toe, y: 1)
        foot.block(-7, -7, isPip ? 29 : 23, 14, 7, boot)
        foot.line(point(4, -3), point(isPip ? 14 : 10, -3), 0xFFFFFF, 2, opacity: 0.18)
    }

    private func arm(_ side: CGFloat, in canvas: GraphicsContext) {
        let reach: CGFloat = isPip ? 45 : isDot ? 51 : 26
        let shoulder = pose == .walking ? point(100 - side * reach * 0.83, 108) : point(100 + side * reach, 99)
        let front = side > 0
        let motion = sin(beat * 1.45 + (front ? 0 : 0.9))
        let wrist: CGPoint
        let palmAngle: CGFloat
        switch pose {
        case .cheering:
            wrist = point(100 + side * (reach + 27 + motion * 3), 54 - 7 * motion)
            palmAngle = side * (26 + 18 * motion)
        case .pointing where front:
            wrist = point(100 + reach + 28, 79 - 4 * breath)
            palmAngle = 61 + 6 * breath
        case .reach where front:
            wrist = point(100 + reach + 35, 102 - 3 * motion)
            palmAngle = 96 - 12 * motion
        case .thinking where front:
            wrist = point(isPip ? 118 : 113, isPip ? 116 : 130 + 2 * motion)
            palmAngle = -24
        case .talking where front:
            wrist = point(100 + reach + 30 - 3 * motion, 84 - 14 * motion)
            palmAngle = 39 + 27 * motion
        case .walking:
            let arc = (front ? -1 : 1) * cos(gait - 0.32)
            wrist = point(shoulder.x - side * 5 + 31 * arc, 143 - 12 * abs(arc))
            palmAngle = side * 155 - 45 * arc
        default:
            wrist = point(100 + side * (reach + 23), 116 + 3 * breath + (front ? -5 : 4))
            palmAngle = side * (116 - 8 * breath)
        }
        let ink: UInt32 = isPip ? 0x245C48 : isDot ? 0x493E30 : 0x89533E
        var elbow = point((wrist.x + shoulder.x) / 2 + side * 10, (wrist.y + shoulder.y) / 2 + 16)
        if pose == .walking { elbow = point(shoulder.x + (wrist.x - shoulder.x) * 0.38 - 16, wrist.y - 5) }
        if front && pose == .thinking { elbow = point(100 + reach + 22, 147) }
        canvas.curve(shoulder, elbow, wrist, ink, isPip ? 9 : 7)

        var hand = canvas
        hand.translateBy(x: wrist.x, y: wrist.y)
        hand.rotate(by: .degrees(Double(palmAngle)))
        hand.scaleBy(x: side, y: 1)
        let glove: UInt32 = isPip ? 0x327852 : ink
        let pointing = front && (pose == .pointing || pose == .thinking)
        hand.oval(0, -1, 7.7, 6.7, glove)
        hand.line(point(-3, -2), point(-9, -6), glove, 5)
        hand.line(point(-2, -3), point(-3, pointing ? -15 : -10), glove, 5.6)
        if !pointing {
            hand.line(point(2, -2), point(3, -11), glove, 5.5)
            hand.line(point(5, -1), point(9, -7), glove, 5)
        }
    }

    private func backpack(_ g: GraphicsContext) {
        g.curve(point(78, 52), point(87, -11), point(122, 47), 0x254D40, 11)
        g.curve(point(81, 37), point(85, 21), point(94, 21), 0x5BAF7D, 3)
        var pen = g
        pen.translateBy(x: 145, y: 92)
        pen.rotate(by: .degrees(26 + Double(2 * breath + 4 * stride)))
        pen.block(-5, -59, 10, 73, 1, 0xF19270)
        pen.block(2, -58, 3, 70, 0, 0xC45E4C)
        pen.polygon([point(-5, -59), point(0, -75), point(5, -59)], 0xF9D997)
        pen.polygon([point(-2, -69), point(0, -75), point(2, -69)], 0x263F36)
        g.block(54, 41, 101, 121, 30, 0x215944)
        g.block(45, 39, 101, 121, 29, 0x409A64)
        g.curve(point(55, 59), point(61, 45), point(82, 45), 0x7CCA88, 4)
        g.block(141, 86, 11, 39, 2, 0x31794F)
        let folds = [point(51, 68), point(76, 72), point(111, 67), point(138, 72),
                     point(138, 111), point(111, 107), point(76, 113), point(51, 109)]
        g.polygon(folds.map { point($0.x, $0.y + 4) }, 0xBFDFAB)
        g.polygon(folds, 0xF8F1CF)
        g.polygon([folds[1], folds[2], folds[5], folds[6]], 0xFFF9DE)
        g.polygon([folds[2], folds[3], folds[4], folds[5]], 0xE6EAC7)
        g.block(62, 117, 68, 36, 11, 0x347F55)
        g.line(point(69, 124), point(123, 124), 0x193F33, 3.7)
        g.line(point(118, 125), point(118 + 3 * stride, 133), 0xF9C457, 5.7)
        g.curve(point(69, 142), point(69, 149), point(79, 149), 0x64AA72, 2.2)
        g.line(point(79, 149), point(99, 149), 0x64AA72, 2.2)
        face(g, at: point(97, 86), spacing: 17, ink: 0x203C32, blush: 0xF2AA82)
    }

    private func compass(_ g: GraphicsContext) {
        let loop = Path(ellipseIn: CGRect(x: 88, y: 23, width: 24, height: 24))
        g.stroke(loop, with: .color(tone(0xA66D30)), lineWidth: 7)
        g.oval(98, 101, 61, 62, 0xBB7830)
        g.oval(100, 97, 60, 60, 0xF7C457)
        g.oval(100, 97, 47, 47, 0xFFE8A1)
        g.curve(point(51, 76), point(59, 57), point(78, 49), 0xFFF0BD, 5)
        g.line(point(60, 97), point(66, 97), 0xC49848, 4)
        g.line(point(134, 97), point(140, 97), 0xC49848, 4)
        g.line(point(100, 130), point(100, 136), 0xC49848, 4)
        var needle = g
        needle.translateBy(x: 100, y: 77)
        needle.rotate(by: .degrees(Double(14 * breath + 7 * stride)))
        needle.polygon([point(-7, 0), point(0, -22), point(7, 0)], 0xEE785D)
        needle.polygon([point(0, 0), point(0, -22), point(7, 0)], 0xCF5A44)
        face(g, at: point(102, 96), spacing: 18, ink: 0x384333, blush: 0xE9A16F)
    }

    private func pencil(_ g: GraphicsContext) {
        g.block(69, 56, 62, 106, 17, 0xD46650)
        g.block(69, 54, 62, 80, 2, 0xF0876B)
        g.block(121, 57, 10, 77, 1, 0xDA715A)
        g.polygon([point(69, 54), point(100, 13), point(131, 54), point(119, 60),
                   point(108, 54), point(97, 60), point(84, 54), point(69, 60)], 0xF5CF96)
        g.polygon([point(89, 28), point(100, 13), point(111, 28), point(100, 25)], 0x344539)
        g.block(70, 131, 59, 30, 15, 0xEA9E94)
        g.block(69, 127, 62, 15, 2, 0xE4C595)
        g.line(point(71, 133), point(129, 133), 0xF8E0B6, 3)
        g.line(point(76, 67), point(76, 78), 0xFFBD98, 3)
        face(g, at: point(100, 89), spacing: 14, ink: 0x3B3930, blush: 0xFEB390)
    }

    private func face(_ canvas: GraphicsContext, at center: CGPoint, spacing: CGFloat,
                      ink: UInt32, blush: UInt32) {
        var g = canvas
        g.translateBy(x: center.x + (pose == .walking ? 5 : 0), y: center.y)
        let phase = (seconds + (isDot ? 0.85 : isPip ? 0 : 1.43)).truncatingRemainder(dividingBy: 3.53)
        let openness = min(1, abs(phase - 2.77) / 0.095)
        let thinking = pose == .thinking
        for side: CGFloat in [-1, 1] {
            let x = side * spacing + (thinking ? 3 : 1)
            let y: CGFloat = thinking ? -2 : 0
            g.oval(side * (spacing + 7), 10, 5.2, 3, blush)
            let wink = name == "Finch" && side > 0 && pose == .idle
            if pose == .cheering || wink || openness < 0.32 {
                g.curve(point(x - 5, y + 1), point(x, y - 7), point(x + 5, y + 1), ink, 3.8)
            } else {
                g.oval(x, y, 5.6, 8.2 * openness, ink)
                g.oval(x + 1.7, y - 2.7 * openness, 1.85, 1.85 * openness, 0xFFFFFF)
            }
            if thinking {
                let top = side > 0 ? y - 13 - 1.2 * breath : y - 10
                g.curve(point(x - 4, top), point(x, top - 2), point(x + 4, top - 1), ink, 2.5)
            }
        }
        if thinking {
            g.curve(point(-3, 13), point(2, 10 + breath), point(6, 13), ink, 3)
            return
        }
        // Offset rhythms give the jaw short closures, open vowels and narrower rounded vowels.
        let syllable = 0.49 + 0.38 * sin(beat * 3.6) + 0.23 * sin(beat * 5.25 + 1.1)
        let speaking = pose == .talking || pose == .pointing
        let opening: CGFloat = speaking ? min(1, max(0, syllable)) : pose == .cheering ? 1 : 0.35
        if opening < 0.18 {
            g.curve(point(-7, 11), point(0, 17), point(8, 10), ink, 2.8)
            return
        }
        let width: CGFloat = speaking ? 8.5 + 2 * sin(beat * 2.45) : 10
        let depth = 4 + 9.5 * opening
        var mouth = Path()
        mouth.move(to: point(-width, 10))
        mouth.addQuadCurve(to: point(width, 9), control: point(0, 13 - 3 * opening))
        mouth.addCurve(to: point(-width, 10), control1: point(width * 0.65, 10 + depth * 1.33),
                       control2: point(-width * 0.72, 10 + depth * 1.33))
        g.fill(mouth, with: .color(tone(ink)))
        g.clip(to: mouth)
        g.oval(2, depth + 10, width * 0.78, depth * 0.48, 0xEF886D)
    }
}

private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func tone(_ rgb: UInt32) -> Color {
    Color(red: Double(rgb >> 16) / 255, green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
}

private extension GraphicsContext {
    func block(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ radius: CGFloat, _ rgb: UInt32) {
        fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius), with: .color(tone(rgb)))
    }

    func oval(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ rgb: UInt32) {
        let rect = CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)
        fill(Path(ellipseIn: rect), with: .color(tone(rgb)))
    }

    func line(_ from: CGPoint, _ to: CGPoint, _ rgb: UInt32, _ width: CGFloat, opacity: Double = 1) {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        stroke(path, with: .color(tone(rgb).opacity(opacity)), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    func curve(_ from: CGPoint, _ control: CGPoint, _ to: CGPoint, _ rgb: UInt32, _ width: CGFloat) {
        var path = Path()
        path.move(to: from)
        path.addQuadCurve(to: to, control: control)
        stroke(path, with: .color(tone(rgb)), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    func polygon(_ points: [CGPoint], _ rgb: UInt32) {
        var path = Path()
        path.addLines(points)
        path.closeSubpath()
        fill(path, with: .color(tone(rgb)))
    }
}
