import SwiftUI

struct FieldHome: View {
    @ObservedObject var store: TrailStore
    @ObservedObject var blocker: BlockStore
    @State private var tab = 0
    @State private var cover: Cover?
    @State private var blocking = false
    @State private var confirmDelete = false
    @State private var account: AccountMode?
    @State private var accountMessage = ""
    @State private var showPrivacy = false

    var body: some View {
        Group {
            if store.book.onboarded {
                TabView(selection: $tab) {
                    practice.tabItem { Label("Practice", systemImage: "map.fill") }.tag(0)
                    journal.tabItem { Label("Journal", systemImage: "book.closed.fill") }.tag(1)
                    settings.tabItem { Label("Settings", systemImage: "slider.horizontal.3") }.tag(2)
                }
            } else { FieldEntry(store: store) }
        }.tint(.fern).preferredColorScheme(.light)
        .fullScreenCover(item: $cover) { cover in
            switch cover {
            case .lesson(let visit): FieldLesson(store: store, visit: visit) { self.cover = nil }
            case .unlock: UnlockQuestion(store: store, blocker: blocker)
            }
        }
        .sheet(isPresented: $blocking) {
            NavigationView {
                BlockSettings(blocker: blocker).toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { blocking = false } } }
            }.navigationViewStyle(.stack)
        }
        .sheet(item: $account) { mode in FieldAccount(store: store, initial: mode) { _ in account = nil } }
        .alert("Privacy", isPresented: $showPrivacy) {
            Button("Done", role: .cancel) {}
        } message: { Text("Your plan, saved answers and journal stay on this iPhone. App blocking uses Apple’s Screen Time: UnlockDrill gets private tokens for the apps you pick, never their names or how you use them, and they stay on this iPhone. If you use an online account, Supabase processes your email and password. The native lessons do not send answers or analytics events. UnlockDrill is independent SAT practice for adults 18 and over.") }
        .task { await store.connect() }
        .onAppear { blocker.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in blocker.refresh() }
        .onChange(of: blocker.asking) { asking in
            if asking { blocking = false; cover = .unlock } else if case .unlock = cover { cover = nil }
        }
    }

    private var practice: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Label("Field Notes Club", systemImage: "leaf.fill").font(.subheadline.weight(.semibold)).foregroundStyle(Color.pine)
                    Spacer()
                    Button { tab = 2 } label: { Image(systemName: "person.crop.circle").font(.title2).frame(width: 46, height: 46) }
                        .accessibilityLabel("Open settings")
                }
                FieldTitle(text: "Your trail")
                Picker("Practice subject", selection: $store.book.subject) {
                    Text("Reading & Writing").tag(Trail.reading)
                    Text("Math").tag(Trail.math)
                }.pickerStyle(.segmented)
                if let lesson = store.current(store.book.subject) {
                    let saved = store.book.checkpoint[lesson.id]?.ids == lesson.items.map(\.id)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Stamp(name: lesson.subject.badge, size: 29)
                            Text("Lesson \(lesson.number) · \(lesson.items.count) \(lesson.items.count == 1 ? "question" : "questions")").font(.subheadline.weight(.semibold))
                            Spacer()
                        }.foregroundStyle(lesson.subject.tint)
                        TrailScene(party: false, guide: lesson.subject.guide).frame(height: 124)
                        Text(lesson.title).font(.system(.title, design: .rounded).weight(.heavy)).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
                        if lesson.items.count > 1 {
                            Text("Also practice " + lesson.items.dropFirst().map { $0.topic.lowercased() }.joined(separator: " · ")).font(.subheadline).foregroundStyle(Color.quietInk)
                        }
                        TrailAction(label: saved ? "Resume lesson" : store.completed(lesson) ? "Practice again" : "Start lesson", icon: "play.fill", prominent: false) { start(lesson) }.padding(.top, 4)
                    }.padding(18).background(lesson.subject.wash, in: RoundedRectangle(cornerRadius: 26))
                } else { Text("This subject is unavailable. Choose the other subject or try again later.") }
                if store.book.onboarded { BlockCard(blocker: blocker) { blocking = true } }
                HStack { Text("Lesson path").font(.title2.bold()); Spacer(); Text("\(store.lessons(store.book.subject).count) lessons").font(.subheadline).foregroundStyle(Color.quietInk) }
                VStack(spacing: 0) {
                    let lessons = store.lessons(store.book.subject)
                    ForEach(lessons) { lesson in
                        PathStop(lesson: lesson, isCurrent: store.current(lesson.subject)?.id == lesson.id,
                                 complete: store.completed(lesson), last: lesson.number == lessons.count) { start(lesson) }
                    }
                }
            }.padding(.horizontal, 22).padding(.bottom, 18)
        }.background(Color.white)
    }
    private func start(_ lesson: TrailLesson) {
        cover = .lesson(LessonVisit(entry: store.pickUp(lesson), reviewing: false))
    }
    private var journal: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                FieldTitle(text: "Field journal")
                HStack(spacing: 14) {
                    Guide(name: "Pip", size: 66)
                    VStack(alignment: .leading) {
                        Text("This week").font(.headline)
                        Text("\(store.practiceDays) of \(store.book.days) practice days").foregroundStyle(Color.quietInk)
                        ProgressView(value: Double(min(store.practiceDays,store.book.days)), total: Double(store.book.days)).tint(.fern)
                    }
                }.padding().background(Color.mintPaper, in: RoundedRectangle(cornerRadius: 21))
                Text("Completed lessons").font(.title2.bold())
                if store.book.finished.isEmpty {
                    Text("Finish a lesson to see your answers and revisit missed questions here.").foregroundStyle(Color.quietInk)
                }
                ForEach(store.book.finished) { entry in
                    Button { cover = .lesson(LessonVisit(entry: entry, reviewing: true)) } label: {
                        HStack(spacing: 12) {
                            Stamp(name: entry.subject.badge, size: 46)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(store.entries(entry).first?.topic ?? entry.subject.rawValue).font(.headline)
                                Text("\(store.score(entry)) of \(entry.ids.count) correct").font(.subheadline).foregroundStyle(Color.quietInk)
                            }
                            Spacer(); Image(systemName: "chevron.right").font(.footnote.bold())
                        }.padding(.vertical, 6).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    Divider()
                }
                if !store.book.oldScores.isEmpty {
                    Text("Earlier scores").font(.headline)
                    ForEach(Trail.allCases) { trail in
                        if let score = store.book.oldScores[trail.rawValue] { Text("\(trail.rawValue) · \(score)").font(.subheadline).foregroundStyle(Color.quietInk) }
                    }
                }
            }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private func deleteAccount() async {
        accountMessage = ""
        do {
            let result = try await store.service("return await window.unlockDrillService.deleteAccount()")
            guard result["ok"] as? Bool == true else {
                accountMessage = result["error"] as? String ?? "Couldn’t delete your account. Try again."
                return
            }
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
                                store.useAccount(nil, email: nil)
                                tab = 0
                            } catch { accountMessage = "Couldn’t sign out. Try again." }
                        } }
                        Button("Delete account", role: .destructive) { confirmDelete = true }
                    } else {
                        Label("Practicing as a guest", systemImage: "person.crop.circle")
                        Button("Create account") { account = .register }
                        Button("Sign in") { account = .signIn }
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
                    Text("Independent SAT practice for adults 18 and over. SAT is a trademark registered by the College Board, which is not affiliated with, and does not endorse, UnlockDrill.")
                }
            }.navigationTitle("Settings")
            .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete account", role: .destructive) { Task { await deleteAccount() } }
            } message: { Text("This permanently deletes your UnlockDrill account and the practice history saved with it, online and on this iPhone. You can keep practicing as a guest.") }
        }.navigationViewStyle(.stack)
    }
}

enum Cover: Identifiable {
    case lesson(LessonVisit), unlock
    var id: String {
        switch self { case .lesson(let visit): return visit.id.uuidString; case .unlock: return "unlock" }
    }
}

struct LessonVisit: Identifiable {
    let id = UUID()
    let entry: Entry
    let reviewing: Bool
}

