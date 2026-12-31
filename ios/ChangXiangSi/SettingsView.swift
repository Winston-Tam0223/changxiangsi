import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared
    @Environment(\.dismiss) private var dismiss

    /// 登录前从登录页打开时为 true：隐藏「退出登录」等登录后操作
    var preLogin: Bool = false

    @State private var server = UserDefaults.standard.string(forKey: "server_base") ?? APIClient.defaultBase
    @State private var savedTip = false
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        // 语言
                        VStack(alignment: .leading, spacing: 10) {
                            Text(L("language")).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.sub)
                            Picker("", selection: $lang.current) {
                                Text("简体中文").tag("zh-CN")
                                Text("繁體中文").tag("zh-TW")
                                Text("English").tag("en")
                            }
                            .pickerStyle(.segmented)
                            .tint(Theme.primary)
                        }
                        .card()

                        // 服务器地址
                        VStack(alignment: .leading, spacing: 12) {
                            Text(L("serverAddr")).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.sub)

                            ForEach(APIClient.serverPresets, id: \.url) { preset in
                                serverOption(preset)
                            }

                            // 自定义地址
                            VStack(alignment: .leading, spacing: 8) {
                                Text(L("serverCustom"))
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Theme.sub)
                                Field(placeholder: "https://...", text: $server, keyboard: .URL)
                                PrimaryButton(title: L("saveServer")) { saveServer(server) }
                            }

                            if savedTip {
                                Text(L("serverSaved")).font(.system(size: 12)).foregroundStyle(Theme.brand)
                            }
                            Text("API base: \(APIClient.shared.baseURL.absoluteString)")
                                .font(.system(size: 11)).foregroundStyle(Theme.faint)
                        }
                        .card()

                        if !preLogin {
                            GhostButton(title: L("logout"), danger: true) { confirmLogout = true }
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(16)
                }
            }
            .topFade()
            .navigationTitle(L("settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("save")) { dismiss() }.foregroundStyle(Theme.primary)
                }
            }
            .confirmationDialog(L("logoutConfirm"), isPresented: $confirmLogout, titleVisibility: .visible) {
                Button(L("logout"), role: .destructive) {
                    auth.logout()
                    dismiss()
                }
                Button(L("cancel"), role: .cancel) {}
            }
        }
    }

    private func normalized(_ url: String) -> String {
        url.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func isSelected(_ url: String) -> Bool {
        normalized(server) == normalized(url)
    }

    private func saveServer(_ url: String) {
        let v = url.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(v, forKey: "server_base")
        server = v
        savedTip = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { savedTip = false }
    }

    private func serverOption(_ preset: (titleKey: String, hintKey: String, url: String)) -> some View {
        let selected = isSelected(preset.url)
        return Button {
            saveServer(preset.url)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L(preset.titleKey))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text(L(preset.hintKey))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                    Text(preset.url)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Theme.faint)
                }
                Spacer(minLength: 8)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(selected ? Theme.brand : Theme.faint)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(selected ? Theme.brand : Theme.cardBorder, lineWidth: selected ? 1.8 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
