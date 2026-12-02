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
    @ObservationIgnored var sync: ((Set<String>, Set<String>) -> Void)?

    init() { lang = Lang(rawValue: UserDefaults.standard.string(forKey: "lang") ?? "") ?? .en }

    func t(_ en: String, _ vi: String) -> String { lang == .en ? en : vi }
    func setLang(_ l: Lang) { lang = l; UserDefaults.standard.set(l.rawValue, forKey: "lang") }
    func toggleLike(_ id: String) {
        if !liked.insert(id).inserted { liked.remove(id) }
        sync?(saved, liked)
    }
    func toggleSaved(_ id: String) {
        if !saved.insert(id).inserted { saved.remove(id) }
        sync?(saved, liked)
    }
    func copy(_ link: String) {
        UIPasteboard.general.string = link
        toast = t("Copied \(link)", "Đã sao chép \(link)")
        Task { try? await Task.sleep(for: .seconds(1.6)); toast = nil }
    }
}

// MARK: Servers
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

// MARK: News
struct NewsItem: Identifiable {
    let id: String
    let date: LText
    let title: LText
    let blurb: LText
    let likes: Int
    let art: String

    static let all: [NewsItem] = [
        NewsItem(id: "n1", date: LText("Jun 1", "1 Th6"),
                 title: LText("A6SMP 2.5 arrives June 21st", "A6SMP 2.5 sẽ ra mắt ngày 21 tháng 6"),
                 blurb: LText("The next big update is scheduled for June 21st. Patch notes will be posted here when it goes live.",
                              "Bản cập nhật lớn tiếp theo dự kiến vào ngày 21 tháng 6. Ghi chú cập nhật sẽ được đăng tại đây khi phát hành."),
                 likes: 128, art: "duck"),
        NewsItem(id: "n2", date: LText("May 31", "31 Th5"),
                 title: LText("A6SMP Update Release v4.5 is live", "A6SMP Update Release v.4.5 đã ra mắt"),
                 blurb: LText("Update v4.5 is now available on the server. Restart your game and rejoin to see the changes.",
                              "Bản cập nhật v4.5 đã có trên máy chủ. Hãy khởi động lại game và vào lại để thấy thay đổi."),
                 likes: 96, art: "blossom"),
        NewsItem(id: "n3", date: LText("May 20", "20 Th5"),
                 title: LText("Community build contest winners announced", "Công bố người chiến thắng cuộc thi xây dựng"),
                 blurb: LText("Thanks to everyone who entered. The winning builds are open to visit on the server.",
                              "Cảm ơn tất cả mọi người đã tham gia. Các công trình thắng cuộc đang mở để tham quan trên máy chủ."),
                 likes: 214, art: "trophy")
    ]
}

