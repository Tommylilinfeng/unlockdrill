import SwiftUI

extension Color {
    static let quietInk = Color(red: 0.32, green: 0.38, blue: 0.35)
    static let pine = Color(red: 0.10, green: 0.32, blue: 0.24)
    static let fern = Color(red: 0.13, green: 0.42, blue: 0.30)
    static let mintPaper = Color(red: 0.90, green: 0.95, blue: 0.88)
    static let sand = Color(red: 1, green: 0.95, blue: 0.82)
    static let ink = Color(red: 0.12, green: 0.20, blue: 0.17)
    static let line = Color(red: 0.84, green: 0.89, blue: 0.85)
    /// Style guide error red (#B3261E); always paired with an icon and text.
    static let alert = Color(red: 0.70, green: 0.15, blue: 0.12)
}

/// A chunky button with a darker lip underneath that it presses down into.
struct ChunkyButtonStyle: ButtonStyle {
    var prominent = true
    var tint: Color = .evergreen
    var lip: Color = .pine
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var still
    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: 16)
        configuration.label
            // The same forward button can receive a new title while its press
            // springs back. Only the button moves, never the old and new text.
            .contentTransition(.identity)
            .transaction { $0.animation = nil }
            .font(.system(.headline, design: .rounded).weight(.heavy)).multilineTextAlignment(.center)
            .foregroundStyle(enabled ? (prominent ? Color.white : Color.pine) : Color.quietInk)
            .padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: .infinity, minHeight: 52)
            .background(shape.fill(enabled ? (prominent ? tint : Color.white) : Color.line.opacity(0.7)))
            .overlay { if !prominent { shape.strokeBorder(Color.line, lineWidth: 2) } }
            .background(shape.fill(prominent && enabled ? lip : Color.line).offset(y: down || !enabled ? 0 : 5))
            .offset(y: down ? 4 : 0).padding(.bottom, 4)
            .animation(still ? nil : .easeOut(duration: 0.08), value: down)
            .contentShape(shape)
    }
}

struct TrailAction: View {
    let label: String
    var icon = "arrow.right"
    var prominent = true
    let action: () -> Void
    @Environment(\.accessibilityReduceTransparency) private var solid
    var body: some View {
        let button = Button(action: action) {
            HStack {
                Text(label).font(.headline)
                Image(systemName: icon).font(.subheadline.weight(.bold)).accessibilityHidden(true)
            }.frame(maxWidth: .infinity).padding(.vertical, 10)
        }.controlSize(.large)
        if #available(iOS 26.0, *), !solid {
            // White label set explicitly: screens set an ink foreground that would otherwise win.
            if prominent { button.buttonStyle(.glassProminent).tint(.fern).foregroundStyle(.white) }
            else { button.buttonStyle(.glass).foregroundStyle(Color.pine) }
        } else if prominent { button.buttonStyle(.borderedProminent).tint(.fern).foregroundStyle(.white) }
        else { button.buttonStyle(.bordered).tint(.pine) }
    }
}

struct Stamp: View {
    let name: String
    var size: CGFloat = 52
    var body: some View {
        Image(name).renderingMode(.original).resizable().scaledToFit().frame(width: size, height: size).accessibilityHidden(true)
    }
}

struct Guide: View {
    let name: String
    var size: CGFloat
    var react = true
    @State private var settled = false
    @State private var waving = false
    @Environment(\.accessibilityReduceMotion) private var still
    var body: some View {
        Group {
            if name == "Pip" && react && !still {
                ZStack {
                    Stamp(name: "PipBody", size: size)
                    Stamp(name: "PipWave", size: size)
                        .rotationEffect(.degrees(waving ? -18 : 0), anchor: UnitPoint(x: 220/320, y: 148/320))
                }.task {
                    for _ in 0..<2 {
                        guard !Task.isCancelled else { return }
                        withAnimation(.easeInOut(duration: 0.16)) { waving = true }
                        try? await Task.sleep(nanoseconds: 180_000_000)
                        withAnimation(.easeInOut(duration: 0.18)) { waving = false }
                        try? await Task.sleep(nanoseconds: 200_000_000)
                    }
                }
            } else { Stamp(name: name, size: size) }
        }
            .rotationEffect(.degrees(still || settled || !react ? 0 : -7))
            .offset(y: still || settled || !react ? 0 : 7)
            .onAppear {
                if still || !react { settled = true }
                else { withAnimation(.interpolatingSpring(stiffness: 165, damping: 9)) { settled = true } }
            }
    }
}

struct TrailScene: View {
    var party = true
    var guide = "Pip"
    var body: some View {
        GeometryReader { geo in
            let w = min(geo.size.width, geo.size.height * 1.65)
            ZStack {
                Image("TrailIsland").resizable().scaledToFit().frame(width: w, height: geo.size.height)
                if party {
                    Guide(name: "Dot", size: w * 0.24).offset(x: -w * 0.29, y: w * 0.12)
                    Guide(name: "Finch", size: w * 0.25).offset(x: w * 0.28, y: w * 0.07)
                }
                Guide(name: guide, size: w * (party ? 0.46 : 0.49)).offset(y: w * 0.07)
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }.accessibilityHidden(true)
    }
}

struct OptionRow: View {
    let title: String
    let detail: String
    var art: String?
    var symbol: String?
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 13) {
                if let art { Stamp(name: art, size: 52) }
                if let symbol { Image(systemName: symbol).font(.title2).foregroundStyle(Color.pine).frame(width: 42) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.subheadline).foregroundStyle(Color.quietInk)
                }
                Spacer(minLength: 2)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle").foregroundStyle(selected ? Color.fern : .line)
            }.padding(14).frame(minHeight: 66)
                .background(selected ? Color.mintPaper : Color.white, in: RoundedRectangle(cornerRadius: 21))
                .overlay(RoundedRectangle(cornerRadius: 21).stroke(selected ? Color.fern : .line, lineWidth: selected ? 2 : 1))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? [.isSelected] : [])
    }
}

struct ChoiceRow: View {
    let choice: Item.Choice
    let action: () -> Void
    var body: some View {
        Button(action: action) {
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
}

struct AnswerPanel: View {
    let item: Item
    let pick: String
    var reviewing = false
    var body: some View {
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
    }
}

struct FieldTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.system(.largeTitle, design: .rounded).weight(.heavy))
            .foregroundStyle(Color.ink).frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}


struct TrailPress: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var still
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !still ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(still ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// System haptics, which already follow the person's Settings › Sounds & Haptics choice.
enum Haptics {
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func error() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
}

struct LessonMeter: View {
    let value: Int
    let total: Int
    var tint: Color = .clover
    @Environment(\.accessibilityReduceMotion) private var still
    var body: some View {
        GeometryReader { geo in
            let fraction = min(1, CGFloat(value) / CGFloat(max(total, 1)))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.line)
                Capsule().fill(tint)
                    .overlay(alignment: .top) {
                        Capsule().fill(.white.opacity(0.36)).frame(height: 4)
                            .padding(.horizontal, 6).padding(.top, 2)
                    }
                    .frame(width: geo.size.width * fraction).clipped()
                    .animation(still ? nil : .easeOut(duration: 0.23), value: fraction)
            }
        }.frame(height: 16).accessibilityElement(children: .ignore)
            .accessibilityValue("\(value) of \(total)")
    }
}
