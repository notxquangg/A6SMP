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

/// Gear button + centre content + avatar, all real Liquid Glass.
struct TopBar<Center: View>: View {
    @State private var showSettings = false
    private let center: Center
    init(@ViewBuilder center: () -> Center) { self.center = center() }

    var body: some View {
        GlassEffectContainer(spacing: 4) {
            HStack(spacing: 10) {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape").font(.title3).frame(width: 44, height: 44)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)

                center.frame(maxWidth: .infinity)

                Image(systemName: "face.smiling").font(.title3)
                    .frame(width: 44, height: 44)
                    .glassEffect(.regular.interactive(), in: .circle)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .sheet(isPresented: $showSettings) {
            SettingsSheet().presentationDetents([.height(230)])
        }
    }
}

struct SettingsSheet: View {
    @Environment(Store.self) private var s
    var body: some View {
        VStack(spacing: 18) {
            Text(s.t("Settings", "Cài đặt")).font(.headline)
            Picker(s.t("Language", "Ngôn ngữ"), selection: Binding(get: { s.lang }, set: { s.setLang($0) })) {
                ForEach(Lang.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            Text("A6SMP Companion • v2.5").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(24)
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
        .padding(.horizontal, 14).frame(height: 44)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

/// Blocky mascot built from SwiftUI shapes; drag to spin it.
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
        .shadow(color: .black.opacity(0.25), radius: 18, y: 12)
    }
}
