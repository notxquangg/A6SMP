import SwiftUI

@main
struct A6SMPApp: App {
    @State private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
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
