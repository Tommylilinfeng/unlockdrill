import SwiftUI

enum MarketMoment: Equatable { case explore, talk, point, think, cheer, complete, cover }

private enum Stall: Int, CaseIterable {
    case apples, oranges, scale, jam, honey, bread, receipt, register

    var name: String {
        switch self {
        case .apples: return "Apples"
        case .oranges: return "Oranges"
        case .scale: return "Scale"
        case .jam: return "Jam"
        case .honey: return "Honey"
        case .bread: return "Bread"
        case .receipt: return "Receipt"
        case .register: return "Register"
        }
    }

    var guide: String {
        switch self {
        case .apples, .oranges, .scale, .jam, .honey, .bread: return "Finch"
        case .receipt, .register: return "Dot"
        }
    }

    var position: CGFloat { CGFloat(rawValue) * 224 }
}

/// A single connected aisle. In the shorter teaching view the camera crops sky and floor.
/// Walking and camera tracks use world coordinates so tapping mid-pan does not teleport Pip.
struct MarketScene: View {
    let index: Int
    let moment: MarketMoment
    let paused: Bool
    let interact: () -> Void
    var speaker: String? = nil

    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var opened = Date()
    @State private var start = Date()
    @State private var origin: Track?
    @State private var previous: Track?
    private var still: Bool { reduced || paused }
    private var stall: Stall { moment == .complete ? .register : Stall(rawValue: index) ?? .apples }

    private struct Track: Equatable {
        var camera, feet: CGFloat
        var pip: CGFloat { feet - camera }
    }

    private var destination: Track {
        let seeking = moment == .explore || moment == .cover
        return Track(camera: stall.position + (seeking ? 0 : 40),
                     feet: stall.position + (seeking ? 102 : 216))
    }

    private func position(t: Double, to point: Track) -> Track {
        guard let origin, !still else { return point }
        let duration = min(1.12, max(0.68, abs(point.feet - origin.feet) / 150, abs(point.camera - origin.camera) / 168))
        let p = min(1, t / duration)
        let curve = p * p * (3 - 2 * p)
        return Track(camera: origin.camera + (point.camera - origin.camera) * curve,
                     feet: origin.feet + (point.feet - origin.feet) * curve)
    }

    var body: some View {
        GeometryReader { bounds in
            let scale = bounds.size.width / 480
            TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { frame in
                let time = still ? 0 : max(0, frame.date.timeIntervalSince(start))
                let ambient = still ? 0 : max(0, frame.date.timeIntervalSince(opened))
                let track = position(t: time, to: destination)
                let pan = track.camera
                let walking = !still && abs(track.feet - destination.feet) > 0.5
                let foot = track.pip
                let target = 322 + stall.position - pan
                let collected = moment == .cheer || moment == .think || moment == .complete
                ZStack(alignment: .topLeading) {
                    Canvas { g, _ in
                        g.harbor(pan: pan, time: ambient)
                        g.shop(pan: pan)
                        for item in Stall.allCases {
                            let x = 322 + item.position - pan
                            if (-115...595).contains(x) {
                                let done = item.rawValue < stall.rawValue || (item == stall && collected && moment != .think)
                                let progress = (still || item != stall || moment == .complete) ? 1.0 : min(1, time / 0.54)
                                g.counter(item, at: x, highlight: item == stall && moment == .explore,
                                          time: time, progress: done ? progress : 0)
                            }
                        }
                    }
                    .frame(width: 480, height: 430)
                    .accessibilityHidden(true)
                    let approaching = max(0, stall.position - pan)
                    let guideX = 410 - max(0, pan - stall.position) - approaching * 40 / 184
                    actor(stall.guide, x: guideX, y: 318, size: 139, t: time,
                          walking: walking && approaching > 0.5, travel: -(pan + guideX))
                    if moment == .complete {
                        let arrival = still ? 105 : 105 * (1 - pow(max(0, 1 - time / 0.78), 2))
                        actor("Finch", x: arrival - 41, y: 320, size: 133, t: time,
                              walking: !still && time < 0.76, travel: arrival)
                    }
                    actor("Pip", x: foot, y: 352, size: 160, t: time, walking: walking, travel: track.feet)
                    Canvas { g, _ in
                        g.cart(x: foot + 91, count: stall.rawValue, collecting: collected,
                               t: still ? 3 : time, stallX: target, rolling: walking)
                        g.foreground(pan: pan)
                        if !still && (moment == .cheer || moment == .complete) && time < 1.55 {
                            g.festoon(at: foot, t: time, finale: moment == .complete)
                        }
                    }
                    .frame(width: 480, height: 430)
                    .accessibilityHidden(true)
                    if moment == .explore {
                        targetButton(at: target, time: time)
                    }
                }
                .frame(width: 480, height: 430)
                .scaleEffect(scale, anchor: .topLeading)
                .offset(y: (bounds.size.height - 430 * scale) * 0.64)
            }
        }
        .clipped()
        .onChange(of: Mark(stall: stall, moment: moment)) { _ in
            let now = Date()
            let current = position(t: max(0, now.timeIntervalSince(start)), to: previous ?? destination)
            // Review opens distant missed questions directly.
            origin = abs(current.camera - destination.camera) <= 224 ? current : nil
            previous = destination
            start = now
        }
        .onAppear { previous = destination; start = Date() }
        .onChange(of: still) { _ in origin = nil }
    }

