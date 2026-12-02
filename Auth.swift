import SwiftUI
import Security
import CryptoKit

struct User: Codable, Equatable {
    var id: String
    var username: String
    var mcName: String
    var tier: String
    var saved: [String]
    var liked: [String]
}

enum AuthError: LocalizedError {
    case message(String)
    case unauthorized
    var errorDescription: String? {
        switch self {
        case .message(let m): return m
        case .unauthorized: return "Please log in again."
        }
    }
}

/// Keychain with a UserDefaults fallback (sideloaded builds sometimes cannot use the keychain).
enum Keychain {
    private static let service = "com.a6smp.app"
    private static func query(_ key: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: key]
    }
    static func set(_ value: String, for key: String) {
        SecItemDelete(query(key) as CFDictionary)
        var add = query(key)
        add[kSecValueData as String] = Data(value.utf8)
        if SecItemAdd(add as CFDictionary, nil) != errSecSuccess {
            UserDefaults.standard.set(value, forKey: "kc_" + key)
        }
    }
    static func get(_ key: String) -> String? {
        var q = query(key)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data {
            return String(data: d, encoding: .utf8)
        }
        return UserDefaults.standard.string(forKey: "kc_" + key)
    }
    static func remove(_ key: String) {
        SecItemDelete(query(key) as CFDictionary)
        UserDefaults.standard.removeObject(forKey: "kc_" + key)
    }
}

/// Login / register against the A6SMP backend. With no server address set, accounts live on this device.
@MainActor @Observable
final class AuthService {
    var user: User?
    var guest = false
    var busy = false
    var error: String?
    private(set) var serverURL: String
    private var token: String?

    private struct AuthResponse: Decodable { let token: String; let user: User }
    private struct UserResponse: Decodable { let user: User }
    private struct OKResponse: Decodable { let ok: Bool }
    private struct ErrorResponse: Decodable { let error: String }
    private struct LocalAccount: Codable { var user: User; var salt: String; var hash: String }

    init() {
        serverURL = UserDefaults.standard.string(forKey: "serverURL") ?? ""
        token = Keychain.get("token")
        guest = UserDefaults.standard.bool(forKey: "guest")
    }

    var isRemote: Bool { !serverURL.isEmpty }
    var signedIn: Bool { user != nil || guest }
    var mcName: String { user?.mcName ?? "MHF_Steve" }

    // MARK: session
    func setServerURL(_ raw: String) {
        var v = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while v.hasSuffix("/") { v.removeLast() }
        if !v.isEmpty && !v.lowercased().hasPrefix("http") { v = "https://" + v }
        guard v != serverURL else { return }
        serverURL = v
        UserDefaults.standard.set(v, forKey: "serverURL")
        token = nil
        Keychain.remove("token")
        user = nil
        error = nil
    }

    func continueAsGuest() {
        guest = true
        UserDefaults.standard.set(true, forKey: "guest")
    }

    func logout() {
        token = nil
        Keychain.remove("token")
        UserDefaults.standard.removeObject(forKey: "localSession")
        UserDefaults.standard.set(false, forKey: "guest")
        user = nil
        guest = false
        error = nil
    }

    func restore() async {
        if isRemote {
            guard token != nil else { return }
            do {
                let r = try await request("GET", "api/me", auth: true, as: UserResponse.self)
                user = r.user
            } catch AuthError.unauthorized {
                token = nil
                Keychain.remove("token")
            } catch {
                // offline: stay on the login screen
            }
        } else if let name = UserDefaults.standard.string(forKey: "localSession"),
                  let acct = accounts()[name] {
            user = acct.user
        }
    }

    // MARK: actions
    func register(username: String, password: String, mcName: String) async -> Bool {
        let u = username.trimmingCharacters(in: .whitespaces)
        let mc = mcName.trimmingCharacters(in: .whitespaces)
        return await run {
            try self.validate(u, password, mc)
            if self.isRemote {
                var body: [String: Any] = ["username": u, "password": password]
                if !mc.isEmpty { body["mcName"] = mc }
                let r = try await self.request("POST", "api/register", body: body, as: AuthResponse.self)
                self.adopt(r.token, r.user)
            } else {
                try self.localRegister(u, password, mc)
            }
        }
    }

    func login(username: String, password: String) async -> Bool {
        let u = username.trimmingCharacters(in: .whitespaces)
        return await run {
            if self.isRemote {
                let r = try await self.request("POST", "api/login", body: ["username": u, "password": password], as: AuthResponse.self)
                self.adopt(r.token, r.user)
            } else {
                try self.localLogin(u, password)
            }
        }
    }

