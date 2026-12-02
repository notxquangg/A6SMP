import SwiftUI
import MapKit

// MARK: Home
struct HomeView: View {
    @Environment(Store.self) private var s
    @Environment(AuthService.self) private var auth
    @State private var drag: CGSize = .zero
    @State private var bob = false

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 4) {
                Text("A6SMP")
                    .font(.system(size: 36, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .shadow(color: .blue.opacity(0.6), radius: 14, y: 6)
                PlayerRender(name: auth.mcName)
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)
                    .offset(y: bob ? -6 : 6)
                    .rotation3DEffect(.degrees(Double(drag.width) / 5), axis: (x: 0, y: 1, z: 0))
                    .gesture(
                        DragGesture()
                            .onChanged { drag = $0.translation }
                            .onEnded { _ in withAnimation(.spring(duration: 0.6, bounce: 0.4)) { drag = .zero } }
                    )
                VStack(spacing: 6) {
                    Text(s.t("Welcome back,", "Chào mừng quay trở lại,")).font(.callout).foregroundStyle(.white.opacity(0.8))
                    HStack(spacing: 8) {
                        Text(auth.user?.username ?? s.t("Guest", "Khách")).font(.title.bold())
                        Text(auth.user?.tier ?? "Guest")
                            .font(.caption2.bold()).foregroundStyle(.black)
                            .padding(.horizontal, 9).padding(.vertical, 3)
                            .background(LinearGradient.gold, in: Capsule())
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .top) { TopBar { ServerPill() } }
        .onAppear { withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { bob = true } }
    }
}

// MARK: Server (real Apple Maps satellite)
struct ServerView: View {
    @Environment(Store.self) private var s
    @State private var pos: MapCameraPosition = .camera(MapCamera(centerCoordinate: Place.all[0].coord, distance: 2_600_000))
    @State private var sel: String? = "hanoi"
    @State private var expanded = true

    private var place: Place { Place.all.first { $0.id == sel } ?? Place.all[0] }

    var body: some View {
        Map(position: $pos, selection: $sel) {
            ForEach(Place.all) { p in
                Marker(p.name(s.lang).components(separatedBy: ",")[0], systemImage: "server.rack", coordinate: p.coord)
                    .tint(p.id == sel ? Color.orange : Color.green)
                    .tag(p.id)
            }
        }
        .mapStyle(.hybrid(elevation: .realistic))
        .safeAreaInset(edge: .top) { TopBar { Color.clear.frame(height: 48).allowsHitTesting(false) } }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                LocationChips(selection: $sel)
                PlaceCard(place: place, expanded: $expanded)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
        }
        .onChange(of: sel) { _, id in focus(id) }
    }

    private func focus(_ id: String?) {
        guard let p = Place.all.first(where: { $0.id == id }) else { return }
        withAnimation(.smooth(duration: 1.2)) {
            pos = .camera(MapCamera(centerCoordinate: p.coord, distance: 1_800_000))
        }
    }
}

struct LocationChips: View {
    @Binding var selection: String?
    @Environment(Store.self) private var s
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            GlassEffectContainer(spacing: 4) {
                HStack(spacing: 8) {
                    ForEach(Place.all) { p in
                        let on = selection == p.id
                        let g: Glass = on ? Glass.regular.tint(.orange).interactive() : Glass.regular.interactive()
                        Button { selection = p.id } label: {
                            Text(p.name(s.lang).components(separatedBy: ",")[0])
                                .font(.footnote.bold()).padding(.horizontal, 14).frame(height: 36)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(g, in: .capsule)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }
}

struct PlaceCard: View {
    let place: Place
    @Binding var expanded: Bool
    @Environment(Store.self) private var s

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Capsule().fill(Color.white.opacity(0.4)).frame(width: 40, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.smooth) { expanded.toggle() } }
                .gesture(DragGesture(minimumDistance: 8).onEnded { v in
                    withAnimation(.smooth) { expanded = v.translation.height < 0 }
                })
            Text(s.t("Location", "Vị trí")).font(.caption2.bold()).textCase(.uppercase).foregroundStyle(.secondary)
            Text(place.name(s.lang)).font(.title3.bold())
            if expanded {
                ForEach(place.servers) { sv in serverRow(sv) }
            } else {
                Text(s.t("\(place.servers.count) servers · swipe up", "\(place.servers.count) máy chủ · vuốt lên"))
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 18).padding(.bottom, 16).padding(.top, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 32))
    }

