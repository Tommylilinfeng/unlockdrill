import SwiftUI

enum AccountMode: String, Identifiable { case register, signIn; var id: Self { self } }

/// Create-account and sign-in screens. Errors sit under the field they belong to, and the main
/// button stays tappable so it can say what's missing instead of silently doing nothing.
struct FieldAuth: View {
    @ObservedObject var store: TrailStore
    @State private var mode: AccountMode
    @State private var email = ""
    @State private var password = ""
    @State private var reveal = false
    @State private var oldEnough = false
    @State private var busy = false
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var ageError: String?
    @State private var formError: String?
    @State private var notice: String?
    @State private var inbox: String?
    @State private var welcomed = false
    @FocusState private var focus: Input?
    @Environment(\.accessibilityReduceMotion) private var still
    enum Input { case email, password }
    /// Called with the mode that succeeded, or nil when the student backs out.
    let close: (AccountMode?) -> Void

    init(store: TrailStore, initial: AccountMode, close: @escaping (AccountMode?) -> Void) {
        self.store = store; _mode = State(initialValue: initial); self.close = close
    }

    private var registering: Bool { mode == .register }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { close(nil) } label: { Image(systemName: "chevron.left").font(.headline).frame(width: 48, height: 48) }
                    .accessibilityLabel("Back").disabled(busy)
                Spacer()
            }.foregroundStyle(Color.pine).padding(.horizontal, 8)
            if let inbox { checkInbox(inbox) } else { form }
        }.background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink)
            .interactiveDismissDisabled(busy)
    }

    private var form: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if focus == nil {
                        GuideSays(guide: registering ? "Pip" : "Dot",
                                  line: registering ? "An account keeps your trail safe, even on a new phone." : "Good to see you again.")
                    }
                    FieldTitle(text: registering ? "Save your trail" : "Welcome back")
                    AuthField(label: "Email", error: emailError, focused: focus == .email) {
                        TextField("Email", text: $email, prompt: Text(verbatim: "name@example.com"))
                            .keyboardType(.emailAddress).textContentType(.username)
                            .textInputAutocapitalization(.never).disableAutocorrection(true)
                            .focused($focus, equals: .email).submitLabel(.next).onSubmit { focus = .password }
                    }.onChange(of: email) { _ in emailError = nil; formError = nil }
                    AuthField(label: "Password", error: passwordError, focused: focus == .password) {
                        HStack(spacing: 4) {
                            Group {
                                if reveal { TextField("Password", text: $password, prompt: Text(registering ? "Create a password" : "Your password")) }
                                else { SecureField("Password", text: $password, prompt: Text(registering ? "Create a password" : "Your password")) }
                            }.textContentType(registering ? .newPassword : .password)
                                .textInputAutocapitalization(.never).disableAutocorrection(true)
                                .focused($focus, equals: .password).submitLabel(registering ? .join : .go)
                                .onSubmit { Task { await submit() } }
                            Button { reveal.toggle(); focus = .password } label: {
                                Image(systemName: reveal ? "eye.slash" : "eye").frame(width: 44, height: 44)
                            }.foregroundStyle(Color.quietInk).accessibilityLabel(reveal ? "Hide password" : "Show password")
                        }
                    }.onChange(of: password) { _ in passwordError = nil; formError = nil }
                    if registering {
                        Label("8 or more characters", systemImage: password.count >= 8 ? "checkmark.circle.fill" : "circle")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(password.count >= 8 ? Color.fern : Color.quietInk)
                            .accessibilityValue(password.count >= 8 ? "Met" : "Not met yet")
                        VStack(alignment: .leading, spacing: 6) {
                            Button { oldEnough.toggle(); ageError = nil } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: oldEnough ? "checkmark.square.fill" : "square").font(.title2)
                                        .foregroundStyle(oldEnough ? Color.fern : ageError == nil ? Color.quietInk : Color.alert)
                                    Text("I’m 13 or older").font(.body.weight(.semibold))
                                    Spacer()
                                }.frame(minHeight: 48).contentShape(Rectangle())
                            }.buttonStyle(.plain).accessibilityAddTraits(oldEnough ? [.isSelected] : [])
                            if let ageError { FieldError(text: ageError) }
                        }
                    } else {
                        Button("Forgot password?") { Task { await resetPassword() } }
                            .font(.subheadline.weight(.semibold)).foregroundStyle(Color.fern).frame(minHeight: 44).disabled(busy)
                    }
                    if let formError {
                        Label(formError, systemImage: "exclamationmark.triangle.fill").font(.callout.weight(.semibold))
                            .foregroundStyle(Color.alert).padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.alert.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    }
                    if let notice {
                        Label(notice, systemImage: "envelope.fill").font(.callout.weight(.semibold)).foregroundStyle(Color.pine)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 14))
                    }
                }.padding(.horizontal, 24).padding(.bottom, 12)
            }
            VStack(spacing: 8) {
                Button { Task { await submit() } } label: {
                    if welcomed {
                        Label(registering ? "Account created" : "Signed in", systemImage: "checkmark.circle.fill")
                            .transition(still ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
                    } else { Text(busy ? "One moment…" : registering ? "Create account" : "Sign in with email") }
                }.buttonStyle(ChunkyButtonStyle()).disabled(busy && !welcomed).allowsHitTesting(!busy)
                HStack(spacing: 4) {
                    Text(registering ? "Already have an account?" : "New to UnlockDrill?").foregroundStyle(Color.quietInk)
                    Button(registering ? "Sign in" : "Create an account") { switchMode() }.fontWeight(.bold).foregroundStyle(Color.fern).disabled(busy)
                }.font(.subheadline).frame(minHeight: 44)
                Link("Privacy policy", destination: URL(string: "https://unlockdrill.com/privacy")!)
                    .font(.footnote).foregroundStyle(Color.quietInk)
            }.padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 6)
        }
    }

    private func checkInbox(_ address: String) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            GuideSays(guide: "Dot", line: "One more step.")
            FieldTitle(text: "Check your inbox")
            Text("Tap the link we sent to \(address). Then come back here and sign in.").font(.title3).foregroundStyle(Color.quietInk)
            Spacer()
            Button("Back to sign in") { inbox = nil; mode = .signIn; password = "" }.buttonStyle(ChunkyButtonStyle())
        }.padding(.horizontal, 24).padding(.bottom, 12)
    }

    private func switchMode() {
        mode = registering ? .signIn : .register
        password = ""; emailError = nil; passwordError = nil; ageError = nil; formError = nil; notice = nil
    }

    private var emailLooksRight: Bool {
        email.trimmingCharacters(in: .whitespaces).range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil
    }

    /// Returns false and points at the first problem, so VoiceOver and the keyboard land on it.
    private func validate() -> Bool {
        notice = nil; formError = nil
        emailError = emailLooksRight ? nil : "Enter an email like name@school.org."
        if password.isEmpty { passwordError = "Enter your password." }
        else if registering && password.count < 8 { passwordError = "Use 8 or more characters." }
        else { passwordError = nil }
        ageError = registering && !oldEnough ? "UnlockDrill is for ages 13 and up." : nil
        if let first = emailError ?? passwordError ?? ageError {
            focus = emailError != nil ? .email : passwordError != nil ? .password : nil
            UIAccessibility.post(notification: .announcement, argument: first)
            Haptics.error()
            return false
        }
        if !store.accountReady {
            formError = "Can’t reach UnlockDrill right now. Check your connection and try again."
            return false
        }
        return true
    }

    private func submit() async {
        guard !busy, validate() else { return }
        busy = true; focus = nil
        defer { busy = false }
        do {
            let result = try await store.service("return await window.unlockDrillService.authenticate(register, email, password)",
                arguments: ["register": registering, "email": email, "password": password])
            guard result["ok"] as? Bool == true else {
                formError = friendly(result["error"] as? String)
                UIAccessibility.post(notification: .announcement, argument: formError)
                Haptics.error()
                return
            }
            password = ""
            if let account = result["account"] as? [String: Any], let address = account["email"] as? String {
                store.useAccount(account["id"] as? String, email: address, adoptGuest: true)
                await store.pullJournal()
                // A short beat on the finished button, then the sheet slides away to the next step.
                Haptics.success()
                UIAccessibility.post(notification: .announcement, argument: registering ? "Account created" : "Signed in")
                withAnimation(still ? nil : .spring(response: 0.35, dampingFraction: 0.7)) { welcomed = true }
                try? await Task.sleep(nanoseconds: 650_000_000)
                close(mode)
            } else { inbox = email.trimmingCharacters(in: .whitespaces) }
        } catch { formError = "Can’t reach UnlockDrill right now. Check your connection and try again." }
    }

    private func resetPassword() async {
        notice = nil; formError = nil
        guard emailLooksRight else {
            emailError = "Enter your email first, then tap Forgot password?"
            focus = .email
            return
        }
        busy = true
        defer { busy = false }
        _ = try? await store.service("return await window.unlockDrillService.resetPassword(email)", arguments: ["email": email])
        // Same message whether or not the account exists, so the screen doesn't reveal who has one.
        notice = "If there’s an account for \(email.trimmingCharacters(in: .whitespaces)), a reset link is on its way. It opens unlockdrill.com, where you choose a new password."
    }

    private func friendly(_ message: String?) -> String {
        guard let message else { return "Something went wrong. Try again." }
        if message.localizedCaseInsensitiveContains("already registered") { return "There’s already an account with that email. Tap Sign in below." }
        if message.contains("don’t match") { return "That email and password don’t match. Check for typos, or tap Forgot password?" }
        return message
    }
}

/// A guide with a speech bubble, the way the lessons introduce themselves.
struct GuideSays: View {
    let guide: String
    let line: String
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Guide(name: guide, size: 84)
            Text(line).font(.body.weight(.semibold)).foregroundStyle(Color.ink)
                .padding(.horizontal, 14).padding(.vertical, 12)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.line, lineWidth: 2))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }.accessibilityElement(children: .combine)
    }
}

struct AuthField<Content: View>: View {
    let label: String
    let error: String?
    let focused: Bool
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.bold))
            content().padding(.leading, 14).padding(.trailing, 4).frame(minHeight: 54)
                .background(focused ? Color.white : Color(red: 0.97, green: 0.98, blue: 0.97), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(error != nil ? Color.alert : focused ? Color.fern : Color.line, lineWidth: 2))
            if let error { FieldError(text: error) }
        }
    }
}

struct FieldError: View {
    let text: String
    var body: some View {
        Label(text, systemImage: "exclamationmark.circle.fill").font(.footnote.weight(.semibold)).foregroundStyle(Color.alert)
    }
}
