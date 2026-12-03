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
                    if store.accountEmail == nil { Button("Sign in") { account = .signIn }.font(.headline) }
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
                            Text(store.accountEmail.map { "Signed in as \($0). Your lessons and journal are saved on this iPhone under your account." }
                                 ?? "Create a free account to start. Your lessons and journal are saved on this iPhone under your account.")
                                .font(.subheadline).foregroundStyle(Color.quietInk)
                        }
                    }
                }.padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 14)
            }
            VStack(spacing: 5) {
                TrailAction(label: step == 0 ? "Get started" : step == 3 ? (store.accountEmail == nil ? "Create account" : "Open my trail") : "Continue") {
                    if step < 3 { advance(step + 1) }
                    else if store.accountEmail == nil { account = .register }
                    else { store.book.onboarded = true }
                }
                if step == 3 && store.accountEmail == nil {
                    Button("I already have an account") { account = .signIn }.frame(minHeight: 44)
                }
            }.padding(.horizontal, 24).padding(.vertical, 10)
        }.background(.white).sheet(item: $account) { mode in
            FieldAccount(store: store, initial: mode) { proceed in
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

enum AccountMode: String, Identifiable { case register, signIn; var id: Self { self } }

struct FieldAccount: View {
    @ObservedObject var store: TrailStore
    @State private var mode: AccountMode
    @State private var email = ""
    @State private var password = ""
    @State private var oldEnough = false
    @State private var busy = false
    @State private var notice = ""
    @FocusState private var focus: Input?
    enum Input { case email, password }
    let close: (Bool) -> Void

    init(store: TrailStore, initial: AccountMode, close: @escaping (Bool) -> Void) {
        self.store = store; _mode = State(initialValue: initial); self.close = close
    }
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    if focus == nil { HStack { Guide(name: "Pip", size: 80); Spacer() } }
                    FieldTitle(text: mode == .register ? "Create your account" : "Welcome back")
                    Picker("Account action", selection: $mode) {
                        Text("Create account").tag(AccountMode.register)
                        Text("Sign in").tag(AccountMode.signIn)
                    }.pickerStyle(.segmented).disabled(busy).onChange(of: mode) { _ in notice = ""; password = "" }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Email").font(.subheadline.weight(.semibold))
                        TextField("name@example.com", text: $email).keyboardType(.emailAddress)
                            .textContentType(.username).textInputAutocapitalization(.never).disableAutocorrection(true)
                            .focused($focus, equals: .email).submitLabel(.next).onSubmit { focus = .password }
                            .padding(14).background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 15))
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Password").font(.subheadline.weight(.semibold))
                        SecureField(mode == .register ? "At least 8 characters" : "Password", text: $password)
                            .textContentType(mode == .register ? .newPassword : .password).focused($focus, equals: .password)
                            .submitLabel(.done).onSubmit { focus = nil }
                            .padding(14).background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 15))
                    }
                    if mode == .register { Toggle("I’m 13 or older", isOn: $oldEnough).tint(.fern) }
                    if !store.accountReady {
                        Text("Accounts can’t be reached right now. Check your connection and try again.").font(.footnote).foregroundStyle(Color.quietInk)
                    }
                    if !notice.isEmpty { Text(notice).font(.callout.weight(.semibold)).accessibilityAddTraits(.isStaticText) }
                }.padding(.horizontal, 24).padding(.vertical, 12)
            }.safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    TrailAction(label: busy ? "Connecting…" : mode == .register ? "Create account" : "Sign in", icon: "person.crop.circle") {
                        Task { await submit() }
                    }.disabled(busy || !store.accountReady || !email.contains("@") || password.isEmpty || (mode == .register && (!oldEnough || password.count < 8)))
                }.padding(.horizontal, 24).padding(.top, 6).background(.background)
            }.navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { close(false) }.disabled(busy) } }
        }.navigationViewStyle(.stack).interactiveDismissDisabled(busy)
    }
    private func submit() async {
        guard !busy else { return }
        busy = true; focus = nil; notice = ""
        defer { busy = false }
        do {
            let result = try await store.service("return await window.unlockDrillService.authenticate(register, email, password)",
                arguments: ["register": mode == .register, "email": email, "password": password])
            guard result["ok"] as? Bool == true else { notice = result["error"] as? String ?? "Please try again."; return }
            password = ""
            if let account = result["account"] as? [String: Any], let address = account["email"] as? String {
                store.useAccount(account["id"] as? String, email: address, adoptGuest: true)
                close(true)
            } else { notice = "Check your inbox to confirm your address, then choose Sign in." }
        } catch { notice = "Couldn’t connect. Check your connection and try again." }
    }
}