    private func serverRow(_ sv: Server) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(sv.name).font(.subheadline.bold())
                    if let b = sv.badge {
                        Text(b(s.lang)).font(.system(size: 9, weight: .bold))
                            .foregroundStyle(sv.gold ? Color.black : Color.white)
                            .padding(.horizontal, 8).padding(.vertical, 2)
                            .background(sv.gold ? AnyShapeStyle(LinearGradient.gold) : AnyShapeStyle(Color.white.opacity(0.22)), in: Capsule())
                    }
                }
                Text(sv.link).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { s.copy(sv.link) } label: {
                VStack(spacing: 0) {
                    Text(s.t("Join", "Tham gia")).font(.footnote.bold())
                    Text("Bedrock").font(.system(size: 8))
                }
            }
            .buttonStyle(.glass)
        }
    }
}

// MARK: News
struct NewsView: View {
    var body: some View {
        ZStack {
            Backdrop()
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(NewsItem.all) { NewsCard(item: $0) }
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .top) { TopBar { TitleText(en: "News", vi: "Tin tức") } }
    }
}

struct NewsCard: View {
    let item: NewsItem
    @Environment(Store.self) private var s
    var body: some View {
        let liked = s.liked.contains(item.id)
        let saved = s.saved.contains(item.id)
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                PixelBanner(scene: PixelArt.scene(item.art))
                Text("A6SMP")
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 0, x: 2, y: 2)
                    .padding(14)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            Text(item.date(s.lang)).font(.caption.bold()).textCase(.uppercase).foregroundStyle(.secondary).padding(.horizontal, 6)
            Text(item.title(s.lang)).font(.headline).padding(.horizontal, 6)
            Text(item.blurb(s.lang)).font(.subheadline).foregroundStyle(.secondary).padding(.horizontal, 6)
            GlassEffectContainer(spacing: 4) {
                HStack(spacing: 10) {
                    Button { s.toggleSaved(item.id) } label: { Image(systemName: saved ? "bookmark.fill" : "bookmark") }
                        .buttonStyle(.glass).buttonBorderShape(.circle)
                    Button { s.toggleLike(item.id) } label: {
                        Label("\(item.likes + (liked ? 1 : 0))", systemImage: liked ? "heart.fill" : "heart")
                    }
                    .buttonStyle(.glass)
                    ShareLink(item: "A6SMP — \(item.title(s.lang))") { Image(systemName: "square.and.arrow.up") }
                        .buttonStyle(.glass).buttonBorderShape(.circle)
                }
            }
            .padding(.horizontal, 6).padding(.bottom, 6)
        }
        .padding(10)
        .glassEffect(.regular, in: .rect(cornerRadius: 30))
    }
}

// MARK: Wiki: row 1 = plugins, row 2 = items, each scrolls horizontally
struct WikiView: View {
    @Environment(Store.self) private var s
    @Environment(ModrinthStore.self) private var mr
    @State private var q = ""
    @State private var tag: String?
    @State private var pick: WikiEntry?

    private func filtered(_ list: [WikiEntry]) -> [WikiEntry] {
        list.filter { e in
            (tag.map { e.tags.contains($0) } ?? true) &&
            (q.isEmpty || e.name(s.lang).localizedCaseInsensitiveContains(q))
        }
    }

    var body: some View {
        ZStack {
            Backdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ArticleOfDay { pick = WikiEntry.plugins.first { $0.id == "veinminer" } }
                    TagChips(selected: $tag)
                    WikiRow(title: s.t("Plugins", "Plugins"), items: filtered(WikiEntry.plugins), pick: $pick)
                    WikiRow(title: s.t("Items", "Vật phẩm"), items: filtered(WikiEntry.items), pick: $pick)
                }
                .padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .top) { TopBar { SearchField(text: $q) } }
        .sheet(item: $pick) { e in WikiSheet(entry: e).presentationDetents([.medium, .large]).presentationDragIndicator(.visible) }
        .task { await mr.load(slugs: WikiEntry.plugins.compactMap(\.slug)) }
    }
}

struct ArticleOfDay: View {
    let onTap: () -> Void
    @Environment(Store.self) private var s
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(s.t("Article of the day", "Bài viết của ngày")).font(.caption2.bold()).textCase(.uppercase).foregroundStyle(.secondary)
                    Text(s.t("VeinMiner & Enchantment Guide", "Hướng dẫn VeinMiner & Phù phép")).font(.headline).multilineTextAlignment(.leading)
                }
                Spacer()
                Text("⛏️").font(.system(size: 30)).frame(width: 56, height: 56)
                    .background(LinearGradient.gold, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(18)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 30))
        .padding(.horizontal, 18)
    }
}

