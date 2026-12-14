import SwiftUI

/// Report every edit, including a partial order or a minus sign. StoryRun owns the
/// draft so opening a worked example does not discard the learner's work.
struct StoryExercises: View {
    let mode: HarborMode
    let item: Item
    let selection: String?
    let paused: Bool
    let choose: (String?) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var type

    private var motion: Bool { !paused && !reduceMotion }
    private var draft: String { selection ?? "" }

    var body: some View {
        Group {
            switch mode {
            case .number: keypad
            case .count: counter
            case .order, .pair: tiles
            case .choice: EmptyView() // Standard single choices are shared with Lesson 1.
            }
        }
        .buttonStyle(TrailPress())
    }

    private func edit(_ value: String) {
        guard value != draft else { return }
        Haptics.tap()
        choose(value.isEmpty ? nil : value)
    }

    // MARK: Whole numbers

    private var keypad: some View {
        VStack(spacing: 9) {
            let display = draft.replacingOccurrences(of: "-", with: "−")
            Text(display.isEmpty ? "Enter a number" : display)
                .font(.system(display.isEmpty ? .headline : .title2, design: .rounded).bold())
                .contentTransition(.identity)
                .monospacedDigit().foregroundStyle(Color.pine)
                .lineLimit(1).minimumScaleFactor(0.55)
                .padding(.horizontal, 12).frame(maxWidth: .infinity, minHeight: 48)
                .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityLabel("Your number")
                .accessibilityValue(display.isEmpty ? "Empty" : display)
                .accessibilityIdentifier("exercise.value")
            ForEach(0..<3) { row in
                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { column in
                        numberKey(String(3 * row + column))
                    }
                    numberKey(["minus", "0", "delete"][row])
                }
            }
        }
    }

    private func numberKey(_ key: String) -> some View {
        let erase = key == "delete"
        let sign = key == "minus"
        let shape = RoundedRectangle(cornerRadius: 13)
        let shortcut: KeyEquivalent = erase ? .delete : sign ? "-" : KeyEquivalent(Character(key))
        return Button {
            if erase {
                edit(String(draft.dropLast()))
            } else if sign {
                edit(draft.hasPrefix("-") ? String(draft.dropFirst()) : "-" + draft)
            } else if draft == "0" {
                edit(key)
            } else if draft == "-" && key == "0" {
                edit("0")
            } else if draft.filter(\.isNumber).count < 7 {
                edit(draft + key)
            }
        } label: {
            Group {
                if erase {
                    Image(systemName: "delete.left").resizable().scaledToFit()
                        .frame(width: 28, height: 24)
                }
                else { Text(sign ? "±" : key) }
            }
            .font(.system(.title3, design: .rounded).bold())
            .foregroundStyle(Color.pine)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(erase || sign ? Color.sand : .white, in: shape)
            .overlay(shape.strokeBorder(Color.line, lineWidth: 1.5))
            .background(shape.fill(Color.line).offset(y: 3))
            .contentShape(shape)
        }
        .disabled((erase && draft.isEmpty) || (sign && draft == "0"))
        .keyboardShortcut(shortcut, modifiers: [])
        .accessibilityLabel(erase ? "Delete last digit" : sign ? "Change sign" : key)
        .accessibilityIdentifier("exercise.key.\(key)")
    }

    // MARK: Collect a quantity

    private var supply: Supply { Supply(rawValue: item.id) ?? .token }
    private var count: Int { Int(draft) ?? 0 }

    private func collect(_ quantity: Int) {
        guard (0...12).contains(quantity) else { return }
        edit(quantity == 0 ? "" : String(quantity))
    }

    private var counter: some View {
        VStack(spacing: 10) {
            Text(supply.hint)
                .font(.system(.subheadline, design: .rounded).bold())
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Color.pine)
            VStack(spacing: 0) {
                ForEach(0..<2) { row in
                    HStack(spacing: 0) {
                        ForEach(1...6, id: \.self) { column in
                            let value = row * 6 + column
                            let filled = value <= count
                            Button { collect(value) } label: {
                                CollectionPiece(supply: supply, filled: filled)
                                    .frame(width: 39, height: 39)
                                    .scaleEffect(filled ? 1 : 0.82)
                                    .animation(motion ? .spring(response: 0.30, dampingFraction: 0.58)
                                        .delay(Double(value) * 0.014) : nil, value: filled)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Set quantity to \(value)")
                            .accessibilityAddTraits(value == count ? .isSelected : [])
                            .accessibilityIdentifier("exercise.count.\(value)")
                        }
                    }
                }
            }
            .padding(.vertical, 6)
            .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 19))
            HStack {
                countButton(increase: false)
                Text("\(count)")
                    .font(.system(.title, design: .rounded).weight(.heavy)).monospacedDigit()
                    .contentTransition(.identity).lineLimit(1).minimumScaleFactor(0.75)
                    .foregroundStyle(Color.pine).frame(maxWidth: .infinity)
                    .accessibilityLabel("Quantity")
                    .accessibilityValue("\(count) of 12")
                    .accessibilityAdjustableAction { direction in
                        switch direction {
                        case .increment: collect(count + 1)
                        case .decrement: collect(count - 1)
                        @unknown default: break
                        }
                    }
                countButton(increase: true)
            }
        }
    }

    private func countButton(increase: Bool) -> some View {
        Button { collect(count + (increase ? 1 : -1)) } label: {
            Image(systemName: increase ? "plus" : "minus")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(Color.pine)
                .frame(width: 66, height: 48)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 14))
                .contentShape(Rectangle())
        }
        .disabled(increase ? count == 12 : count == 0)
        .keyboardShortcut(increase ? .upArrow : .downArrow, modifiers: [])
        .accessibilityLabel(increase ? "Add one" : "Remove one")
        .accessibilityIdentifier(increase ? "exercise.plus" : "exercise.minus")
    }

    // MARK: Choose two or build a sequence

    private var ordered: Bool { mode == .order }
    private var selected: [String] { draft.map(String.init) }

    private func toggle(_ key: String) {
        var keys = selected
        if let index = keys.firstIndex(of: key) {
            keys.remove(at: index)
        } else if ordered || keys.count < 2 {
            keys.append(key)
        }
        edit((ordered ? keys : keys.sorted()).joined())
    }

    private var tiles: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Group {
                    if ordered {
                        Text(draft.isEmpty ? "Tap in order" : selected.map { item.text(for: $0) }.joined(separator: " → "))
                            .accessibilityIdentifier("exercise.sequence")
                    } else {
                        let layout = type >= .xxLarge
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 3))
                            : AnyLayout(HStackLayout(spacing: 8))
                        layout {
                            Text("Select both")
                            Text("\(selected.count) of 2")
                                .font(.subheadline.weight(.medium)).foregroundStyle(Color.quietInk)
                        }
                    }
                }
                .contentTransition(.identity)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 7)
                Button { edit("") } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 19, weight: .bold))
                        .frame(width: 48, height: 48).contentShape(Rectangle())
                }
                .disabled(draft.isEmpty)
                .accessibilityLabel("Reset selection")
                .accessibilityIdentifier("exercise.reset")
            }
            .font(.system(.headline, design: .rounded).bold()).foregroundStyle(Color.pine)
            .padding(.leading, 13).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 15))

            let columns = type >= .xxLarge ? 1 : 2
            Grid(horizontalSpacing: 10, verticalSpacing: 11) {
                ForEach(Array(stride(from: 0, to: item.choices.count, by: columns)), id: \.self) { start in
                    GridRow {
                        ForEach(item.choices.dropFirst(start).prefix(columns)) { option in
                            choiceTile(option)
                        }
                    }
                }
            }
            Text(ordered ? "Tap a tile again to take it out of the sequence." : "Tap a checkmark to change your pick.")
                .font(.footnote).foregroundStyle(Color.quietInk).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func choiceTile(_ option: Item.Choice) -> some View {
        let index = selected.firstIndex(of: option.key)
        let picked = index != nil
        let shape = RoundedRectangle(cornerRadius: 16)
        return Button { toggle(option.key) } label: {
            HStack(spacing: 7) {
                ZStack {
                    if let index {
                        Circle().fill(Color.fern)
                        if ordered { Text("\(index + 1)").font(.system(size: 15, weight: .heavy, design: .rounded)) }
                        else { Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)) }
                    } else { Circle().strokeBorder(Color.quietInk, lineWidth: 1.5) }
                }
                .frame(width: 24, height: 24).foregroundStyle(.white)
                .accessibilityHidden(true)
                Text(option.text)
                    .font(.system(.headline, design: .rounded).bold())
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(Color.ink)
            }
            // A longer sequence above can move this whole row. Animate only
            // the tile paint so the numeral and expression move together.
            .transaction { $0.animation = nil }
            .padding(10).frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background {
                shape.fill(picked ? Color.mintPaper : .white)
                    .overlay(shape.strokeBorder(picked ? Color.fern : Color.line, lineWidth: 2))
                    .background(shape.fill(picked ? Color.fern : Color.line).offset(y: 3))
                    .animation(motion ? .easeOut(duration: 0.16) : nil, value: picked)
            }
            .contentShape(shape)
        }
        .disabled(!ordered && selected.count == 2 && !picked)
        .accessibilityAddTraits(picked ? .isSelected : [])
        .accessibilityValue(ordered && picked ? "Position \((index ?? 0) + 1)" : "")
        .accessibilityHint(picked ? "Tap again to remove" : "")
        .accessibilityIdentifier("exercise.tile.\(option.key)")
    }
}