// MARK: Wiki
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
    let icon: String            // emoji fallback
    let name: LText
    let desc: LText             // detailed description
    let tags: [String]
    var status: LText? = nil
    var slug: String? = nil     // Modrinth project slug: real icon + live info
    var link: String? = nil     // original page when there is no Modrinth data

    // Top row
    static let plugins: [WikiEntry] = [
        WikiEntry(id: "geyser", icon: "🌉", name: LText("Geyser", "Geyser"),
                  desc: LText("Geyser is a bridge that lets Minecraft: Bedrock Edition players on phones, consoles and Windows join a Java Edition server. It translates the Bedrock protocol into the Java protocol in real time, so Java and Bedrock players share one world. The default Bedrock port is 19132, and a few Java-only mechanics behave differently on Bedrock.",
                              "Geyser là cầu nối cho phép người chơi Minecraft Bedrock Edition trên điện thoại, console và Windows tham gia máy chủ Java Edition. Nó dịch giao thức Bedrock sang Java theo thời gian thực nên người chơi Java và Bedrock cùng chơi trong một thế giới. Cổng Bedrock mặc định là 19132 và một vài cơ chế chỉ có trên Java sẽ hoạt động khác trên Bedrock."),
                  tags: ["technical", "plugins"], slug: "geyser", link: "https://geysermc.org"),
        WikiEntry(id: "floodgate", icon: "🚪", name: LText("Floodgate", "Floodgate"),
                  desc: LText("Floodgate works together with Geyser so Bedrock players can join an online-mode server without owning a Java Edition account. Bedrock players are verified through their Xbox account, and their names usually get a prefix so they never clash with Java names.",
                              "Floodgate hoạt động cùng Geyser để người chơi Bedrock vào được máy chủ online-mode mà không cần tài khoản Java Edition. Người chơi Bedrock được xác thực qua tài khoản Xbox và tên của họ thường có tiền tố để không trùng với tên người chơi Java."),
                  tags: ["technical", "plugins"], slug: "floodgate", link: "https://geysermc.org/wiki/floodgate/"),
        WikiEntry(id: "viaversion", icon: "🔀", name: LText("ViaVersion", "ViaVersion"),
                  desc: LText("ViaVersion lets players on newer Minecraft versions join a server that runs an older version, so nobody has to downgrade their game. Pair it with ViaBackwards to let older clients join as well.",
                              "ViaVersion cho phép người chơi dùng phiên bản Minecraft mới hơn vào máy chủ chạy phiên bản cũ hơn nên không ai phải hạ cấp game. Dùng cùng ViaBackwards để người chơi phiên bản cũ cũng vào được."),
                  tags: ["technical", "plugins"], slug: "viaversion", link: "https://viaversion.com"),
        WikiEntry(id: "viabackwards", icon: "⏪", name: LText("ViaBackwards", "ViaBackwards"),
                  desc: LText("ViaBackwards is the companion to ViaVersion that lets older clients join a newer server. Blocks and items that older versions don't have are shown as the closest older equivalent.",
                              "ViaBackwards là phần đi kèm ViaVersion, cho phép client phiên bản cũ vào máy chủ mới hơn. Các khối và vật phẩm mà bản cũ không có sẽ được hiển thị bằng vật phẩm cũ tương đương gần nhất."),
                  tags: ["technical", "plugins"], slug: "viabackwards", link: "https://github.com/ViaVersion/ViaBackwards"),
        WikiEntry(id: "terralith", icon: "🏔️", name: LText("Terralith", "Terralith"),
                  desc: LText("Terralith is a world generation data pack that adds a large set of new biomes and reshapes the terrain while still using vanilla blocks. It only changes world generation, so it works with the normal game. Chunks that are already generated stay as they are; only newly explored land uses the new terrain.",
                              "Terralith là data pack tạo thế giới, thêm nhiều biome mới và định hình lại địa hình nhưng vẫn dùng khối của bản gốc. Nó chỉ thay đổi cách tạo thế giới nên vẫn chơi như bình thường. Các chunk đã tạo sẽ giữ nguyên; chỉ vùng đất mới khám phá mới dùng địa hình mới."),
                  tags: ["technical", "vanilla", "plugins"], slug: "terralith", link: "https://modrinth.com/datapack/terralith"),
        WikiEntry(id: "craftengine", icon: "⚙️", name: LText("CraftEngine", "CraftEngine"),
                  desc: LText("CraftEngine is a server plugin for adding custom content such as items, blocks, furniture and crafting recipes. It can build the matching resource pack so custom content gets its own models and textures.",
                              "CraftEngine là plugin máy chủ để thêm nội dung tuỳ chỉnh như vật phẩm, khối, đồ nội thất và công thức chế tạo. Nó có thể tạo resource pack tương ứng để nội dung tuỳ chỉnh có model và texture riêng."),
                  tags: ["technical", "recipes", "plugins"], slug: "craftengine", link: "https://modrinth.com/plugin/craftengine"),
        WikiEntry(id: "axiom", icon: "🧭", name: LText("Axiom Paper Plugin", "Axiom Paper Plugin"),
                  desc: LText("This is the server-side part of Axiom, a building and editing tool. Players need the Axiom client mod, and the server decides who may use it through permissions (operators work by default).",
                              "Đây là phần phía máy chủ của Axiom, công cụ xây dựng và chỉnh sửa. Người chơi cần cài mod Axiom ở client, còn máy chủ quyết định ai được dùng thông qua quyền (operator mặc định được dùng)."),
                  tags: ["technical", "plugins"], slug: "axiom-paper-plugin", link: "https://modrinth.com/plugin/axiom-paper-plugin"),
        WikiEntry(id: "bookshelf", icon: "📚", name: LText("Bookshelf Inspector", "Bookshelf Inspector"),
                  desc: LText("A Gamemode 4 data pack for Chiseled Bookshelves: stand still and look at a book to see its name, the enchantments on an enchanted book, or the author of a written book, without taking it out of the shelf.",
                              "Data pack của Gamemode 4 cho Chiseled Bookshelf: đứng yên và nhìn vào một cuốn sách để xem tên, phù phép của sách phù phép hoặc tác giả của sách đã viết mà không cần lấy sách ra khỏi kệ."),
                  tags: ["technical", "enchant", "plugins"], slug: "gm4-bookshelf-inspector", link: "https://modrinth.com/datapack/gm4-bookshelf-inspector"),
        WikiEntry(id: "veinminer", icon: "⛏️", name: LText("VeinMiner", "VeinMiner"),
                  desc: LText("VeinMiner lets you break a whole vein of ore, or a whole tree, by mining one block while holding the activation key (usually sneaking). Tools, blocks and limits are configurable, and the VeinMiner Enchantment add-on brings the ability as an enchantment.",
                              "VeinMiner cho phép đào cả một mạch quặng hoặc cả một cái cây chỉ bằng cách phá một khối khi giữ phím kích hoạt (thường là ngồi xuống). Công cụ, khối và giới hạn đều có thể cấu hình, còn VeinMiner Enchantment đưa khả năng này vào dưới dạng phù phép."),
                  tags: ["technical", "enchant", "plugins"], slug: "veinminer", link: "https://github.com/2008Choco/VeinMiner"),
        WikiEntry(id: "luckperms", icon: "🛡️", name: LText("LuckPerms", "LuckPerms"),
                  desc: LText("LuckPerms manages permissions with groups, inheritance and temporary ranks, and comes with a web editor. A typical setup gives ranks such as Member and Gold different commands.",
                              "LuckPerms quản lý quyền theo nhóm, kế thừa và rank tạm thời, kèm trình chỉnh sửa trên web. Thông thường mỗi rank như Member hay Gold sẽ có các lệnh khác nhau."),
                  tags: ["technical", "plugins"], slug: "luckperms", link: "https://luckperms.net"),
        WikiEntry(id: "coreprotect", icon: "🔍", name: LText("CoreProtect", "CoreProtect"),
                  desc: LText("CoreProtect logs block changes and container use so staff can see who changed what and roll back griefing. In game, run /co inspect and click a block to see its history.",
                              "CoreProtect ghi lại thay đổi khối và việc dùng rương để quản trị viên biết ai đã làm gì và khôi phục khi bị phá hoại. Trong game, dùng /co inspect rồi bấm vào khối để xem lịch sử."),
                  tags: ["technical", "survival", "plugins"], slug: "coreprotect", link: "https://coreprotect.net"),
        WikiEntry(id: "chunky", icon: "🗺️", name: LText("Chunky", "Chunky"),
                  desc: LText("Chunky pre-generates the world so exploring doesn't cause lag. Staff set a radius with /chunky radius and begin with /chunky start.",
                              "Chunky tạo trước thế giới để việc khám phá không gây lag. Quản trị viên đặt bán kính bằng /chunky radius rồi bắt đầu bằng /chunky start."),
                  tags: ["technical", "plugins"], slug: "chunky", link: "https://github.com/pop4959/Chunky"),
        WikiEntry(id: "spark", icon: "⚡", name: LText("spark", "spark"),
                  desc: LText("spark is a performance profiler that shows what causes lag: ticks, CPU and memory. Run /spark profiler start, then stop it to get a shareable report.",
                              "spark là công cụ đo hiệu năng cho biết nguyên nhân gây lag: tick, CPU và bộ nhớ. Chạy /spark profiler start rồi dừng lại để nhận báo cáo có thể chia sẻ."),
                  tags: ["technical", "plugins"], slug: "spark", link: "https://spark.lucko.me"),
        WikiEntry(id: "oayan", icon: "🤓", name: LText("OAYAN?", "OAYAN?"),
                  desc: LText("“Oh Are You A Nerd?” — a plugin made for the A6SMP community.",
                              "“Oh Are You A Nerd?” — plugin được làm riêng cho cộng đồng A6SMP."),
                  tags: ["exclusive", "plugins"])
    ]

    // Bottom row
    static let items: [WikiEntry] = [
        WikiEntry(id: "vnsword", icon: "🗡️", name: LText("Vietnam Sword", "Vietnam Sword"),
                  desc: LText("A regional sword that was part of the A6SMP item pool. It has been removed and can no longer be obtained.",
                              "Thanh kiếm theo vùng từng nằm trong danh sách vật phẩm của A6SMP. Hiện đã bị loại bỏ và không thể nhận được nữa."),
                  tags: ["weapons", "exclusive"], status: LText("Removed", "Đã loại bỏ")),
        WikiEntry(id: "bloodmoon", icon: "🌕", name: LText("Blood Moon", "Trăng Máu"),
                  desc: LText("A special event on the server. Check the News tab for when it happens and what changes while it lasts.",
                              "Sự kiện đặc biệt trên máy chủ. Xem tab Tin tức để biết khi nào diễn ra và những gì thay đổi trong thời gian đó."),
                  tags: ["survival", "exclusive"], status: LText("Blood Moon event", "Sự kiện Blood Moon")),
        WikiEntry(id: "netherkey", icon: "🗝️", name: LText("Nether Portal Key", "Nether Portal Key"),
                  desc: LText("A custom key item connected to Nether portals on the server. Ask staff or check the News tab for how to get one.",
                              "Vật phẩm chìa khoá tuỳ chỉnh liên quan đến cổng Nether trên máy chủ. Hãy hỏi quản trị viên hoặc xem tab Tin tức để biết cách nhận."),
                  tags: ["survival", "exclusive"]),
        WikiEntry(id: "goldenhead", icon: "👑", name: LText("Golden Head", "Đầu Vàng"),
                  desc: LText("A healing item in the style of the golden apple, usually made with a player head. Details on this server may differ from the classic version.",
                              "Vật phẩm hồi máu kiểu táo vàng, thường được chế tạo bằng đầu người chơi. Chi tiết trên máy chủ này có thể khác phiên bản cổ điển."),
                  tags: ["recipes", "exclusive"]),
        WikiEntry(id: "forestelytra", icon: "🦋", name: LText("Forest Elytra", "Elytra Rừng"),
                  desc: LText("A forest-themed elytra. It glides like a normal elytra; the difference is the look.",
                              "Elytra theo chủ đề rừng. Lượn giống elytra thường, điểm khác biệt là vẻ ngoài."),
                  tags: ["exclusive", "vanilla"]),
        WikiEntry(id: "hami", icon: "🍈", name: LText("Hami Melon Slice", "Dưa Hami"),
                  desc: LText("A custom food item based on the hami melon. Eat it to restore hunger.",
                              "Vật phẩm thức ăn tuỳ chỉnh làm từ dưa hami. Ăn để hồi thanh đói."),
                  tags: ["recipes", "survival"]),
        WikiEntry(id: "totem", icon: "🧿", name: LText("Totem of Undying", "Totem of Undying"),
                  desc: LText("Hold it in either hand and it saves you from death once, restoring some health and granting regeneration, absorption and fire resistance. It is dropped by Evokers, found in Woodland Mansions and raids.",
                              "Cầm ở một trong hai tay, nó cứu bạn khỏi cái chết một lần, hồi một ít máu và cho hiệu ứng hồi máu, hấp thụ và chống cháy. Rơi ra từ Evoker, xuất hiện ở Woodland Mansion và các cuộc đột kích."),
                  tags: ["survival", "vanilla"], link: "https://minecraft.wiki/w/Totem_of_Undying"),
        WikiEntry(id: "egapple", icon: "🍎", name: LText("Enchanted Golden Apple", "Táo Vàng Phù Phép"),
                  desc: LText("Gives strong absorption, regeneration, resistance and fire resistance for a short time. It can't be crafted any more and is found only as loot in structure chests.",
                              "Mang lại hấp thụ, hồi máu, kháng sát thương và chống cháy mạnh trong thời gian ngắn. Không thể chế tạo nữa và chỉ có trong rương của các công trình."),
                  tags: ["survival", "vanilla"], link: "https://minecraft.wiki/w/Enchanted_Golden_Apple"),
        WikiEntry(id: "elytra", icon: "🪽", name: LText("Elytra", "Elytra"),
                  desc: LText("Wings that let you glide; firework rockets give you a boost. The only source is the item frame on an End ship in an End City.",
                              "Đôi cánh giúp bạn lượn; pháo hoa giúp tăng tốc. Nguồn duy nhất là khung vật phẩm trên tàu End trong End City."),
                  tags: ["vanilla", "survival"], link: "https://minecraft.wiki/w/Elytra"),
        WikiEntry(id: "netherite", icon: "⛓️", name: LText("Netherite Ingot", "Thỏi Netherite"),
                  desc: LText("Crafted from 4 netherite scrap and 4 gold ingots. Combined with a smithing template it upgrades diamond gear into netherite gear, which is stronger and doesn't burn.",
                              "Chế tạo từ 4 mảnh netherite và 4 thỏi vàng. Kết hợp với mẫu rèn (smithing template) để nâng cấp đồ kim cương lên netherite, bền hơn và không bị cháy."),
                  tags: ["vanilla", "recipes"], link: "https://minecraft.wiki/w/Netherite_Ingot"),
        WikiEntry(id: "trident", icon: "🔱", name: LText("Trident", "Trident"),
                  desc: LText("A rare drop from Drowned. It can be thrown or used in melee, and works with enchantments like Loyalty, Riptide and Channeling.",
                              "Vật phẩm hiếm rơi từ Drowned. Có thể ném hoặc dùng cận chiến, đi kèm các phù phép như Loyalty, Riptide và Channeling."),
                  tags: ["weapons", "vanilla", "enchant"], link: "https://minecraft.wiki/w/Trident"),
        WikiEntry(id: "beacon", icon: "💠", name: LText("Beacon", "Beacon"),
                  desc: LText("Crafted from a nether star, obsidian and glass. Built on top of a pyramid of iron, gold, diamond, emerald or netherite blocks, it gives nearby players effects such as speed or haste.",
                              "Chế tạo từ nether star, obsidian và kính. Đặt trên kim tự tháp khối sắt, vàng, kim cương, ngọc lục bảo hoặc netherite để ban hiệu ứng như tốc độ hoặc đào nhanh cho người chơi xung quanh."),
                  tags: ["vanilla", "recipes", "technical"], link: "https://minecraft.wiki/w/Beacon")
    ]
}
