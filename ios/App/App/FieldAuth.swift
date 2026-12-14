import SwiftUI

enum AccountMode: String, Identifiable { case register, signIn; var id: Self { self } }

/// Create-account and sign-in screens. Errors sit under the field they belong to, and the main
/// button stays tappable so it can say what's missing instead of silently doing nothing.
struct FieldAuth: View {
    @ObservedObject var store: TrailStore
    let subject: Trail?
    let days: Int
    @State private var mode: AccountMode
    @State private var email = ""
    @State private var password = ""
    @State private var reveal = false
    @State private var oldEnough = false
    @State private var resetting = false
    @State private var busy = false
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var ageRequests = 0
    @State private var ageError: String?
    @State private var formError: String?
    @State private var notice: String?
    @State private var inbox: String?
    @State private var welcomed = false
    @FocusState private var focus: Input?
    @Environment(\.dynamicTypeSize) private var type
    @AccessibilityFocusState private var ageFocused: Bool
    enum Input { case email, password }
    /// Called with the mode that succeeded, or nil when the student backs out.
    let close: (AccountMode?) -> Void

    init(store: TrailStore, initial: AccountMode, subject: Trail?, days: Int, close: @escaping (AccountMode?) -> Void) {
        self.subject = subject; self.days = days
        self.store = store; _mode = State(initialValue: initial); self.close = close
    }

    private var registering: Bool { mode == .register }

