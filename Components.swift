import SwiftUI

extension LinearGradient {
    static let gold = LinearGradient(
        colors: [Color(red: 1, green: 0.91, blue: 0.68), Color(red: 1, green: 0.71, blue: 0.28)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// Colourful backdrop so the glass has something to refract.
struct Backdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.37, green: 0.80, blue: 0.94),
                                    Color(red: 0.24, green: 0.50, blue: 0.86),
                                    Color(red: 0.06, green: 0.10, blue: 0.28)],
                           startPoint: .top, endPoint: .bottom)
            Circle().fill(Color.teal.opacity(0.35)).frame(width: 280, height: 280).blur(radius: 60).offset(x: -130, y: -250)
            Circle().fill(Color.purple.opacity(0.30)).frame(width: 320, height: 320).blur(radius: 60).offset(x: 150, y: 40)
            Circle().fill(Color.orange.opacity(0.22)).frame(width: 260, height: 260).blur(radius: 60).offset(x: -120, y: 320)
        }
        .ignoresSafeArea()
    }
}

struct TitleText: View {
    let en: String
    let vi: String
    @Environment(Store.self) private var s
    var body: some View { Text(s.t(en, vi)).font(.headline).foregroundStyle(.white.opacity(0.85)) }
}

struct GlassIconButton: View {
    let systemName: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName).font(.title3).frame(width: 48, height: 48)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
    }
}

// MARK: Player images (real Minecraft skins)

/// Tries each URL in turn and shows `placeholder` if every one fails.
struct RemoteImage<Placeholder: View>: View {
    private let urls: [URL]
    private let placeholder: Placeholder
    @State private var idx = 0

    init(_ urls: [URL?], @ViewBuilder placeholder: () -> Placeholder) {
        self.urls = urls.compactMap { $0 }
        self.placeholder = placeholder()
    }

    var body: some View {
        if idx < urls.count {
            AsyncImage(url: urls[idx]) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFit()
                case .failure:
                    placeholder.onAppear { idx += 1 }
                default:
                    ProgressView().tint(.white)
                }
            }
            .id(idx)
        } else {
            placeholder
        }
    }
}

private func skinName(_ name: String) -> String {
    name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
}

/// Full 3D render of a player's skin (mc-heads.net, with fallbacks).
struct PlayerRender: View {
    let name: String
    var body: some View {
        let n = skinName(name)
        RemoteImage([URL(string: "https://mc-heads.net/body/\(n)/600"),
                     URL(string: "https://mc-heads.net/player/\(n)/600"),
                     URL(string: "https://minotar.net/armor/body/\(n)/600.png")]) {
            Mascot()
        }
        .id(name)
    }
}

struct PlayerHead: View {
    let name: String
    var body: some View {
        let n = skinName(name)
        RemoteImage([URL(string: "https://mc-heads.net/avatar/\(n)/128"),
                     URL(string: "https://minotar.net/avatar/\(n)/128.png")]) {
            Image(systemName: "person.fill").font(.title3)
        }
        .id(name)
    }
}

/// Offline fallback when no skin image can be loaded.
struct Mascot: View {
    private let skin = LinearGradient(colors: [Color(red: 0.56, green: 0.95, blue: 0.89), Color(red: 0.25, green: 0.76, blue: 0.69)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing)
    private let ink = Color(white: 0.12)
    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 18).fill(skin).frame(width: 38, height: 80)
                .rotationEffect(.degrees(12), anchor: .top).offset(x: -100, y: 112)
            RoundedRectangle(cornerRadius: 18).fill(skin).frame(width: 38, height: 80)
                .rotationEffect(.degrees(-35), anchor: .top).offset(x: 96, y: 112)
            RoundedRectangle(cornerRadius: 30).fill(LinearGradient.gold).frame(width: 170, height: 132).offset(y: 104)
            RoundedRectangle(cornerRadius: 22).fill(skin).frame(width: 124, height: 114)
            HStack(spacing: 40) {
                RoundedRectangle(cornerRadius: 4).fill(ink).frame(width: 14, height: 16)
                RoundedRectangle(cornerRadius: 4).fill(ink).frame(width: 14, height: 16)
            }.offset(y: 48)
            RoundedRectangle(cornerRadius: 4).fill(ink).frame(width: 26, height: 8).offset(y: 86)
        }
        .frame(width: 240, height: 250)
    }
}

// MARK: Top bar (gear on the left, profile on the right)
private enum TopSheet: String, Identifiable {
    case settings, profile
    var id: String { rawValue }
}

struct TopBar<Center: View>: View {
    @Environment(AuthService.self) private var auth
    @State private var sheet: TopSheet?
    private let center: Center
    init(@ViewBuilder center: () -> Center) { self.center = center() }

    var body: some View {
        GlassEffectContainer(spacing: 4) {
            HStack(spacing: 10) {
                GlassIconButton(systemName: "gearshape") { sheet = .settings }
                center.frame(maxWidth: .infinity)
                Button { sheet = .profile } label: {
                    PlayerHead(name: auth.mcName)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .sheet(item: $sheet) { kind in
            switch kind {
            case .settings: SettingsSheet().presentationDetents([.medium, .large])
            case .profile: ProfileSheet().presentationDetents([.large])
            }
        }
    }
}

struct ServerPill: View {
    @Environment(Store.self) private var s
    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("SMP-1").font(.subheadline.bold())
                HStack(spacing: 8) {
                    Label("42ms", systemImage: "cellularbars")
                    Label("128", systemImage: "person.2.fill")
                }
                .font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button { s.copy("play.a6smp.net") } label: {
                VStack(spacing: 0) {
                    Text(s.t("Join", "Tham gia")).font(.footnote.bold())
                    Text(s.t("Copy link", "Sao chép liên kết")).font(.system(size: 8))
                }
                .padding(.horizontal, 8)
            }
            .buttonStyle(.glassProminent)
            .tint(.orange)
        }
        .padding(.leading, 16).padding(.trailing, 6).padding(.vertical, 6)
        .glassEffect(.regular, in: .capsule)
    }
}

struct SearchField: View {
    @Binding var text: String
    @Environment(Store.self) private var s
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(s.t("Search for something…", "Tìm kiếm…"), text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 14).frame(height: 48)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

/// Draws a pixel-art banner (see PixelArt.swift).
struct PixelBanner: View {
    let scene: PixelScene
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: scene.sky), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            let rows = scene.rows.map { Array($0) }
            guard let cols = rows.first?.count, cols > 0 else { return }
            let px = size.height / CGFloat(rows.count)
            let xOff = (size.width - px * CGFloat(cols)) / 2
            for (j, row) in rows.enumerated() {
                let y = CGFloat(j) * px
                if xOff > 0 {
                    if let c = PixelArt.palette[row[0]] {
                        ctx.fill(Path(CGRect(x: 0, y: y, width: xOff + 0.5, height: px + 0.5)), with: .color(c))
                    }
                    if let c = PixelArt.palette[row[cols - 1]] {
                        ctx.fill(Path(CGRect(x: xOff + px * CGFloat(cols) - 0.5, y: y, width: xOff + 1, height: px + 0.5)), with: .color(c))
                    }
                }
                for (i, ch) in row.enumerated() {
                    guard let c = PixelArt.palette[ch] else { continue }
                    ctx.fill(Path(CGRect(x: xOff + CGFloat(i) * px, y: y, width: px + 0.5, height: px + 0.5)), with: .color(c))
                }
            }
        }
    }
}
