import SwiftUI

struct FieldHome: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var tab = 0
    @State private var cover: Cover?
    @State private var blocking = false
    @State private var busy = false
    @State private var revisiting = false
    @State private var confirmDelete = false
    @State private var accountMessage = ""
    @State private var showPrivacy = false
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        Group {
            if store.restoringOwner {
                VStack(spacing: 18) {
                    HarborWelcome().frame(maxWidth: 280)
                    if store.accountChecked {
                        Text("We couldn’t check your saved sign-in.").font(.headline).multilineTextAlignment(.center)
                        Button("Try again") { Task { await store.connect() } }.buttonStyle(ChunkyButtonStyle())
                        Button("Back to welcome") { store.useAccount(nil, email: nil) }.frame(minHeight: 46)
                    } else {
                        Text("Opening your trail…").font(.system(.headline, design: .rounded).weight(.bold))
                    }
                }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.white)
            } else if store.book.onboarded && store.accountEmail != nil {
                PracticeTabs(store: store, tab: $tab, blocker: blocker,
                             blocking: { blocking = true }, open: { cover = .lesson($0) }) {
                    settings
                }
                .id(blocker.asking)
                .transition(.opacity)
            } else { FieldEntry(store: store, blocker: blocker).transition(.opacity) }
        }.tint(.fern).preferredColorScheme(.light)
        .fullScreenCover(isPresented: $revisiting) {
            FieldEntry(store: store, blocker: blocker, revisiting: true).tint(.fern).preferredColorScheme(.light)
        }
        .fullScreenCover(item: $cover) { cover in
            switch cover {
            case .lesson(let visit):
                if HarborLesson.matching(visit.entry.ids) != nil {
                    StoryLesson(store: store, visit: visit) { self.cover = nil }
                } else {
                    FieldLesson(store: store, visit: visit) { self.cover = nil }
                }
            }
        }
        .sheet(isPresented: $blocking) {
            NavigationView {
                BlockSettings(blocker: blocker).toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { blocking = false } } }
            }.navigationViewStyle(.stack).tint(.fern)
        }
        .alert("Privacy", isPresented: $showPrivacy) {
            Button("Done", role: .cancel) {}
        } message: { Text("Your account saves your plan, lessons and journal. Supabase processes your email and password. App blocking uses Apple’s Screen Time. Private tokens for your choices stay on this iPhone. UnlockDrill is independent SAT practice for ages 13 and up.") }
        .task { blocker.foreground(); await store.restoreOnLaunch() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in blocker.foreground() }
        .onChange(of: blocker.asking) { asking in
            // The question sits above everything, so close anything presented rather than racing to present over it.
            if asking { blocking = false; revisiting = false; cover = nil; showPrivacy = false; confirmDelete = false }
        }
        .overlay {
            // The skip and pause routes remain available even while restoring a session.
            if blocker.asking {
                Group {
                    if store.accountChecked && !store.restoringOwner {
                        UnlockQuestion(store: store, blocker: blocker)
                    } else {
                        ScrollView {
                            VStack(spacing: 18) {
                                Stamp(name: "PathUnlock", size: 92)
                                Text("Your practice break").font(.title2.bold())
                                Text("You can skip while we check your sign-in.").multilineTextAlignment(.center)
                                Button("Skip and unlock apps") { blocker.unlock(nextQuestion: blocker.state.nextQuestion) }
                                    .buttonStyle(ChunkyButtonStyle())
                                Button("Pause for an hour") { blocker.pause(minutes: 60) }.frame(minHeight: 44)
                                Button("Not now, keep apps blocked") { blocker.notNow() }.frame(minHeight: 44)
                            }.padding(22).frame(maxWidth: .infinity)
                        }.background(Color.white.ignoresSafeArea())
                    }
                }.accessibilityAddTraits(.isModal).transition(.opacity).zIndex(1)
            }
        }
        .animation(still ? nil : .easeInOut(duration: 0.28), value: blocker.asking)
    }

    private func deleteAccount() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        accountMessage = ""
        do {
            let result = try await store.service("return await window.unlockDrillService.deleteAccount()")
            guard result["ok"] as? Bool == true else {
                accountMessage = result["error"] as? String ?? "Couldn’t delete your account. Try again."
                return
            }
            await blocker.setEnabled(false)
            store.dropAccount()
            tab = 0
            accountMessage = ""
        } catch { accountMessage = "Couldn’t connect. Check your connection and try again." }
    }
    private func signOut() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        do {
            let result = try await store.service("return { ok: await window.unlockDrillService.logout() }")
            guard result["ok"] as? Bool == true else { throw URLError(.notConnectedToInternet) }
            await blocker.setEnabled(false)
            store.useAccount(nil, email: nil)
            accountMessage = ""
            tab = 0
        } catch { accountMessage = "Couldn’t sign out. Check your connection and try again." }
    }

    private var settings: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 19) {
                    WelcomeTitle(text: "Settings")
                    NavigationLink {
                        accountDetails
                    } label: {
                        HStack(spacing: 12) {
                            Coach(name: "Pip", size: 72, pose: .cheering)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("My account").font(.system(.title3, design: .rounded).weight(.heavy))
                                Text(store.accountEmail ?? "").font(.subheadline.weight(.medium))
                                    .foregroundStyle(Color.pine).lineLimit(2).truncationMode(.middle)
                            }
                            Spacer(minLength: 0)
                            chevron
                        }.padding(.horizontal, 14).padding(.vertical, 12)
                            .background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 22))
                    }.buttonStyle(TrailPress()).accessibilityIdentifier("settings.account")
                    panelLabel("Screen Time")
                    NavigationLink { BlockSettings(blocker: blocker) } label: {
                        settingsRow(art: blocker.state.shouldShield() ? "PathShield" : "PathUnlock",
                                    title: "App blocking", detail: blocker.state.enabled ? blocker.status : "Off · Choose apps like Instagram and set your hours.")
                    }.buttonStyle(TrailPress()).accessibilityIdentifier("settings.block")
                    panelLabel("Practice plan")
                    VStack(spacing: 0) {
                        Menu {
                            Picker("Subject", selection: $store.book.subject) {
                                ForEach(Trail.allCases) { Text($0.rawValue).tag($0) }
                            }
                        } label: {
                            settingsRow(art: store.book.subject == .math ? "PathMath" : "PathQuill",
                                        title: "Subject", detail: store.book.subject.rawValue, menu: true)
                        }.accessibilityIdentifier("settings.subject")
                        Divider().padding(.leading, 77)
                        Menu {
                            Picker("Weekly goal", selection: $store.book.days) {
                                ForEach([2,3,5], id: \.self) { Text("\($0) days").tag($0) }
                            }
                        } label: {
                            settingsRow(art: "PathKite", title: "Weekly goal", detail: "\(store.book.days) days a week", menu: true)
                        }.accessibilityIdentifier("settings.goal")
                    }.overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.line, lineWidth: 2).allowsHitTesting(false))
                    panelLabel("About UnlockDrill")
                    VStack(spacing: 3) {
                        Button { showPrivacy = true } label: { slimRow("How we use your data", "hand.raised.fill") }
                        Link(destination: URL(string: "https://unlockdrill.com/privacy")!) { slimRow("Privacy policy", "arrow.up.right.square") }
                        Button { revisiting = true } label: { slimRow("Revisit welcome", "arrow.counterclockwise") }
                    }.foregroundStyle(Color.pine)
                    Text("Independent SAT practice for ages 13 and up. SAT is a trademark registered by the College Board, which is not affiliated with, and does not endorse, UnlockDrill.")
                        .font(.footnote).foregroundStyle(Color.quietInk)
                }.padding(20).frame(maxWidth: 560).frame(maxWidth: .infinity)
            }.toolbar(.hidden, for: .navigationBar)
        }.tint(.fern).foregroundStyle(Color.ink)
    }

    private var accountDetails: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                GuideSays(guide: "Pip", line: "Your lessons and journal travel with your account.")
                panelLabel("Signed in as")
                Text(store.accountEmail ?? "").font(.system(.headline, design: .rounded).weight(.bold))
                    .textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .center, spacing: 13) {
                    Stamp(name: "PathJournal", size: 44)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Practice history").font(.system(.headline, design: .rounded).weight(.heavy))
                        journalStatus.font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(Color.quietInk).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }.padding(15).background(Color.seaFoam, in: RoundedRectangle(cornerRadius: 18))
                if store.journalStatus == .retry || store.journalStatus == .unreadable {
                    Button("Try syncing again") {
                        Task { await store.pullJournal() }
                    }.frame(minHeight: 44)
                }
                if !accountMessage.isEmpty { FieldError(text: accountMessage) }
                Button("Sign out") { Task { await signOut() } }
                    .buttonStyle(ChunkyButtonStyle(prominent: false)).accessibilityIdentifier("account.logout")
                Text("Signing out turns off app blocking on this iPhone.").font(.footnote).foregroundStyle(Color.quietInk)
                Button("Delete account", role: .destructive) { confirmDelete = true }
                    .foregroundStyle(Color.alert).font(.body.weight(.semibold)).frame(minHeight: 46)
                    .accessibilityIdentifier("account.delete")
                    .alert("Delete your account?", isPresented: $confirmDelete) {
                        Button("Cancel", role: .cancel) {}
                        Button("Delete account", role: .destructive) { Task { await deleteAccount() } }
                    } message: { Text("This permanently deletes your UnlockDrill account and the practice history saved with it, online and on this iPhone. Blocking turns off, and you’ll need a new account to practice again.") }
                if busy { ProgressView().frame(maxWidth: .infinity) }
            }.padding(22).disabled(busy).frame(maxWidth: 560).frame(maxWidth: .infinity)
        }.navigationTitle("My account").navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var journalStatus: some View {
        switch store.journalStatus {
        case .checking: Text("Checking your saved lessons…")
        case .saving: Text("Saving to your account…")
        case .saved: Text("Saved to your account")
        case .retry: Text("On this iPhone. Connect to sync your changes.")
        case .unreadable: Text("We couldn’t read the saved copy. Sync is paused to protect it.")
        case .preview: Text("Simulator preview · Device only")
        }
    }

    private func panelLabel(_ title: String) -> some View {
        Text(title).font(.system(.headline, design: .rounded).weight(.heavy))
            .foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader).padding(.bottom, -8)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right").font(.body.bold()).foregroundStyle(Color.quietInk).accessibilityHidden(true)
    }

    private func settingsRow(art: String, title: String, detail: String, menu: Bool = false) -> some View {
        HStack(spacing: 14) {
            Stamp(name: art, size: 48)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(.headline, design: .rounded).weight(.heavy))
                Text(detail).font(.system(.subheadline, design: .rounded).weight(.medium)).foregroundStyle(Color.quietInk)
                    .fixedSize(horizontal: false, vertical: true)
            }.multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if menu {
                Image(systemName: "chevron.up.chevron.down").font(.body.bold()).foregroundStyle(Color.quietInk).accessibilityHidden(true)
            } else { chevron }
        }.padding(15).foregroundStyle(Color.ink).contentShape(Rectangle())
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(menu ? Color.clear : Color.line, lineWidth: 2))
    }

    private func slimRow(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol).font(.system(.body, design: .rounded).weight(.bold))
            .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading).contentShape(Rectangle())
    }
}


enum Cover: Identifiable {
    case lesson(LessonVisit)
    var id: String {
        switch self { case .lesson(let visit): return visit.id.uuidString }
    }
}

struct LessonVisit: Identifiable {
    let id = UUID()
    let entry: Entry
    let reviewing: Bool
}

