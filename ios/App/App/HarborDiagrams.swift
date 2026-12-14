import SwiftUI

/// One small visual model per worked example. The adjacent equation and note
/// carry the same information in live, scalable text.
struct HarborDiagram: View {
    let lesson: Int
    let chapter: Int
    let step: Int
    let motion: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let animated = motion && !reduceMotion
        Canvas { context, size in
            // Allow for the ascenders and descenders on the edge labels.
            let scale = min(size.width / 300, size.height / 60)
            context.translateBy(x: (size.width - 300 * scale) / 2, y: (size.height - 52 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            HarborSketch(g: context, step: step).draw(lesson, chapter)
        }
        .frame(maxWidth: 320).frame(height: 60)
        // Update one canvas in place. Crossfading separate canvases briefly
        // printed two different values on the same marks.
        .scaleEffect(animated && step == 2 ? 1.03 : 1)
        .animation(animated ? .easeOut(duration: 0.2) : nil, value: step)
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct HarborSketch {
    let g: GraphicsContext
    let step: Int

    func draw(_ lesson: Int, _ chapter: Int) {
        switch lesson {
        case 3: bakery(chapter)
        case 4: kites(chapter)
        case 5: fair(chapter)
        case 6: ferry(chapter)
        case 7: festival(chapter)
        default: break
        }
    }

    private func label(_ text: String, _ x: CGFloat, _ y: CGFloat, _ color: Color = .pine) {
        let title = Text(text).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(color)
        g.draw(title, at: CGPoint(x: x, y: y))
    }

    private func line(_ x: CGFloat, _ y: CGFloat, _ u: CGFloat, _ v: CGFloat,
                      _ color: Color = .fern, _ width: CGFloat = 2) {
        var path = Path()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: u, y: v))
        g.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
                     _ fill: Color = .white, border: Color = .clear, radius: CGFloat = 6) {
        let path = Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius)
        g.fill(path, with: .color(fill))
        g.stroke(path, with: .color(border), lineWidth: 1.5)
    }