    private struct Mark: Equatable { let stall: Stall; let moment: MarketMoment }

    private func actor(_ name: String, x: CGFloat, y: CGFloat, size: CGFloat, t: Double, walking: Bool = false, travel: CGFloat = 0) -> some View {
        let pose: StoryPose
        if walking { pose = .walking }
        else if name == "Pip" && !still && (moment == .talk || moment == .point)
                    && (origin?.feet ?? destination.feet) < destination.feet && t > 0.72 && t < 1.15 { pose = .reach }
        else if (moment == .cheer || moment == .complete) && t < 1.28 { pose = .cheering }
        else if name == speaker { pose = moment == .point ? .pointing : .talking }
        else if moment == .think { pose = .thinking }
        else if speaker == nil && name == stall.guide {
            switch moment {
            case .talk, .cover: pose = t < 5.5 ? .talking : .idle
            case .point, .explore: pose = .pointing
            default: pose = .idle
            }
        } else { pose = .idle }

        return ZStack {
            Ellipse().fill(ink(0x74402B).opacity(0.24)).frame(width: size * 0.72, height: size * 0.11)
                .offset(y: size * 0.42)
            StoryActor(name: name, pose: pose, time: t + (name == "Pip" ? 0 : 0.22),
                       facingRight: name == "Pip" || (name == "Finch" && moment == .complete),
                       walkDistance: travel / size)
        }
        .frame(width: size, height: size)
        .position(x: x, y: y - 0.41 * size)
        .accessibilityHidden(true)
    }

    private func targetButton(at x: CGFloat, time: Double) -> some View {
        Button(action: interact) {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image("MarketItem\(stall.rawValue + 1)").renderingMode(.original).resizable().scaledToFit()
                        .frame(width: 30, height: 30).padding(2)
                        .background(.white, in: Circle()).accessibilityHidden(true)
                    Text(stall.name).fontWeight(.heavy)
                }
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 17).frame(height: 48)
                .background(ink(0x144E3F), in: Capsule())
                .overlay(Capsule().stroke(.white, lineWidth: 4))
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 21, weight: .heavy)).foregroundStyle(.white)
                    .offset(y: -5)
            }
            .shadow(color: ink(0x123530).opacity(0.3), radius: 4, y: 3)
            .offset(y: 3 * sin(4 * time))
            .frame(width: 190, height: 206, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Walk to the \(stall.name.lowercased())")
        .accessibilityIdentifier("market.target")
        .position(x: x, y: 188)
    }
}

