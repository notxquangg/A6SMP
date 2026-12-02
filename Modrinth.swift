import SwiftUI

/// Live plugin info from the public Modrinth API (original icon, summary, stats, link).
struct ModrinthProject: Decodable, Identifiable {
    let id: String
    let slug: String
    let title: String
    let description: String
    let downloads: Int?
    let followers: Int?
    let iconURLString: String?
    let sourceURLString: String?

    enum CodingKeys: String, CodingKey {
        case id, slug, title, description, downloads, followers
        case iconURLString = "icon_url"
        case sourceURLString = "source_url"
    }

    var iconURL: URL? { iconURLString.flatMap { URL(string: $0) } }
    var sourceURL: URL? { sourceURLString.flatMap { URL(string: $0) } }
    var pageURL: URL? { URL(string: "https://modrinth.com/project/\(slug)") }
}

@MainActor @Observable
final class ModrinthStore {
    var projects: [String: ModrinthProject] = [:]   // keyed by lowercase slug
    private var loading = false

    func load(slugs: [String]) async {
        guard !loading, projects.isEmpty, !slugs.isEmpty else { return }
        loading = true
        defer { loading = false }
        var comps = URLComponents(string: "https://api.modrinth.com/v2/projects")!
        let ids = "[" + slugs.map { "\"\($0)\"" }.joined(separator: ",") + "]"
        comps.queryItems = [URLQueryItem(name: "ids", value: ids)]
        guard let url = comps.url else { return }
        var req = URLRequest(url: url)
        req.setValue("A6SMP-iOS/3.0 (community companion app)", forHTTPHeaderField: "User-Agent")
        req.timeoutInterval = 20
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard (resp as? HTTPURLResponse)?.statusCode == 200 else { return }
            let list = try JSONDecoder().decode([ModrinthProject].self, from: data)
            for p in list { projects[p.slug.lowercased()] = p }
        } catch {
            // Offline or blocked: tiles fall back to the emoji and the built-in text.
        }
    }
}
