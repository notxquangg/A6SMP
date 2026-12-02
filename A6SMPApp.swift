import SwiftUI

@main
struct A6SMPApp: App {
    @State private var store = Store()
    @State private var auth = AuthService()
    @State private var modrinth = ModrinthStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(auth)
                .environment(modrinth)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @Environment(Store.self) private var s
    @Environment(AuthService.self) private var auth
    @State private var ready = false

    var body: some View {
        ZStack {
            if !ready {
                Backdrop().overlay { ProgressView().tint(.white) }
            } else if auth.signedIn {
                MainTabs()
            } else {
                AuthView()
            }
        }
        .task {
            await auth.restore()
            s.sync = { saved, liked in
                Task { await auth.pushState(saved: saved, liked: liked) }
            }
            if let u = auth.user { s.saved = Set(u.saved); s.liked = Set(u.liked) }
            ready = true
        }
        .onChange(of: auth.user?.id) { _, _ in
            if let u = auth.user { s.saved = Set(u.saved); s.liked = Set(u.liked) }
        }
        .overlay(alignment: .bottom) {
            if let m = s.toast {
                Text(m)
                    .font(.footnote.bold())
                    .padding(.horizontal, 18).padding(.vertical, 10)
                    .glassEffect(.regular, in: .capsule)
                    .padding(.bottom, 110)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.4), value: s.toast)
    }
}

struct MainTabs: View {
    @Environment(Store.self) private var s
    var body: some View {
        TabView {
            Tab(s.t("Home", "T.chủ"), systemImage: "house.fill") { HomeView() }
            Tab(s.t("Server", "Máy chủ"), systemImage: "server.rack") { ServerView() }
            Tab(s.t("News", "Tin tức"), systemImage: "newspaper.fill") { NewsView() }
            Tab(s.t("Wiki", "Wiki"), systemImage: "book.fill") { WikiView() }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tint(Color(red: 1, green: 0.78, blue: 0.3))
    }
}