private func ink(_ value: Int) -> Color {
    Color(red: Double(value >> 16) / 255,
          green: Double((value >> 8) & 255) / 255,
          blue: Double(value & 255) / 255)
}

private extension GraphicsContext {
    func panel(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Int, _ corner: CGFloat = 0) {
        fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: corner), with: .color(ink(color)))
    }

    func spot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Int, height: CGFloat? = nil) {
        let h = height ?? r
        fill(Path(ellipseIn: CGRect(x: x-r, y: y-h, width: 2*r, height: 2*h)), with: .color(ink(color)))
    }

    func shape(_ points: [(CGFloat, CGFloat)], _ color: Int) {
        var p = Path()
        p.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        p.closeSubpath()
        fill(p, with: .color(ink(color)))
    }

    func arc(_ x: CGFloat, _ y: CGFloat, _ cx: CGFloat, _ cy: CGFloat, _ tx: CGFloat, _ ty: CGFloat,
             _ color: Int, _ width: CGFloat) {
        var p = Path()
        p.move(to: CGPoint(x: x, y: y))
        p.addQuadCurve(to: CGPoint(x: tx, y: ty), control: CGPoint(x: cx, y: cy))
        stroke(p, with: .color(ink(color)), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}

private extension GraphicsContext {
    // The rising headland and the moving boat sit behind the windows, so they scroll slower.
    func harbor(pan: CGFloat, time: Double) {
        let backdrop = Gradient(colors: [ink(0x73CBCF), ink(0xD8EEE1), ink(0xFFF1BD)])
        fill(Path(CGRect(x: 0, y: 0, width: 480, height: 228)),
             with: .linearGradient(backdrop, startPoint: .zero, endPoint: CGPoint(x: 0, y: 188)))
        let sun = 387 - pan * 0.05
        spot(sun, 104, 26, 0xFFFADA)
        for i in 0..<5 {
            let cx = CGFloat(i) * 175 - pan * 0.1 + 6 * sin(0.4 * time)
            let cy: CGFloat = i.isMultiple(of: 2) ? 116 : 89
            spot(cx, cy, 49, 0xFFFBE8, height: 8)
            spot(cx - 13, cy - 10, 21, 0xFFFBE8)
            spot(cx + 12, cy - 7, 16, 0xFFFBE8)
        }
        for i in 0..<5 {
            let x = CGFloat(i) * 205 - pan * 0.15
            shape([(x-143,184), (x-36,131), (x+4,148), (x+45,121), (x+146,184)], 0x92C1B0)
        }
        panel(0, 170, 480, 65, 0x46B1B7)
        panel(0, 170, 480, 3, 0xB9EBCE)
        for n in 0..<15 {
            let x = CGFloat(n * 93 % 480) + 6 * sin(time + CGFloat(n))
            let y = CGFloat(174 + n * 13 % 27)
            panel(x, y, 7 + CGFloat(n % 6) * 3, 1.8, 0xA5E3D1, 1)
        }
        let rock = 126 - (pan * 0.26).truncatingRemainder(dividingBy: 460)
        for x in [rock, rock + 460] {
            shape([(x-68,177),(x-29,156),(x+30,149),(x+71,177)], 0x3C8171)
            for i in 0..<5 {
                let p = x - 42 + CGFloat(i) * 9
                shape([(p-7,165), (p,147 - CGFloat(i * 11 % 17)), (p+8,165)], 0x24675C)
            }
            shape([(x-11,160), (x-6,117), (x+6,117), (x+12,160)], 0xFFF3CC)
            panel(x-8, 129, 16, 10, 0xE36345)
            panel(x-10, 109, 20, 12, 0x25565A, 1)
            panel(x-6, 111, 12, 7, 0xFFDD74)
            shape([(x-14,109), (x,98), (x+14,109)], 0xCF4E3D)
            panel(x-3, 148, 6, 11, 0x265757, 2)
            panel(x-31, 180, 52, 2, 0xDAEFC8, 1)
            let boat = x + 193 + 13 * sin(time * 0.25)
            let yy = 179 + 1.7 * sin(2 * time)
            shape([(boat-25,yy), (boat+25,yy), (boat+18,yy+10), (boat-17,yy+10)], 0xCA5644)
            shape([(boat-4, yy-41), (boat-4, yy-3), (boat-24, yy-3)], 0xFFFFE9)
            shape([(boat, yy-36), (boat+23, yy-4), (boat, yy-3)], 0xFFDC75)
        }
    }

    func shop(pan: CGFloat) {
        panel(0, 199, 480, 31, 0x2E7162)
        panel(0, 195, 480, 7, 0xDBA360)
        panel(0, 195, 480, 3, 0xFFE8A5)
        panel(0, 225, 480, 6, 0x29584E)
        let windowOffset = pan.truncatingRemainder(dividingBy: 448)
        for k in 0...2 {
            let x = 14 + CGFloat(k * 448) - windowOffset
            panel(x, 0, 19, 197, 0x367062)
            panel(x+3, 0, 4, 194, 0x71A486)
            var glass = self
            glass.opacity = 0.18
            glass.shape([(x+98, 64),(x+128,64),(x+44,195),(x+21,195)],0xFFFFFF)
            glass.shape([(x+134,64),(x+146,64),(x+62,195),(x+52,195)],0xFFFFFF)
            // Copper pendant lights and pennants above each set of bays.
            arc(x,56,x+225,119,x+448,56,0x356357,3)
            let flags = [0xE3664A, 0xFFBF46, 0x499283, 0xEF8961]
            for f in 0..<10 {
                let u = CGFloat(f) / 10 + 0.05
                let y = 56 + 126 * u * (1-u)
                let xx = x + u*448
                shape([(xx-12,y-2),(xx+12,y-2),(xx,y+20)],flags[f % flags.count])
            }
            for xLamp in [x+32, x+405] {
                panel(xLamp-2, 27, 4, 72, 0x664733)
                spot(xLamp, 105, 10, 0xFFF1A1)
                panel(xLamp-6, 77, 12, 13, 0x3A5D52, 4)
                shape([(xLamp-25,104),(xLamp-10,85),(xLamp+10,85),(xLamp+25,104)],0x216358)
                panel(xLamp-26, 101, 52, 5, 0x163F39, 2)
            }
        }
        panel(0, 0, 480, 46, 0xA34532)
        for i in 0..<18 {
            let x = CGFloat(i * 32) - pan.truncatingRemainder(dividingBy: 64)
            let even = i.isMultiple(of: 2)
            panel(x,-12,32,66,even ? 0xDC5E42 : 0xFFF2D7,13)
            panel(x,-12,32,60,even ? 0xFA7955 : 0xFFF9E9,12)
        }
        panel(0, 0, 480, 8, 0xE4A15F)
        // Perspective tile seams and a broad strip of reflected sunlight.
        panel(0,231,480,199,0xFFF0C9)
        let floor = [231.0, 253, 283, 321, 369, 430]
        for row in 0..<5 {
            let y = floor[row], bottom = floor[row+1]
            let a = 46 + Double(row) * 6, b = a + 6
            for n in -7...7 {
                let column = Double(n) - pan.truncatingRemainder(dividingBy: 136) / 68
                if (n+row).isMultiple(of: 2) {
                    let l = 240 + column * a, r = 240 + column * b
                    shape([(l,y),(l+a,y),(r+b,bottom),(r,bottom)], 0xF3D89F)
                }
            }
        }
        var lit = self
        lit.opacity = 0.26
        lit.shape([(0,295),(480,236),(480,271),(0,362)],0xFFFFFF)
    }
}


private extension GraphicsContext {
    func counter(_ item: Stall, at x: CGFloat, highlight: Bool, time: Double, progress: CGFloat) {
        var g = self
        g.translateBy(x: x, y: 0)
        var shadow = g
        shadow.opacity = 0.22
        shadow.spot(0, 284, 96, 0x663F2C, height: 13)
        let checkout = item == .receipt || item == .register
        g.panel(-84, 224, 168, 64, 0x784D36, 11)
        g.panel(-81, 228, 162, 53, checkout ? 0x34685A : 0xC27D4F, 9)
        for n in -3...3 { g.panel(CGFloat(n * 22)-8, 230, 18, 47, checkout ? 0x42806C : 0xD89562, 3) }
        g.panel(-93, 216, 186, 23, 0x8F5336, 7)
        g.panel(-93, 213, 186, 18, 0xF8BE76, 6)
        g.panel(-89, 214, 177, 5, 0xFFE2A0, 2)
        if highlight {
            var aura = g
            aura.opacity = 0.72 + 0.18 * sin(3.1 * time)
            aura.spot(0, 208, 76, 0xFFF9BE, height: 49)
            aura.stroke(Path(ellipseIn: CGRect(x: -77, y: 158, width: 154, height: 100)),
                        with: .color(.white), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [7, 9]))
        }
        switch item {
        case .apples, .oranges, .jam, .honey, .bread:
            for n in -1...1 {
                g.good(item, x: CGFloat(n * 32), y: 192, scale: 0.92)
            }
            for n in 0..<4 {
                g.good(item, x: CGFloat(n * 33) - 49, y: 215, scale: 1)
            }
            g.shape([(-75,220),(75,220),(65,252),(-65,252)], 0x8D482D)
            g.panel(-74, 220, 148, 11, 0xEFA951, 4)
            g.panel(-70, 235, 140, 11, 0xDC853C, 3)
            g.panel(-61, 219, 9, 31, 0xA86235, 2)
            g.panel(52, 219, 9, 31, 0xA86235, 2)
            g.panel(-19, 227, 38, 7, 0x753B21, 3)
        case .scale:
            g.panel(-31, 187, 62, 48, 0x245D51, 12)
            g.panel(-43, 228, 86, 12, 0x2C8474, 6)
            g.spot(0, 210, 25, 0x3BA993)
            g.spot(0, 210, 20, 0xFFF6CE)
            for n in -2...2 {
                let a = CGFloat(n) * 0.75
                g.spot(15 * sin(a), 210 - 15 * cos(a), 1.8, 0x396058)
            }
            let angle = -0.86 + 1.65 * progress + 0.38 * sin(progress * 2 * .pi)
            let dx = 13 * sin(angle), dy = 13 * cos(angle)
            g.arc(0,210, dx / 2,210 - dy / 2, dx,210 - dy, 0xD24934, 3)
            g.spot(0,210,4,0x975428)
            g.good(.apples, x: -11, y: 178, scale: 0.7)
            g.good(.oranges, x: 10, y: 178, scale: 0.7)
            g.shape([(-47,180),(47,180),(34,193),(-34,193)],0x426869)
            g.panel(-47, 179, 94, 5, 0xC6E4DA, 2)
        case .receipt:
            g.panel(-37, 167, 74, 81, 0x865832, 7)
            g.panel(-30, 173, 60, 69, 0xFFFFEC, 2)
            g.panel(-17, 163, 34, 14, 0x257666, 5)
            for n in 0..<5 {
                let y = CGFloat(n * 9 + 184)
                g.panel(-23, y, 23 + CGFloat(n % 2)*6, 4, 0x789886, 2)
                g.panel(13, y, 11, 4, 0x789886, 2)
            }
            g.panel(-24,231,48,4,0xE57E48,2)
            g.checked(x: 19, y: 223, progress: progress)
        case .register:
            g.panel(-47, 177, 94, 64, 0x185B52, 10)
            g.panel(-34, 159, 68, 35, 0x237A69, 7)
            g.panel(-27, 165, 54, 22, 0x133D36, 4)
            for n in 0..<6 {
                let x = CGFloat(n * 7) - 20
                let h = CGFloat(5 + ((n + 1) * 8) % 10)
                g.panel(x, 182 - h, 5, h, 0xA6E788, 1)
            }
            g.panel(-51, 191, 102, 48, 0x49A688, 7)
            for row in 0...1 {
                for n in 0..<5 {
                    g.panel(CGFloat(n*17)-40, CGFloat(row*11)+197, 13, 8,
                            n == 4 ? 0xFFCE66 : 0xFFFAE6, 2)
                }
            }
            let drawer = 18 * sin(.pi * progress)
            g.panel(-49, 221, 98, drawer + 9, 0x153F3A, 3)
            for n in -2...2 {
                g.spot(CGFloat(n * 16), 226 + drawer / 2, 6, 0xFFD572, height: 4)
            }
            g.panel(-51,223 + drawer,102,19,0x276959,5)
            g.panel(-14,227 + drawer,28,6,0xFFDC76,3)
            g.checked(x: 35, y: 172, progress: progress)
        }
        if highlight {
            for n in 0..<6 {
                let a = CGFloat(n) * 1.047 + time * 0.42
                g.star(x: 95*cos(a), y: 208 + 57*sin(a), size: 5 + 3*sin(a*4), color: 0xFFFEDE)
            }
        }
    }

    func checked(x: CGFloat, y: CGFloat, progress: CGFloat) {
        guard progress > 0 else { return }
        var g = self
        let zoom = progress + 0.62 * sin(.pi * progress)
        g.translateBy(x: x, y: y)
        g.scaleBy(x: zoom, y: zoom)
        g.spot(0, 0, 17, 0xFFFEEE)
        g.spot(0, 0, 14, 0x217154)
        g.arc(-7, 0, -4, 3, -2, 5, 0xFFFFFF, 4)
        g.arc(-2, 5, 3, -1, 7, -5, 0xFFFFFF, 4)
    }

    func good(_ item: Stall, x: CGFloat, y: CGFloat, scale: CGFloat) {
        var g = self
        g.translateBy(x: x, y: y)
        g.scaleBy(x: scale, y: scale)
        switch item {
        case .apples, .oranges:
            let apple = item == .apples
            g.spot(0, 2, 17, apple ? 0xAC3833 : 0xDC7124)
            g.spot(-1, -1, 16, apple ? 0xF35344 : 0xFFA52D)
            g.spot(-8, -6, 4, apple ? 0xFFAA83 : 0xFFE18C, height: 3)
            g.arc(0,-13, -2,-18, 0,-21, 0x673E20, 3)
            g.shape([(0,-15),(3,-22),(16,-23),(11,-15),(5,-14)], 0x267754)
        case .jam, .honey:
            let jam = item == .jam
            g.panel(-15,-13,30,29,jam ? 0x843257 : 0xB96529,6)
            g.panel(-14,-12,28,24,jam ? 0xD04E66 : 0xFFAF22,6)
            g.panel(-13,-18,26,7,0xFFDD91,2)
            g.panel(-11,-8,4,13,0xFFE0A2,2)
            g.panel(-6,-5,18,13,0xFFF2D8,4)
            g.spot(3,1,4,jam ? 0xB52954 : 0xE6821B)
        case .bread:
            g.rotate(by: .degrees(-16))
            g.panel(-12,-28,24,47,0xBC612C,11)
            g.panel(-11,-29,22,43,0xF5B84D,11)
            for n in 0...2 {
                let v = CGFloat(n*10)-18
                g.arc(-4,v,0,v-3,6,v-4,0xFFEDAF,4)
            }
        default: break
        }
    }

    func star(x: CGFloat, y: CGFloat, size: CGFloat, color: Int) {
        var g = self
        g.translateBy(x: x, y: y)
        g.scaleBy(x: size, y: size)
        g.shape([(0,-1),(0.25,-0.24),(0.8,0),(0.25,0.24),(0,1),(-0.25,0.24),(-0.8,0),(-0.25,-0.24)], color)
    }
}