    private var passwordPurpose: UITextContentType {
        #if targetEnvironment(simulator)
        // iOS 26 Simulator's strong-password sheet can consume all but the first typed character.
        return .password
        #else
        return registering ? .newPassword : .password
        #endif
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { close(nil) } label: { Image(systemName: "chevron.left").font(.headline).frame(width: 48, height: 48) }
                    .accessibilityLabel("Back").accessibilityIdentifier("auth.back").disabled(busy)
                if subject != nil {
                    LessonMeter(value: 3, total: 3).accessibilityHidden(true)
                    Text("3/3").font(.system(.headline, design: .rounded).weight(.heavy)).padding(.trailing, 14)
                } else { Spacer() }
            }.foregroundStyle(Color.pine).padding(.horizontal, 8)
            if let inbox { checkInbox(inbox) } else { form }
        }.frame(maxWidth: 560).frame(maxWidth: .infinity)
            .background(Color.white.ignoresSafeArea()).foregroundStyle(Color.ink).tint(.fern)
            .preferredColorScheme(.light)
            .interactiveDismissDisabled(busy)
            .task { await store.connect() }
    }

    private var form: some View {
        VStack(spacing: 0) {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: focus == nil ? 15 : 10) {
                        if focus == nil {
                            WelcomeTitle(text: registering ? "Save your trail" : "Welcome back!")
                            if registering, let subject {
                                Text("An account saves your lessons and weekly goal.").font(.system(.subheadline, design: .rounded).weight(.medium)).foregroundStyle(Color.quietInk)
                                pass(subject)
                            } else {
                                GuideSays(guide: registering ? "Pip" : "Dot", line: registering ?
                                    "Save your lessons and practice plan with a free account." : "Let’s pick up where you left off.")
                            }
                        }
                        AuthField(label: "Email", error: emailError, focused: focus == .email) {
                            TextField("Email", text: $email, prompt: Text(verbatim: "name@example.com").foregroundColor(.quietInk))
                                .keyboardType(.emailAddress).textContentType(.username)
                                .textInputAutocapitalization(.never).disableAutocorrection(true)
                                .accessibilityIdentifier("auth.email").focused($focus, equals: .email).submitLabel(.next).onSubmit { focus = .password }
                        }.id(Input.email).onChange(of: email) { _ in emailError = nil; formError = nil }
                        AuthField(label: "Password", error: passwordError, focused: focus == .password) {
                            HStack(spacing: 4) {
                                Group {
                                    if reveal { TextField("Password", text: $password, prompt: Text(registering ? "Create a password" : "Your password").foregroundColor(.quietInk)) }
                                    else { SecureField("Password", text: $password, prompt: Text(registering ? "Create a password" : "Your password").foregroundColor(.quietInk)) }
                                }.textContentType(passwordPurpose)
                                    .textInputAutocapitalization(.never).disableAutocorrection(true)
                                    .accessibilityIdentifier("auth.password").focused($focus, equals: .password).submitLabel(registering ? .join : .go)
                                    .onSubmit { Task { await submit() } }
                                Button { reveal.toggle(); focus = .password } label: {
                                    Image(systemName: reveal ? "eye.slash" : "eye").frame(width: 44, height: 44)
                                }.foregroundStyle(Color.quietInk).accessibilityLabel(reveal ? "Hide password" : "Show password")
                            }
                        }.id(Input.password).onChange(of: password) { _ in passwordError = nil; formError = nil }
                        if registering {
                            if passwordError == nil {
                                Label("8 or more characters", systemImage: password.count >= 8 ? "checkmark.circle.fill" : "circle")
                                .font(.subheadline.weight(.semibold)).foregroundStyle(password.count >= 8 ? Color.fern : Color.quietInk)
                                    .accessibilityValue(password.count >= 8 ? "Met" : "Not met yet")
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                Button { oldEnough.toggle(); ageError = nil; focus = nil } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: oldEnough ? "checkmark.square.fill" : "square").font(.title2)
                                            .foregroundStyle(oldEnough ? Color.fern : ageError == nil ? Color.quietInk : Color.alert)
                                        Text("I’m 13 or older").font(.body.weight(.semibold))
                                        Spacer()
                                    }.frame(minHeight: 48).contentShape(Rectangle())
                                }.buttonStyle(.plain).accessibilityAddTraits(oldEnough ? [.isSelected] : []).accessibilityFocused($ageFocused).accessibilityIdentifier("auth.age")
                                if let ageError { FieldError(text: ageError) }
                            }.id("age")
                        } else {
                            Button("Forgot password?") { Task { await resetPassword() } }
                                .font(.subheadline.weight(.semibold)).foregroundStyle(Color.fern).frame(minHeight: 44).disabled(busy)
                        }
                        if let formError {
                            Label(formError, systemImage: "exclamationmark.triangle.fill").font(.callout.weight(.semibold))
                                .foregroundStyle(Color.alert).padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.alert.opacity(0.08), in: RoundedRectangle(cornerRadius: 14)).id("message")
                        }
                        if let notice {
                            Label(notice, systemImage: "envelope.fill").font(.callout.weight(.semibold)).foregroundStyle(Color.pine)
                                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 14)).id("message")
                        }
                        if focus == nil {
                            Button(registering ? "Already have an account? Sign in" : "New to UnlockDrill? Create an account") { switchMode() }
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundStyle(Color.fern).frame(maxWidth: .infinity, minHeight: 44)
                                .accessibilityIdentifier("auth.switch")
                            Link("Privacy policy", destination: URL(string: "https://unlockdrill.com/privacy")!)
                                .font(.footnote.bold()).foregroundStyle(Color.quietInk)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                    }.padding(.horizontal, 22).padding(.top, 8).padding(.bottom, 12)
                    .disabled(busy)
                    .transaction { $0.animation = nil }
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: focus) { value in
                    if let value { reader.scrollTo(value, anchor: .top) }
                }
                .onChange(of: ageRequests) { _ in reader.scrollTo("age", anchor: .center) }
                .onChange(of: formError) { _ in
                    if formError != nil { reader.scrollTo("message", anchor: .center) }
                }
                .onChange(of: notice) { _ in
                    if notice != nil { reader.scrollTo("message", anchor: .center) }
                }
            }
            Button { Task { await submit() } } label: {
                if welcomed {
                    Label(registering ? "Account created" : "Signed in", systemImage: "checkmark.circle.fill")
                } else if busy {
                    HStack { ProgressView().tint(.white); Text(resetting ? "Requesting reset…" : registering ? "Creating account…" : "Signing in…") }
                } else { Text(registering ? "Create account" : "Sign in") }
            }.buttonStyle(ChunkyButtonStyle()).allowsHitTesting(!busy)
                .accessibilityIdentifier("auth.submit")
                .padding(.horizontal, 22).padding(.vertical, 10)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus = nil }
            }
        }
    }

    private func pass(_ subject: Trail) -> some View {
        HStack(spacing: 11) {
            if !type.isAccessibilitySize { Coach(name: "Pip", size: 82, pose: .cheering) }
            VStack(alignment: .leading, spacing: 5) {
                Text(subject == .math ? "SAT Math" : "SAT Reading & Writing")
                    .font(.system(.headline, design: .rounded).weight(.heavy))
                Text("\(days) days a week").font(.system(.subheadline, design: .rounded).weight(.bold))
                GoalStars(days: days, size: 19)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(13).foregroundStyle(Color.pine).background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 21))
            .accessibilityElement(children: .combine)
    }

    private func checkInbox(_ address: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Stamp(name: "PathMail", size: 88)
                WelcomeTitle(text: "Check your inbox")
                Text("Use the link in the email to \(address). Then return here to sign in.")
                    .font(.title3).foregroundStyle(Color.quietInk)
                Button("Back to sign in") { inbox = nil; mode = .signIn; password = ""; reveal = false }
                    .buttonStyle(ChunkyButtonStyle())
            }.padding(22)
        }
    }

    private func switchMode() {
        focus = nil; reveal = false; oldEnough = false
        mode = registering ? .signIn : .register
        password = ""; emailError = nil; passwordError = nil; ageError = nil; formError = nil; notice = nil
    }

    private var emailLooksRight: Bool {
        email.trimmingCharacters(in: .whitespacesAndNewlines).range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil
    }

    /// Returns false and points at the first problem, so VoiceOver and the keyboard land on it.
    private func validate() -> Bool {
        notice = nil; formError = nil
        emailError = emailLooksRight ? nil : "Enter an email like name@school.org."
        if password.isEmpty { passwordError = registering ? "Create a password with at least 8 characters." : "Enter your password." }
        else if registering && password.count < 8 { passwordError = "Use 8 or more characters." }
        else { passwordError = nil }
        ageError = registering && !oldEnough ? "UnlockDrill is for ages 13 and up." : nil
        if let first = emailError ?? passwordError ?? ageError {
            focus = emailError != nil ? .email : passwordError != nil ? .password : nil
            ageFocused = emailError == nil && passwordError == nil && ageError != nil
            if emailError == nil && passwordError == nil { ageRequests += 1 }
            UIAccessibility.post(notification: .announcement, argument: first)
            Haptics.error()
            return false
        }
        return true
    }

    private func submit() async {
        guard !busy, validate() else { return }
        busy = true; focus = nil; reveal = false
        defer { busy = false }
        guard await store.prepareAccount() else {
            formError = "Can’t reach UnlockDrill. Check your connection and try again."
            return
        }
        if store.accountEmail != nil { close(.signIn); return }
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
            if let account = result["account"] as? [String: Any],
               let id = account["id"] as? String, !id.isEmpty, let address = account["email"] as? String {
                welcomed = true
                store.useAccount(id, email: address, adoptGuest: true)
                Haptics.success()
                UIAccessibility.post(notification: .announcement, argument: registering ? "Account created" : "Signed in")
                if registering || store.book.onboarded {
                    store.restoreInBackground()
                } else {
                    await store.pullJournal()
                }
                close(mode)
            } else if registering { inbox = email.trimmingCharacters(in: .whitespacesAndNewlines) }
            else { formError = "Couldn’t finish signing in. Try again." }
        } catch { formError = "Can’t reach UnlockDrill right now. Check your connection and try again." }
    }

    private func resetPassword() async {
        guard !busy else { return }
        notice = nil; formError = nil
        guard emailLooksRight else {
            emailError = "Enter your email first, then tap Forgot password?"
            focus = .email
            return
        }
        busy = true; resetting = true
        defer { busy = false; resetting = false }
        focus = nil
        guard await store.prepareAccount(),
              let result = try? await store.service("return await window.unlockDrillService.resetPassword(email)", arguments: ["email": email]),
              result["ok"] as? Bool == true else {
            formError = "We couldn’t request a reset link. Check your connection and try again."
            return
        }
        // Same message whether or not the account exists, so the screen doesn't reveal who has one.
        notice = "If there’s an account for \(email.trimmingCharacters(in: .whitespacesAndNewlines)), a reset link is on its way. It opens unlockdrill.com, where you choose a new password."
    }

    private func friendly(_ message: String?) -> String {
        guard let message else { return "Something went wrong. Try again." }
        if message.localizedCaseInsensitiveContains("already registered") { return "There’s already an account with that email. Tap Sign in below." }
        if message.contains("don’t match") { return "That email and password don’t match. Check for typos, or tap Forgot password?" }
        return "Couldn’t complete that request. Check your details or try again in a moment."
    }
}

/// A guide with a speech bubble, the way the lessons introduce themselves.
struct GuideSays: View {
    let guide: String
    let line: String
    @Environment(\.dynamicTypeSize) private var type
    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if !type.isAccessibilitySize { Coach(name: guide, size: 90) }
            Text(line).font(.system(.body, design: .rounded).weight(.bold)).foregroundStyle(Color.ink)
                .lineSpacing(2).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 15).padding(.vertical, 16)
                .overlay(Bubble(left: true, tail: !type.isAccessibilitySize)
                    .stroke(Color.line, style: StrokeStyle(lineWidth: 2, lineJoin: .round)))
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
            Text(label).font(.system(.subheadline, design: .rounded).weight(.heavy))
            HStack(spacing: 10) {
                Stamp(name: label == "Email" ? "PathMail" : "PathKey", size: 28)
                content()
            }.padding(.leading, 14).padding(.trailing, 4).frame(minHeight: 54)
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