    func setMcName(_ raw: String) async {
        let name = raw.trimmingCharacters(in: .whitespaces)
        _ = await run {
            guard name.range(of: "^[A-Za-z0-9_]{2,16}$", options: .regularExpression) != nil else {
                throw AuthError.message("Minecraft name must be 2-16 letters, numbers or underscores.")
            }
            if self.isRemote {
                let r = try await self.request("PATCH", "api/me", body: ["mcName": name], auth: true, as: UserResponse.self)
                self.user = r.user
            } else if var u = self.user {
                u.mcName = name
                self.user = u
                self.updateLocal(u)
            }
        }
    }

    func pushState(saved: Set<String>, liked: Set<String>) async {
        guard var u = user else { return }
        u.saved = Array(saved).sorted()
        u.liked = Array(liked).sorted()
        user = u
        if isRemote {
            _ = try? await request("PUT", "api/me/state", body: ["saved": u.saved, "liked": u.liked], auth: true, as: UserResponse.self)
        } else {
            updateLocal(u)
        }
    }

    func deleteAccount() async {
        _ = await run {
            if self.isRemote {
                _ = try await self.request("DELETE", "api/me", auth: true, as: OKResponse.self)
            } else if let u = self.user {
                var m = self.accounts()
                m[u.username.lowercased()] = nil
                self.saveAccounts(m)
            }
            self.logout()
        }
    }

    // MARK: helpers
    private func run(_ work: () async throws -> Void) async -> Bool {
        busy = true
        error = nil
        defer { busy = false }
        do {
            try await work()
            return true
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            return false
        }
    }

    private func adopt(_ t: String, _ u: User) {
        token = t
        Keychain.set(t, for: "token")
        user = u
        guest = false
        UserDefaults.standard.set(false, forKey: "guest")
    }

    private func request<T: Decodable>(_ method: String, _ path: String, body: [String: Any]? = nil,
                                       auth: Bool = false, as type: T.Type) async throws -> T {
        guard let base = URL(string: serverURL) else { throw AuthError.message("Invalid server address.") }
        var req = URLRequest(url: base.appendingPathComponent(path))
        req.httpMethod = method
        req.timeoutInterval = 20
        if let body {
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if auth, let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(code) else {
            if code == 401 && auth { throw AuthError.unauthorized }
            let msg = (try? JSONDecoder().decode(ErrorResponse.self, from: data))?.error ?? "Server error (\(code))."
            throw AuthError.message(msg)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func validate(_ u: String, _ p: String, _ mc: String) throws {
        guard u.range(of: "^[A-Za-z0-9_]{3,16}$", options: .regularExpression) != nil else {
            throw AuthError.message("Username must be 3-16 letters, numbers or underscores.")
        }
        guard p.count >= 8 else { throw AuthError.message("Password must be at least 8 characters.") }
        if !mc.isEmpty, mc.range(of: "^[A-Za-z0-9_]{2,16}$", options: .regularExpression) == nil {
            throw AuthError.message("Minecraft name must be 2-16 letters, numbers or underscores.")
        }
    }

    // MARK: device-only accounts (used when no server address is set)
    private func accounts() -> [String: LocalAccount] {
        guard let d = UserDefaults.standard.data(forKey: "localAccounts"),
              let m = try? JSONDecoder().decode([String: LocalAccount].self, from: d) else { return [:] }
        return m
    }

    private func saveAccounts(_ m: [String: LocalAccount]) {
        if let d = try? JSONEncoder().encode(m) { UserDefaults.standard.set(d, forKey: "localAccounts") }
    }

    private func updateLocal(_ u: User) {
        var m = accounts()
        if var a = m[u.username.lowercased()] {
            a.user = u
            m[u.username.lowercased()] = a
            saveAccounts(m)
        }
    }

    private func hashPw(_ pw: String, salt: String) -> String {
        var d = Data((salt + pw).utf8)
        for _ in 0..<10_000 { d = Data(SHA256.hash(data: d)) }
        return d.map { String(format: "%02x", $0) }.joined()
    }

    private func localRegister(_ u: String, _ p: String, _ mc: String) throws {
        var m = accounts()
        guard m[u.lowercased()] == nil else { throw AuthError.message("That username is taken.") }
        let salt = UUID().uuidString
        let nu = User(id: UUID().uuidString, username: u, mcName: mc.isEmpty ? u : mc, tier: "Member", saved: [], liked: [])
        m[u.lowercased()] = LocalAccount(user: nu, salt: salt, hash: hashPw(p, salt: salt))
        saveAccounts(m)
        UserDefaults.standard.set(u.lowercased(), forKey: "localSession")
        user = nu
        guest = false
        UserDefaults.standard.set(false, forKey: "guest")
    }

    private func localLogin(_ u: String, _ p: String) throws {
        guard let a = accounts()[u.lowercased()], a.hash == hashPw(p, salt: a.salt) else {
            throw AuthError.message("Wrong username or password.")
        }
        UserDefaults.standard.set(u.lowercased(), forKey: "localSession")
        user = a.user
        guest = false
        UserDefaults.standard.set(false, forKey: "guest")
    }
}