private extension GraphicsContext {
    func cart(x: CGFloat, count: Int, collecting: Bool, t: Double, stallX: CGFloat, rolling: Bool) {
        var g = self
        g.translateBy(x: x, y: rolling ? 1.3 * sin(18 * t) : 0)
        var shade = g
        shade.opacity = 0.2
        shade.spot(0,354,44,0x684330,height:6)
        for dx in [-23.0, 24.0] {
            g.spot(dx,347,8,0x2C4B43)
            g.spot(dx,347,3,0xB6C7BD)
        }
        g.arc(-30,337,0,339,28,337,0x314D44,6)
        g.arc(-52,295,-42,300,-31,338,0x314D44,6)
        g.panel(-63,290,20,8,0xE85E3D,4)
        g.panel(-34,300,71,26,0xC46929,4)
        // Start with the three apples from home. Each new apple has its own flight
        // into the cart. The next aisle packs the fruit tighter to make room.
        for n in 0..<9 {
            let column = CGFloat(n % 3) - 1
            let row = CGFloat(n / 3)
            if count > 0 {
                g.good(.apples, x: -21 + column * 7, y: 300 - row * 6, scale: 0.23)
            } else if n < 3 {
                g.good(.apples, x: column * 22, y: 294, scale: 0.59)
            } else if collecting {
                let p = max(0, min(1, (t - CGFloat(n - 3) * 0.1) / 0.5))
                let fx = (stallX - x + 32 * column) * (1-p) + column * 22 * p
                let fy = 198 + (97 - row * 17) * p - 63 * sin(p * .pi)
                g.good(.apples, x: fx, y: fy, scale: 0.59 + 0.36 * sin(p * .pi))
            }
        }
        let goods: [Stall] = [.oranges, .jam, .honey, .bread]
        for (i, item) in goods.enumerated() {
            let final = CGFloat(i * 13) - 6
            let y: CGFloat = i.isMultiple(of: 2) ? 303 : 295
            if item.rawValue < count {
                g.good(item, x: final, y: y, scale: 0.68)
            } else if item.rawValue == count && collecting {
                let p = min(1, t / 0.58)
                let fx = (stallX - x) * (1-p) + final * p
                let fy = 199 + (y-199) * p - 82 * sin(p * .pi)
                g.good(item, x: fx, y: fy, scale: 0.68 + 0.7 * sin(p * .pi))
            }
        }
        g.shape([(-41,302),(45,302),(33,335),(-31,335)],0xE98B31)
        g.panel(-42,302,89,8,0xFFD471,3)
        for i in -3...3 { g.panel(CGFloat(i*9)-2,314,5,15,0xFFD471,2.5) }
    }

