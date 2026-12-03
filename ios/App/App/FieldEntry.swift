import SwiftUI

struct FieldEntry: View {
    @ObservedObject var store: TrailStore
    @State private var step = 0
    @State private var account: AccountMode?
    @Environment(\.accessibilityReduceMotion) private var still
    private let headings = ["Welcome to\nField Notes Club", "Choose your trail", "Set your pace", "Your field pass"]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if step > 0 {
                    Button { advance(step - 1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }.accessibilityLabel("Back")
                    ProgressView(value: Double(step), total: 3).tint(.fern)
                    Text("\(step) of 3").font(.caption.weight(.semibold))
                } else {
                    HStack(spacing: 8) { Stamp(name: "Pip", size: 34); Text("UnlockDrill").font(.system(.headline, design: .rounded).weight(.heavy)) }
                    Spacer()
                }
            }.foregroundStyle(Color.pine).padding(.horizontal, 20).frame(minHeight: 52)
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    if step == 0 {
                        TrailScene().frame(height: 270)
                        FieldTitle(text: headings[0])
                        Text("Find your trail through SAT Math and Reading and Writing, two questions at a time.").font(.title3).foregroundStyle(Color.quietInk)
                    } else {
                        Guide(name: step == 1 ? "Finch" : step == 2 ? "Dot" : "Pip", size: 104).id(step)
                        FieldTitle(text: headings[step])
                        if step == 1 {
                            Text("Pick a subject for your first lesson. You can switch anytime.").foregroundStyle(Color.quietInk)
                            ForEach(Trail.allCases) { trail in
                                OptionRow(title: trail.rawValue, detail: trail == .math ? "Start with linear equations" : "Start with words in context", art: trail.badge, selected: store.book.subject == trail) { store.book.subject = trail }
                            }
                        } else if step == 2 {
                            Text("How many days a week feel right for you?").foregroundStyle(Color.quietInk)
                            ForEach([2, 3, 5], id: \.self) { days in
                                OptionRow(title: "\(days) days a week", detail: days == 2 ? "A small start" : days == 3 ? "A steady rhythm" : "A weekday habit", symbol: days == 2 ? "leaf" : days == 3 ? "sun.horizon" : "sun.max", selected: store.book.days == days) { store.book.days = days }
                            }
                        } else {
                            HStack {
                                Stamp(name: store.book.subject.badge)
                                VStack(alignment: .leading) {
                                    Text(store.book.subject.rawValue).font(.headline)
                                    Text("\(store.book.days) days a week").foregroundStyle(Color.quietInk)
                                }
                            }.padding().frame(maxWidth: .infinity, alignment: .leading).background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 20))
                            Text(store.accountEmail.map { "Signed in as \($0). Your trail and journal are saved to your account." }
                                 ?? "Create a free account to start. Your trail and journal are saved to it, so they come back on any phone.")
                                .font(.subheadline).foregroundStyle(Color.quietInk)
                        }
                    }
                }.padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 14)
            }
            VStack(spacing: 10) {
                Button(step == 0 ? "Get started" : step == 3 ? (store.accountEmail == nil ? "Create account" : "Open my trail") : "Continue") {
                    if step < 3 { advance(step + 1) }
                    else if store.accountEmail == nil { account = .register }
                    else { store.book.onboarded = true }
                }.buttonStyle(ChunkyButtonStyle())
                if (step == 0 || step == 3) && store.accountEmail == nil {
                    Button("I already have an account") { account = .signIn }.buttonStyle(ChunkyButtonStyle(prominent: false))
                }
            }.padding(.horizontal, 24).padding(.vertical, 10)
        }.background(.white).fullScreenCover(item: $account) { mode in
            FieldAuth(store: store, initial: mode) { proceed in
                account = nil
                if proceed && step == 0 { advance(1) }
                if proceed && step == 3 { store.book.onboarded = true }
            }
        }
    }
    private func advance(_ next: Int) {
        withAnimation(still ? nil : .easeInOut(duration: 0.18)) { step = next }
    }
}
