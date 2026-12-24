import Foundation
import SwiftUI

@MainActor
final class AuthStore: ObservableObject {
    static let shared = AuthStore()

    @Published var user: UserInfo?
    @Published var pendingUser: UserInfo?
    @Published var isRestoring = true

    // 记住我 / 已保存账号（与网页同名 key，便于习惯一致；iOS 存 UserDefaults）
    private let kToken = "sb_token"
    private let kRefresh = "sb_refresh"
    private let kRemember = "sb_remember"
    private let kSavedEmail = "sb_saved_email"
    private let kSavedPwd = "sb_saved_pwd"

    var savedEmail: String? {
        guard let b = UserDefaults.standard.string(forKey: kSavedEmail),
              let d = Data(base64Encoded: b), let s = String(data: d, encoding: .utf8) else { return nil }
        return s
    }
    var savedPassword: String? {
        guard let b = UserDefaults.standard.string(forKey: kSavedPwd),
              let d = Data(base64Encoded: b), let s = String(data: d, encoding: .utf8) else { return nil }
        return s
    }
    var remember: Bool { UserDefaults.standard.bool(forKey: kRemember) }

    private init() {
        APIClient.shared.token = UserDefaults.standard.string(forKey: kToken)
        APIClient.shared.refreshToken = UserDefaults.standard.string(forKey: kRefresh)
        APIClient.shared.refreshHandler = { [weak self] in
            await self?.refresh() ?? false
        }
        Task { await restore() }
    }

    // MARK: 登录
    func login(email: String, password: String, remember: Bool) async throws {
        // App 端直连解析归属地并随登录上报；失败时由服务端兜底解析
        let area = await GeoService.currentArea()
        struct LoginBody: Encodable {
            let email: String
            let password: String
            let area: String?
        }
        let resp: LoginResponse = try await APIClient.shared.request(
            "/api/login", method: "POST",
            body: LoginBody(email: email, password: password, area: area), auth: false)

        persist(token: resp.token, refresh: resp.refreshToken, remember: remember)
        if remember {
            UserDefaults.standard.set(base64(email), forKey: kSavedEmail)
            UserDefaults.standard.set(base64(password), forKey: kSavedPwd)
        } else {
            UserDefaults.standard.removeObject(forKey: kSavedEmail)
            UserDefaults.standard.removeObject(forKey: kSavedPwd)
        }
        self.pendingUser = resp.user
    }

    /// 登录成功倒计时结束后正式进入首页
    func confirmEnter() {
        user = pendingUser
        pendingUser = nil
    }

    // MARK: 刷新
    func refresh() async -> Bool {
        guard let rt = APIClient.shared.refreshToken, !rt.isEmpty else { return false }
        struct RefreshBody: Encodable { let refresh_token: String }
        do {
            let resp: LoginResponse = try await APIClient.shared.request(
                "/api/refresh", method: "POST", body: RefreshBody(refresh_token: rt), auth: false)
            persist(token: resp.token, refresh: resp.refreshToken,
                    remember: UserDefaults.standard.bool(forKey: kRemember))
            self.user = resp.user
            return true
        } catch {
            return false
        }
    }

    // MARK: 启动恢复
    func restore() async {
        defer { isRestoring = false }
        guard APIClient.shared.token != nil else { return }
        do {
            let u: UserInfo = try await APIClient.shared.request("/api/user")
            self.user = u
        } catch {
            if await refresh() { return }
            clear()
        }
    }

    func logout() {
        clear()
    }

    private func persist(token: String, refresh: String?, remember: Bool) {
        APIClient.shared.token = token
        APIClient.shared.refreshToken = refresh
        UserDefaults.standard.set(token, forKey: kToken)
        if let refresh = refresh { UserDefaults.standard.set(refresh, forKey: kRefresh) }
        UserDefaults.standard.set(remember, forKey: kRemember)
    }

    private func clear() {
        APIClient.shared.token = nil
        APIClient.shared.refreshToken = nil
        UserDefaults.standard.removeObject(forKey: kToken)
        UserDefaults.standard.removeObject(forKey: kRefresh)
        user = nil
        pendingUser = nil
    }

    private func base64(_ s: String) -> String {
        Data(s.utf8).base64EncodedString()
    }
}
