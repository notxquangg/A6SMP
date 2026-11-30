import SwiftUI
import MapKit
import UIKit

enum Lang: String, CaseIterable, Identifiable {
    case en, vi
    var id: String { rawValue }
    var label: String { self == .en ? "English" : "Tiếng Việt" }
}

struct LText {
    let en: String
    let vi: String
    init(_ en: String, _ vi: String) { self.en = en; self.vi = vi }
    func callAsFunction(_ l: Lang) -> String { l == .en ? en : vi }
}

@MainActor @Observable
final class Store {
    var lang: Lang
    var liked: Set<String> = []
    var saved: Set<String> = []
    var toast: String?

    init() { lang = Lang(rawValue: UserDefaults.standard.string(forKey: "lang") ?? "") ?? .en }

    func t(_ en: String, _ vi: String) -> String { lang == .en ? en : vi }
    func setLang(_ l: Lang) { lang = l; UserDefaults.standard.set(l.rawValue, forKey: "lang") }
    func toggleLike(_ id: String) { if !liked.insert(id).inserted { liked.remove(id) } }
    func toggleSaved(_ id: String) { if !saved.insert(id).inserted { saved.remove(id) } }
    func copy(_ link: String) {
        UIPasteboard.general.string = link
        toast = t("Copied \(link)", "Đã sao chép \(link)")
        Task { try? await Task.sleep(for: .seconds(1.6)); toast = nil }
    }
}

struct Server: Identifiable {
    let id = UUID()
    let name: String
    let link: String
    let badge: LText?
    let gold: Bool
}

struct Place: Identifiable {
    let id: String
    let name: LText
    let lat: Double
    let lon: Double
    let servers: [Server]
    var coord: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }

    static let all: [Place] = [
        Place(id: "hanoi", name: LText("Hanoi, Vietnam", "Hà Nội, Việt Nam"), lat: 21.03, lon: 105.85, servers: [
            Server(name: "HN-01", link: "play.a6smp.net", badge: LText("Last joined", "Vừa tham gia"), gold: false),
            Server(name: "HN-GOLD+", link: "a6s.mp", badge: LText("A6SMP Gold+", "A6SMP Gold+"), gold: true),
            Server(name: "HN-GOLD", link: "a6smp.online", badge: LText("A6SMP Gold", "A6SMP Gold"), gold: true)]),
        Place(id: "hcmc", name: LText("Ho Chi Minh City, Vietnam", "TP. Hồ Chí Minh, Việt Nam"), lat: 10.78, lon: 106.70, servers: [
            Server(name: "SGN-01", link: "sgn.a6smp.net", badge: LText("Survival", "Sinh tồn"), gold: false),
            Server(name: "SGN-02", link: "creative.a6smp.net", badge: LText("Creative", "Sáng tạo"), gold: false)]),
        Place(id: "singapore", name: LText("Singapore", "Singapore"), lat: 1.35, lon: 103.82, servers: [
            Server(name: "SGP-01", link: "sgp.a6smp.net", badge: LText("Low ping", "Ping thấp"), gold: false)]),
        Place(id: "bangkok", name: LText("Bangkok, Thailand", "Bangkok, Thái Lan"), lat: 13.75, lon: 100.50, servers: [
            Server(name: "BKK-01", link: "bkk.a6smp.net", badge: LText("New", "Mới"), gold: true)]),
        Place(id: "tokyo", name: LText("Tokyo, Japan", "Tokyo, Nhật Bản"), lat: 35.68, lon: 139.69, servers: [
            Server(name: "TYO-01", link: "tyo.a6smp.net", badge: LText("Anime SMP", "Anime SMP"), gold: false)]),
        Place(id: "manila", name: LText("Manila, Philippines", "Manila, Philippines"), lat: 14.60, lon: 120.98, servers: [
            Server(name: "MNL-01", link: "mnl.a6smp.net", badge: LText("Bedrock only", "Chỉ Bedrock"), gold: false)]),
        Place(id: "florida", name: LText("Florida, USA", "Florida, Mỹ"), lat: 27.99, lon: -81.76, servers: [
            Server(name: "FL-US-2", link: "a6smpflorida.mcsh.io", badge: nil, gold: false)])
    ]
}

struct NewsItem: Identifiable {
    let id: String
    let date: LText
    let title: LText
    let likes: Int
    let emoji: String
    let colors: [Color]

    static let all: [NewsItem] = [
        NewsItem(id: "n1", date: LText("Jun 1", "1 Th6"), title: LText("A6SMP 2.5 arrives June 21st", "A6SMP 2.5 sẽ ra mắt ngày 21 tháng 6"), likes: 128, emoji: "🐥",
                 colors: [Color(red: 0.18, green: 0.44, blue: 0.85), Color(red: 0.11, green: 0.24, blue: 0.51)]),
        NewsItem(id: "n2", date: LText("May 31", "31 Th5"), title: LText("A6SMP Update Release v4.5 is live", "A6SMP Update Release v.4.5 đã ra mắt"), likes: 96, emoji: "🌸",
                 colors: [Color(red: 0.36, green: 0.54, blue: 0.32), Color(red: 0.18, green: 0.35, blue: 0.24)]),
        NewsItem(id: "n3", date: LText("May 20", "20 Th5"), title: LText("Community build contest winners announced", "Công bố người chiến thắng cuộc thi xây dựng"), likes: 214, emoji: "🏆",
                 colors: [Color(red: 0.42, green: 0.31, blue: 0.79), Color(red: 0.23, green: 0.16, blue: 0.45)])
    ]
}

