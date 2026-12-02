import SwiftUI

struct SettingsSheet: View {
    @Environment(Store.self) private var s
    @Environment(AuthService.self) private var auth
    @State private var editing = false
    @State private var newMC = ""
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section(s.t("Language", "Ngôn ngữ")) {
                    Picker(s.t("Language", "Ngôn ngữ"), selection: Binding(get: { s.lang }, set: { s.setLang($0) })) {
                        ForEach(Lang.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Section(s.t("Account", "Tài khoản")) {
                    if let u = auth.user {
                        LabeledContent(s.t("Username", "Tên đăng nhập"), value: u.username)
                        LabeledContent("Minecraft", value: u.mcName)
                        Button(s.t("Change Minecraft name", "Đổi tên Minecraft")) { newMC = u.mcName; editing = true }
                        Button(s.t("Log out", "Đăng xuất"), role: .destructive) { auth.logout() }
                        Button(s.t("Delete account", "Xoá tài khoản"), role: .destructive) { confirmDelete = true }
                    } else {
                        Button(s.t("Log in or register", "Đăng nhập hoặc đăng ký")) { auth.logout() }
                    }
                    LabeledContent(s.t("Accounts are stored", "Tài khoản được lưu"),
                                   value: auth.isRemote ? s.t("on the server", "trên máy chủ") : s.t("on this device", "trên thiết bị"))
                }
                Section { Text("A6SMP Companion • v3.0").font(.footnote).foregroundStyle(.secondary) }
            }
            .navigationTitle(s.t("Settings", "Cài đặt"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .alert(s.t("Minecraft name", "Tên Minecraft"), isPresented: $editing) {
            TextField("Notch", text: $newMC).textInputAutocapitalization(.never)
            Button(s.t("Save", "Lưu")) { Task { await auth.setMcName(newMC) } }
            Button(s.t("Cancel", "Huỷ"), role: .cancel) {}
        }
        .confirmationDialog(s.t("Delete this account?", "Xoá tài khoản này?"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(s.t("Delete", "Xoá"), role: .destructive) { Task { await auth.deleteAccount() } }
        }
    }
}

struct ProfileSheet: View {
    @Environment(Store.self) private var s
    @Environment(AuthService.self) private var auth
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                PlayerRender(name: auth.mcName).frame(height: 300)
                Text(auth.user?.username ?? s.t("Guest", "Khách")).font(.title.bold())
                Text(auth.user?.tier ?? "Guest")
                    .font(.caption.bold()).foregroundStyle(.black)
                    .padding(.horizontal, 12).padding(.vertical, 4)
                    .background(LinearGradient.gold, in: Capsule())
                if let u = auth.user {
                    Label(u.mcName, systemImage: "gamecontroller.fill").foregroundStyle(.secondary)
                }
                HStack(spacing: 12) {
                    stat(s.t("Saved", "Đã lưu"), s.saved.count, "bookmark.fill")
                    stat(s.t("Liked", "Đã thích"), s.liked.count, "heart.fill")
                }
                Button {
                    auth.logout()
                    dismiss()
                } label: {
                    Text(auth.user == nil ? s.t("Sign in", "Đăng nhập") : s.t("Log out", "Đăng xuất")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
            }
            .padding(24)
        }
    }

    private func stat(_ title: String, _ n: Int, _ icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(.orange)
            Text("\(n)").font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }
}
