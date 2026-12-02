import SwiftUI

struct AuthView: View {
    @Environment(Store.self) private var s
    @Environment(AuthService.self) private var auth
    @State private var mode = 0
    @State private var username = ""
    @State private var password = ""
    @State private var mc = ""
    @State private var showServer = false
    @State private var url = ""
    @State private var preview = "MHF_Steve"

    private var previewSource: String { (mode == 1 && !mc.isEmpty) ? mc : username }
    private func valid(_ n: String) -> Bool { n.range(of: "^[A-Za-z0-9_]{2,16}$", options: .regularExpression) != nil }

    var body: some View {
        ZStack {
            Backdrop()
            ScrollView {
                VStack(spacing: 16) {
                    Text("A6SMP")
                        .font(.system(size: 36, weight: .black, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.top, 24)
                    PlayerRender(name: preview).frame(height: 230)

                    Picker("", selection: $mode) {
                        Text(s.t("Log in", "Đăng nhập")).tag(0)
                        Text(s.t("Register", "Đăng ký")).tag(1)
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 12) {
                        field(s.t("Username", "Tên đăng nhập"), text: $username)
                        if mode == 1 {
                            field(s.t("Minecraft name (optional)", "Tên Minecraft (tuỳ chọn)"), text: $mc)
                        }
                        SecureField(s.t("Password (8+ characters)", "Mật khẩu (từ 8 ký tự)"), text: $password)
                            .padding(14)
                            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 18))
                    }

                    if let e = auth.error {
                        Text(e).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
                    }

                    Button { Task { await submit() } } label: {
                        Group {
                            if auth.busy {
                                ProgressView()
                            } else {
                                Text(mode == 0 ? s.t("Log in", "Đăng nhập") : s.t("Create account", "Tạo tài khoản")).bold()
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                    .controlSize(.large)
                    .disabled(auth.busy || username.isEmpty || password.isEmpty)

                    Button(s.t("Continue as guest", "Tiếp tục với tư cách khách")) { auth.continueAsGuest() }
                        .buttonStyle(.glass)

                    DisclosureGroup(isExpanded: $showServer) {
                        VStack(alignment: .leading, spacing: 10) {
                            TextField("https://your-backend.onrender.com", text: $url)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.URL)
                                .padding(12)
                                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 14))
                            Button(s.t("Save server", "Lưu máy chủ")) { auth.setServerURL(url) }
                                .buttonStyle(.glass)
                            Text(s.t("Leave empty to keep accounts on this device only.",
                                     "Để trống để chỉ lưu tài khoản trên thiết bị này."))
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .padding(.top, 8)
                    } label: {
                        Label(auth.isRemote ? s.t("Cloud server", "Máy chủ") : s.t("Device-only accounts", "Tài khoản trên thiết bị"),
                              systemImage: "server.rack")
                            .font(.footnote)
                    }
                    .tint(.white)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .task(id: previewSource) {
            try? await Task.sleep(for: .milliseconds(700))
            if !Task.isCancelled { preview = valid(previewSource) ? previewSource : "MHF_Steve" }
        }
        .onAppear { url = auth.serverURL }
        .onChange(of: mode) { _, _ in auth.error = nil }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(14)
            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 18))
    }

    private func submit() async {
        if mode == 0 {
            _ = await auth.login(username: username, password: password)
        } else {
            _ = await auth.register(username: username, password: password, mcName: mc)
        }
    }
}