struct WikiTag: Identifiable {
    let id: String
    let label: LText
    static let all: [WikiTag] = [
        WikiTag(id: "technical", label: LText("Technical", "Kỹ thuật")),
        WikiTag(id: "survival", label: LText("Survival", "Sinh tồn")),
        WikiTag(id: "vanilla", label: LText("Vanilla", "Vanilla")),
        WikiTag(id: "enchant", label: LText("Enchantments", "Phù phép")),
        WikiTag(id: "exclusive", label: LText("A6SMP exclusive", "Độc quyền A6SMP")),
        WikiTag(id: "weapons", label: LText("Weapons", "Vũ khí")),
        WikiTag(id: "recipes", label: LText("Recipes", "Công thức")),
        WikiTag(id: "plugins", label: LText("Plugins", "Plugins"))
    ]
}

struct WikiEntry: Identifiable {
    let id: String
    let icon: String
    let name: LText
    let desc: LText
    let tags: [String]
    var status: LText? = nil

    // Top row
    static let plugins: [WikiEntry] = [
        WikiEntry(id: "geyser", icon: "🌉", name: LText("Geyser", "Geyser"),
                  desc: LText("Lets Bedrock players join the Java server.", "Cho phép người chơi Bedrock vào máy chủ Java."), tags: ["technical", "plugins"]),
        WikiEntry(id: "bookshelf", icon: "📚", name: LText("Bookshelf Inspector", "Bookshelf Inspector"),
                  desc: LText("Shows the enchanting power of nearby bookshelves.", "Hiển thị sức mạnh phù phép của kệ sách xung quanh."), tags: ["technical", "plugins", "enchant"]),
        WikiEntry(id: "axiom", icon: "🧭", name: LText("Axiom Paper Plugin", "Axiom Paper Plugin"),
                  desc: LText("Server-side support for the Axiom builder tools.", "Hỗ trợ công cụ xây dựng Axiom phía máy chủ."), tags: ["technical", "plugins"]),
        WikiEntry(id: "terralith", icon: "🏔️", name: LText("Terralith", "Terralith"),
                  desc: LText("World generation with new biomes and terrain.", "Tạo thế giới với biome và địa hình mới."), tags: ["technical", "vanilla", "plugins"]),
        WikiEntry(id: "oayan", icon: "🤓", name: LText("OAYAN?", "OAYAN?"),
                  desc: LText("“Oh Are You A Nerd?” — an A6SMP exclusive.", "“Oh Are You A Nerd?” — độc quyền A6SMP."), tags: ["exclusive", "plugins"]),
        WikiEntry(id: "craftengine", icon: "⚙️", name: LText("CraftEngine", "CraftEngine"),
                  desc: LText("Adds custom items and crafting recipes.", "Thêm vật phẩm và công thức chế tạo tuỳ chỉnh."), tags: ["technical", "recipes", "plugins"])
    ]

    // Bottom row
    static let items: [WikiEntry] = [
        WikiEntry(id: "vnsword", icon: "🗡️", name: LText("Vietnam Sword", "Vietnam Sword"),
                  desc: LText("A regional sword that can no longer be obtained.", "Thanh kiếm theo vùng, hiện không thể nhận được."), tags: ["weapons", "exclusive"],
                  status: LText("Removed", "Đã loại bỏ")),
        WikiEntry(id: "bloodmoon", icon: "🌕", name: LText("Blood Moon", "Trăng Máu"),
                  desc: LText("Event with more mobs and rare drops.", "Sự kiện với nhiều quái hơn và vật phẩm hiếm."), tags: ["survival", "exclusive"],
                  status: LText("Blood Moon event", "Sự kiện Blood Moon")),
        WikiEntry(id: "netherkey", icon: "🗝️", name: LText("Nether Portal Key", "Nether Portal Key"),
                  desc: LText("Unlocks a fast-travel Nether portal.", "Mở khoá cổng Nether di chuyển nhanh."), tags: ["survival", "vanilla"]),
        WikiEntry(id: "goldenhead", icon: "👑", name: LText("Golden Head", "Đầu Vàng"),
                  desc: LText("A rare head dropped by special events.", "Đầu hiếm rơi từ các sự kiện đặc biệt."), tags: ["recipes", "exclusive"]),
        WikiEntry(id: "forestelytra", icon: "🦋", name: LText("Forest Elytra", "Elytra Rừng"),
                  desc: LText("A forest-themed elytra skin.", "Skin Elytra theo chủ đề rừng."), tags: ["exclusive", "vanilla"]),
        WikiEntry(id: "hami", icon: "🍈", name: LText("Hami Melon Slice", "Dưa Hami"),
                  desc: LText("Restores hunger with a short speed boost.", "Hồi đói và tăng tốc trong thời gian ngắn."), tags: ["recipes", "survival"])
    ]
}
