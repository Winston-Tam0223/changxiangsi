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
    private let kCachedUser = "sb_cached_user"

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
        // 有缓存用户就先行进入首页，网络校验放后台，不再让慢服务器挡首屏
        if APIClient.shared.token != nil, let cached = Self.loadCachedUser() {
            user = cached
            isRestoring = false
        } else {
            isRestoring = APIClient.shared.token != nil
        }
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
        cacheUser(resp.user)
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
            cacheUser(resp.user)
            self.user = resp.user
            return true
        } catch {
            return false
        }
    }

    // MARK: 启动恢复
    /// 后台校验登录态：内置双线路并行竞速（Render 冷启动慢时 Vercel 先回就用谁），
    /// 单线路超时 12 秒（原串行 25 秒超时再换线，最坏要等 50 秒+刷新）。
    /// 网络故障时保留缓存用户继续用，不清登录态；只有明确 401 且刷新失败才退出。
    func restore() async {
        defer { isRestoring = false }
        guard APIClient.shared.token != nil else { return }
        let primary = APIClient.shared.baseURL
        var bases = [primary]
        if let alt = APIClient.shared.alternateBase(for: primary) { bases.append(alt) }

        let (restored, sawUnauthorized): (UserInfo?, Bool) = await withTaskGroup(of: (UserInfo?, Int?).self) { group in
            for base in bases {
                group.addTask {
                    do {
                        // didRetry=true：竞速期间不触发刷新，避免双线路同时刷新互相作废
                        let u: UserInfo = try await APIClient.shared.request(
                            "/api/user", didRetry: true, base: base,
                            didFailover: true, timeout: 12)
                        return (u, nil)
                    } catch let e as APIError {
                        return (nil, e.status)
                    } catch {
                        return (nil, nil)
                    }
                }
            }
            var found: UserInfo?
            var unauthorized = false
            for await (u, status) in group {
                if status == 401 { unauthorized = true }
                if let u {
                    found = u
                    group.cancelAll()
                    break
                }
            }
            return (found, unauthorized)
        }

        if let restored {
            cacheUser(restored)
            user = restored
            return
        }
        if sawUnauthorized {
            if await refresh() { return }
            clear()
        }
        // 纯网络故障：保留缓存用户与 token，下次启动/刷新再校验
    }

    private static func loadCachedUser() -> UserInfo? {
        guard let data = UserDefaults.standard.data(forKey: "sb_cached_user") else { return nil }
        return try? JSONDecoder().decode(UserInfo.self, from: data)
    }

    private func cacheUser(_ u: UserInfo) {
        if let data = try? JSONEncoder().encode(u) {
            UserDefaults.standard.set(data, forKey: kCachedUser)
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
        UserDefaults.standard.removeObject(forKey: kCachedUser)
        UserDefaults.standard.removeObject(forKey: "sb_cached_tasks")
        user = nil
        pendingUser = nil
    }

    private func base64(_ s: String) -> String {
        Data(s.utf8).base64EncodedString()
    }
}