    func foreground(pan: CGFloat) {
        let parallax = (pan * 1.24).truncatingRemainder(dividingBy: 448)
        for i in 0...2 {
            let x = CGFloat(i) * 448 - parallax
            panel(x-82,397,164,55,0x9A5535,7)
            panel(x-84,392,168,8,0xF2AF50,4)
            for j in -2...2 {
                let xx = x + CGFloat(j)*31
                let yy = CGFloat(j.isMultiple(of: 2) ? 399 : 408)
                spot(xx,yy,20,0x366E4E)
                spot(xx,yy-5,16,0x64994E)
                spot(xx-7,yy-12,10,0xA7BC53)
                spot(xx+10,yy-8,11,0x85AB4F)
            }
            panel(x-84,411,168,26,0xCB7840,6)
            panel(x-81,413,162,5,0xF1A053,2)
        }
    }

    func festoon(at x: CGFloat, t: Double, finale: Bool) {
        let p = CGFloat(t / 1.55)
        var g = self
        g.opacity = min(1, (1 - p) * 3)
        let colors = [0xFFCA41,0xFFFFF0,0xFF8056,0x5DD6AE]
        for i in 0..<(finale ? 32 : 12) {
            let a = CGFloat(i) * 2.4
            let r = 46 + (finale ? 198 : 85) * sqrt(p)
            g.star(x: x + cos(a) * r, y: 256 + 0.6*r*sin(a) - 110*sin(p * .pi),
                   size: 6 + CGFloat(i % 6), color: colors[i % colors.count])
        }
    }
}