    private func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ fill: Color = .fern) {
        let circle = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
        g.fill(circle, with: .color(fill))
    }

    private func badge(_ text: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, active: Bool = true) {
        box(x - width / 2, y - 11, width, 22, active ? .fern : .white, radius: 10)
        label(text, x, y, active ? .white : .pine)
    }

    private func bakery(_ chapter: Int) {
        switch chapter {
        case 0:
            // Each tray is a tenth of the batch. The first three get the jam.
            for i in 0..<10 {
                let x = 7 + CGFloat(i) * 29
                let jam = step > 0 && i < 3
                box(x, 3, 25, 22, jam ? .mintPaper : .white, border: jam ? .fern : .line)
                for bun in 0..<8 {
                    dot(x + 5 + CGFloat(bun % 4) * 5, 11 + CGFloat(bun / 4) * 6,
                        2.1, jam && step == 2 ? .pine : .quietInk.opacity(0.78))
                }
            }
            if step == 0 { label("10 trays of 8 buns", 150, 40) }
            else {
                label(step == 1 ? "3 trays" : "24 swirls", 48, 40)
                label("7 plain trays", 195, 40)
            }
        case 1:
            let labels = [step == 0 ? "t trays" : "3 trays", "6 each", "2 extra", step == 2 ? "20 rolls" : "? rolls"]
            for i in 0..<4 {
                let x = 39 + CGFloat(i) * 74
                badge(labels[i], x, 26, 59, active: step == 2 || (step == 1 ? i == 0 : i == 1))
                if i < 3 { label(["×", "+", "→"][i], x + 37, 26) }
            }
        default:
            for i in 0..<5 {
                let extra = i == 4
                let x = CGFloat(i) * 55 + 40
                badge(extra && step == 0 ? "?" : "10", x, 15, 50, active: !extra || step > 0)
            }
            if step == 2 { label("5 groups of 10 buns", 150, 41) }
            else {
                label("Original order", 122, 41)
                label("Extra", 260, 41)
            }
        }
    }

    private func kites(_ chapter: Int) {
        if chapter == 1 {
            badge(step == 0 ? "Sum −7" : "x − 2", 78, 13, 116)
            badge(step == 0 ? "Product 10" : "x − 5", 222, 13, 116)
            if step < 2 {
                label(step == 0 ? "Find one pair for both clues" : "Either factor can be zero", 150, 41)
            } else {
                label("Root 2", 78, 41)
                label("Root 5", 222, 41)
            }
            return
        }

        let patch = chapter == 0
        let columns = patch ? 8 : 6
        let rows = patch ? 3 : 4
        let unit: CGFloat = patch ? 12 : 9
        let w = CGFloat(columns) * unit
        let h = CGFloat(rows) * unit
        let x = 150 - w / 2
        let solved = step == 2
        box(x, 15, w, h, solved ? .mintPaper : .white, radius: 0)
        if solved {
            for i in 1..<columns {
                let u = x + CGFloat(i) * unit
                line(u, 15, u, 51, .fern, 1)
            }
            for i in 1..<rows {
                let v = 15 + CGFloat(i) * unit
                line(x, v, x + w, v, .fern, 1)
            }
        }
        let rect = CGRect(x: x, y: 15, width: w, height: h)
        g.stroke(Path(rect), with: .color(.pine), lineWidth: patch && step == 1 ? 3 : 1.5)
        label(patch ? "8 cm" : solved ? "6 ft" : "x + 2", 150, 7)
        label(patch ? "3 cm" : solved ? "4 ft" : "x", x - 28, 33)
        let action = patch ? ["Patch", "Ribbon", "Fabric"] : ["Width?", "Area 24", "24 tiles"]
        badge(action[step], 249, 30, 79)
    }

    private func fair(_ chapter: Int) {
        if chapter == 0 {
            for row in 0..<3 {
                let count = step == 0 ? 6 + 2 * row : 8
                let y = CGFloat(row) * 17 + 9
                label(String(count), 28, y)
                for i in 0..<count {
                    box(47 + CGFloat(i) * 15, y - 6, 12, 12, .fern, radius: 3)
                }
            }
            badge(["3 lines", "Even lines", "24 total"][step], 249, 26, 91)
            return
        }

        // A column holds four pin buyers or five festival guests.
        let pins = chapter == 1
        let rows = pins ? 4 : 5
        for col in 0..<10 {
            let split: CGFloat = !pins && step == 0 && col >= 2 ? 12 : 0
            let x = 17 + CGFloat(col) * 16 + split
            let full = pins ? col < 3 : (col == 0 || col == (step == 2 ? 1 : 2))
            for row in 0..<rows {
                let y = CGFloat(row) * 10 + (pins ? 11 : 6)
                dot(x, y, 4.2, full ? .fern : .white)
                if !full { dot(x, y, 1.3, .quietInk) }
            }
        }
        let caption = pins ? ["12 of 40", "3 of 10", "30%"] : ["5 + 5 seats", "50 guests", "1 in 5"]
        badge(caption[step], 238, 26, 108)
    }

    private func ferry(_ chapter: Int) {
        switch chapter {
        case 0:
            for i in 0..<6 {
                let x = CGFloat(i) * 33 + 21
                let big = step == 2 && i >= 3
                box(x - 14, big ? 5 : 22, 28, big ? 41 : 24, .white, border: .fern)
                if step > 0 {
                    dot(x, 34, 6)
                    if i >= 3 { dot(x, step == 2 ? 16 : 10, 6, .pine) }
                } else { label("?", x, 34) }
            }
            badge(["6 crates", "9 lamps", "3 big"][step], 251, 26, 81)
        case 1:
            let marks = ["0", "30 min", "1 h", "1.5 h"]
            line(27, 26, 273, 26, .white, 6)
            line(27, 26, step == 1 ? 191 : 273, 26, .fern, 5)
            for i in 0...3 {
                let x = 27 + CGFloat(i) * 82
                dot(x, 26, 5, .pine)
                label(marks[i], x, 8)
                if step == 2 || (step == 1 && i == 2) || (step == 0 && i == 3) {
                    label("\(6 * i) mi", x, 44)
                }
            }
        default:
            // Both bars share a scale of 12 points per mph.
            for i in 0..<(step == 0 ? 1 : 2) {
                let y: CGFloat = i == 0 ? 14 : 38
                let width: CGFloat = i == 0 ? 168 : 120
                label(i == 0 ? "With" : "Against", 34, y)
                box(71, y - 9, width, 18, .fern)
                label(i == 0 ? "14" : "10", 71 + width / 2, y, .white)
            }
            if step == 2 {
                line(215, 2, 215, 51, .ink)
                badge("12", 215, 34, 31)
            }
        }
    }

    private func festival(_ chapter: Int) {
        if chapter == 1 {
            line(20, 26, 280, 26, .quietInk)
            for i in 0...10 {
                let x = 20 + CGFloat(i) * 26
                line(x, 22, x, 30, .quietInk, 1)
            }
            dot(150, 26, 6, .pine)
            label("2", 150, 43)
            if step > 0 {
                line(150, 26, 280, 26, .fern, 4)
                label("5 steps", 215, 9)
                dot(280, 26, 6, .pine)
                label("7", 280, 43)
            }
            if step == 2 {
                line(20, 26, 150, 26, .fern, 4)
                label("5 steps", 85, 9)
                dot(20, 26, 6, .pine)
                label("−3", 20, 43)
            }
            return
        }

        // Five units of radius, drawn at 4.5 points per unit.
        let rim = Path(ellipseIn: CGRect(x: 127.5, y: 3.5, width: 45, height: 45))
        g.fill(rim, with: .color(.mintPaper))
        g.stroke(rim, with: .color(.fern), lineWidth: 2.5)
        if chapter == 0 {
            line(150, 26, 172.5, 26, step == 2 ? .pine : .quietInk, step == 2 ? 4 : 1.5)
            dot(150, 26, 4, .pine)
            badge(step == 0 ? "Center ?" : "(3, −2)", 61, 26, 90, active: step > 0)
            badge(step == 2 ? "Radius 5" : "Radius ?", 239, 26, 90, active: step == 2)
        } else {
            let pier: CGFloat = 39.5
            line(93, pier, 207, pier, .pine, 2.5)
            line(150, 26, 150, pier, .quietInk)
            if step >= 1 {
                line(150, 26, 168, pier, .fern)
                line(150, pier, 168, pier, .fern, 4)
            }
            dot(150, 26, 3, .pine)
            for x: CGFloat in [132, 168] { dot(x, pier, 4, .pine) }
            badge(["Pier", "3 down", "x = −2"][step], 52, 26, 80)
            badge(["y = 0", "4 across", "x = 6"][step], 248, 26, 80)
        }
    }
}