struct TagChips: View {
    @Binding var selected: String?
    @Environment(Store.self) private var s
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            GlassEffectContainer(spacing: 4) {
                LazyHGrid(rows: [GridItem(.fixed(36)), GridItem(.fixed(36))], spacing: 8) {
                    ForEach(WikiTag.all) { t in
                        let on = selected == t.id
                        let g: Glass = on ? Glass.regular.tint(.yellow).interactive() : Glass.regular.interactive()
                        Button { selected = on ? nil : t.id } label: {
                            Text(t.label(s.lang)).font(.footnote.bold()).padding(.horizontal, 14).frame(height: 36)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(g, in: .capsule)
                    }
                }
                .padding(.horizontal, 18)
            }
        }
        .frame(height: 80)
    }
}

struct WikiRow: View {
    let title: String
    let items: [WikiEntry]
    @Binding var pick: WikiEntry?
    @Environment(Store.self) private var s
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.caption.bold()).textCase(.uppercase).foregroundStyle(.secondary)
                Spacer()
                Text("\(items.count)").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 22)
            ScrollView(.horizontal, showsIndicators: false) {
                GlassEffectContainer(spacing: 4) {
                    HStack(spacing: 12) {
                        if items.isEmpty {
                            Text(s.t("No results", "Không có kết quả")).font(.footnote).foregroundStyle(.secondary).frame(height: 128)
                        }
                        ForEach(items) { e in
                            Button { pick = e } label: { WikiTile(entry: e) }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 18).padding(.vertical, 4)
                }
            }
        }
    }
}

/// Real plugin icon from Modrinth when available, emoji otherwise.
struct WikiIcon: View {
    let entry: WikiEntry
    var size: CGFloat = 52
    @Environment(ModrinthStore.self) private var mr

    var body: some View {
        if let url = entry.slug.flatMap({ mr.projects[$0.lowercased()]?.iconURL }) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                default: Text(entry.icon).font(.system(size: size * 0.6))
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        } else {
            Text(entry.icon).font(.system(size: size * 0.7)).frame(width: size, height: size)
        }
    }
}

struct WikiTile: View {
    let entry: WikiEntry
    @Environment(Store.self) private var s
    var body: some View {
        VStack(spacing: 8) {
            WikiIcon(entry: entry, size: 50)
            Text(entry.name(s.lang)).font(.caption.bold()).multilineTextAlignment(.center).lineLimit(2)
            if let st = entry.status {
                Text(st(s.lang)).font(.system(size: 8, weight: .heavy)).textCase(.uppercase).foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 6)
        .frame(width: 112, height: 128)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
    }
}

struct WikiSheet: View {
    let entry: WikiEntry
    @Environment(Store.self) private var s
    @Environment(ModrinthStore.self) private var mr
    @Environment(\.openURL) private var openURL

    private var live: ModrinthProject? { entry.slug.flatMap { mr.projects[$0.lowercased()] } }
    private var pageURL: URL? { live?.pageURL ?? entry.link.flatMap { URL(string: $0) } }
    private func compact(_ n: Int?) -> String { (n ?? 0).formatted(.number.notation(.compactName)) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                WikiIcon(entry: entry, size: 84)
                Text(entry.name(s.lang)).font(.title2.bold())
                if let st = entry.status {
                    Text(st(s.lang)).font(.caption2.bold()).textCase(.uppercase).foregroundStyle(.orange)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(entry.tags, id: \.self) { id in
                            if let t = WikiTag.all.first(where: { $0.id == id }) {
                                Text(t.label(s.lang)).font(.caption2.bold())
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(Color.white.opacity(0.15), in: Capsule())
                            }
                        }
                    }
                }
                Text(entry.desc(s.lang)).font(.body).frame(maxWidth: .infinity, alignment: .leading)
                if let l = live {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Modrinth").font(.caption.bold()).textCase(.uppercase).foregroundStyle(.secondary)
                        Text(l.description).font(.callout)
                        HStack(spacing: 14) {
                            Label(compact(l.downloads), systemImage: "arrow.down.circle")
                            Label(compact(l.followers), systemImage: "heart")
                        }
                        .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(.regular, in: .rect(cornerRadius: 20))
                }
                if let url = pageURL {
                    Button { openURL(url) } label: {
                        Label(s.t("Open original page", "Mở trang gốc"), systemImage: "arrow.up.right.square").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent).tint(.orange).controlSize(.large)
                }
                if let src = live?.sourceURL {
                    Button { openURL(src) } label: {
                        Label(s.t("Source code", "Mã nguồn"), systemImage: "chevron.left.forwardslash.chevron.right").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass).controlSize(.large)
                }
            }
            .padding(24)
        }
    }
}
