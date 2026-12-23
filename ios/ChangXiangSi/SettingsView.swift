import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var server = UserDefaults.standard.string(forKey: "server_base") ?? APIClient.defaultBase
    @State private var savedTip = false
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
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
                        VStack(alignment: .leading, spacing: 10) {
                            Text(L("serverAddr")).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.sub)
                            Field(placeholder: "https://...", text: $server, keyboard: .URL)
                            PrimaryButton(title: L("saveServer")) {
                                let v = server.trimmingCharacters(in: .whitespacesAndNewlines)
                                UserDefaults.standard.set(v, forKey: "server_base")
                                server = v
                                savedTip = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { savedTip = false }
                            }
                            if savedTip {
                                Text(L("serverSaved")).font(.system(size: 12)).foregroundStyle(Theme.primary)
                            }
                            Text("API base: \(APIClient.shared.baseURL.absoluteString)")
                                .font(.system(size: 11)).foregroundStyle(Theme.faint)
                        }
                        .card()

                        GhostButton(title: L("logout"), danger: true) { confirmLogout = true }
                            .frame(maxWidth: .infinity)
                    }
                    .padding(16)
                }
            }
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
}
