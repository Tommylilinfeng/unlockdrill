import SwiftUI

struct FieldHome: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var tab = 0
    @State private var cover: Cover?
    @State private var blocking = false
    @State private var confirmDelete = false
    @State private var accountMessage = ""
    @State private var showPrivacy = false
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        Group {
            if !store.accountChecked {
                ProgressView("Opening your trail…").tint(.fern).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.white)
            } else if store.book.onboarded && store.accountEmail != nil {
                PracticeTabs(store: store, tab: $tab, blocker: blocker,
                             blocking: { blocking = true }, open: { cover = .lesson($0) }) {
                    settings
                }
                .id(blocker.asking)
                .transition(.opacity)
            } else { FieldEntry(store: store, blocker: blocker).transition(.opacity) }
        }.tint(.fern).preferredColorScheme(.light)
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
        } message: { Text("Your plan, lessons and journal are saved to your account, so signing in on another phone or at unlockdrill.com brings them back. App blocking uses Apple’s Screen Time: UnlockDrill gets private tokens for the apps you pick, never their names or how you use them, and they stay on this iPhone. Your account’s email and password are processed by Supabase. The app has no ads and sends no analytics events. UnlockDrill is independent SAT practice for ages 13 and up.") }
        .task { await store.connect() }
        .onAppear { blocker.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in blocker.refresh() }
        .onChange(of: blocker.asking) { asking in
            // The question sits above everything, so close anything presented rather than racing to present over it.
            if asking { blocking = false; cover = nil }
        }
        .overlay {
            // Shown as soon as the saved sign-in has been read, signed in or not, so blocked apps always have a way out.
            if blocker.asking && store.accountChecked {
                UnlockQuestion(store: store, blocker: blocker).accessibilityAddTraits(.isModal)
                    .transition(still ? .opacity : .move(edge: .bottom)).zIndex(1)
            }
        }
        .animation(still ? nil : .easeInOut(duration: 0.28), value: blocker.asking)
    }

    private func deleteAccount() async {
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
            accountMessage = "Your account was deleted."
        } catch { accountMessage = "Couldn’t connect. Check your connection and try again." }
    }
    private var settings: some View {
        NavigationView {
            List {
                Section("Practice plan") {
                    Picker("Subject", selection: $store.book.subject) { ForEach(Trail.allCases) { Text($0.rawValue).tag($0) } }
                    Picker("Weekly goal", selection: $store.book.days) { ForEach([2,3,5], id: \.self) { Text("\($0) days").tag($0) } }
                }
                Section("Account") {
                    if let email = store.accountEmail {
                        Text(email)
                        Button("Sign out") { Task {
                            do {
                                _ = try await store.service("return { ok: await window.unlockDrillService.logout() }")
                                await blocker.setEnabled(false)
                                store.useAccount(nil, email: nil)
                                tab = 0
                            } catch { accountMessage = "Couldn’t sign out. Try again." }
                        } }
                        Button("Delete account", role: .destructive) { confirmDelete = true }
                    }
                    if !accountMessage.isEmpty { Text(accountMessage).foregroundStyle(Color.quietInk) }
                }
                Section("App blocking") {
                    NavigationLink { BlockSettings(blocker: blocker) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Label("Block apps until a question", systemImage: "lock.shield")
                            Text(blocker.status).font(.footnote).foregroundStyle(Color.quietInk)
                        }
                    }
                }
                Section {
                    Button { showPrivacy = true } label: { Label("Privacy", systemImage: "hand.raised") }
                    Link(destination: URL(string: "https://unlockdrill.com/privacy")!) { Label("Privacy policy", systemImage: "doc.text") }
                    Button("Revisit welcome") { tab = 0; store.book.onboarded = false }
                } header: { Text("Preferences") } footer: {
                    Text("Independent SAT practice for ages 13 and up. SAT is a trademark registered by the College Board, which is not affiliated with, and does not endorse, UnlockDrill.")
                }
            }.navigationTitle("Settings")
            .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete account", role: .destructive) { Task { await deleteAccount() } }
            } message: { Text("This permanently deletes your UnlockDrill account and the practice history saved with it, online and on this iPhone. Blocking turns off, and you’ll need a new account to practice again.") }
        }.navigationViewStyle(.stack)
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