private enum Supply: String {
    case apple = "harbor-2-1", star = "harbor-3-1", row = "harbor-4-3"
    case guest = "harbor-5-6", crate = "harbor-6-2", lantern = "harbor-7-3", token

    var hint: String {
        switch self {
        case .apple: return "Tap to fill the apple basket"
        case .star: return "Tap to count almond stars"
        case .row: return "Tap to add rows of eight patches"
        case .guest: return "Tap to count parade guests"
        case .crate: return "Tap to load big crates"
        case .lantern: return "Tap to light lanterns"
        case .token: return "Tap to collect tokens"
        }
    }
}

private struct CollectionPiece: View {
    let supply: Supply
    let filled: Bool
    private let coral = Color(red: 0.93, green: 0.30, blue: 0.18)
    private let gold = Color(red: 1, green: 0.79, blue: 0.24)

    var body: some View {
        ZStack {
            switch supply {
            case .apple:
                Capsule().fill(Color.ink).frame(width: 3, height: 10).rotationEffect(.degrees(-15)).offset(y: -11)
                Ellipse().fill(Color.fern).frame(width: 14, height: 7).rotationEffect(.degrees(-30)).offset(x: 7, y: -13)
                ForEach([-1.0, 1.0], id: \.self) { side in
                    Ellipse().fill(coral)
                        .frame(width: 22, height: 28).rotationEffect(.degrees(13 * side)).offset(x: 5 * side, y: 4)
                }
                Capsule().fill(.white.opacity(0.78)).frame(width: 3, height: 8)
                    .rotationEffect(.degrees(24)).offset(x: -10, y: 0)
            case .star:
                Image("HarborProp3_1").resizable().scaledToFit()
            case .row:
                HStack(spacing: 0.5) {
                    ForEach(0..<8) { index in
                        RoundedRectangle(cornerRadius: 1).fill(index.isMultiple(of: 2) ? Color.fern : gold)
                            .frame(width: 4, height: 17)
                    }
                }
                .padding(.vertical, 2).overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.pine, lineWidth: 1))
            case .guest:
                Image(systemName: "person.fill").font(.system(size: 29)).foregroundStyle(Color.fern).offset(y: 3)
                Capsule().fill(coral).frame(width: 19, height: 5).offset(x: 2, y: -8)
                Capsule().fill(gold).frame(width: 12, height: 7).offset(y: -11)
            case .crate:
                Image("HarborProp6_1").resizable().scaledToFit()
            case .lantern:
                Image("HarborProp7_3").resizable().scaledToFit()
            case .token:
                Circle().fill(Trail.math.tint).offset(y: 2)
                Circle().fill(gold)
                Circle().strokeBorder(Trail.math.tint, lineWidth: 1.5).padding(4)
                Image(systemName: "star.fill").font(.system(size: 16)).foregroundStyle(Trail.math.tint)
            }
        }
        .compositingGroup().saturation(filled ? 1 : 0).opacity(filled ? 1 : 0.26)
    }
}
