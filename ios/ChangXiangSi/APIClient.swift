import Foundation

// 统一网络错误
struct APIError: LocalizedError {
    let message: String
    let status: Int?
    var errorDescription: String? { message }
}

// 与网页 authFetch 行为一致：Bearer 鉴权，401 时用 refresh_token 续期并重试一次
final class APIClient {
    static let shared = APIClient()

    /// 国内访问（Render）
    static let domesticBase = "https://changxiangsi.onrender.com"
    /// 国外访问（Vercel）
    static let overseasBase = "https://changxiangsi.vercel.app"
    static let defaultBase = domesticBase

    /// 设置页内置的两个服务器选项
    static let serverPresets: [(titleKey: String, hintKey: String, url: String)] = [
        ("serverDomestic", "serverDomesticHint", domesticBase),
        ("serverOverseas", "serverOverseasHint", overseasBase)
    ]

    var baseURL: URL {
        let s = UserDefaults.standard.string(forKey: "server_base")?.trimmingCharacters(in: .whitespacesAndNewlines)
        return URL(string: (s?.isEmpty == false ? s! : Self.defaultBase)) ?? URL(string: Self.defaultBase)!
    }

    var token: String?
    var refreshToken: String?

    /// 401 时由 AuthStore 注入的刷新逻辑
    var refreshHandler: (() async throws -> Bool)?

    // 后端 Express 接口使用 camelCase 字段（userId/taskIds/targetBeijingTime），
    // 因此请求编码保持属性原名；响应的 snake_case 由各模型 CodingKeys 处理。
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: 底层请求
    private func raw(_ path: String,
                     method: String,
                     body: Encodable?,
                     query: [String: String]?,
                     auth: Bool) async throws -> (Data, HTTPURLResponse) {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        if let query = query, !query.isEmpty {
            comps?.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = comps?.url else { throw APIError(message: "URL 无效", status: nil) }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 20
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if auth, let token = token, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try encoder.encode(body)
        }

        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else {
            throw APIError(message: "响应异常", status: nil)
        }
        return (data, http)
    }

    private func errorMessage(from data: Data, status: Int) -> String {
        if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let e = obj["error"] as? String, !e.isEmpty {
            return e
        }
        return "HTTP \(status)"
    }

    // MARK: 泛型请求（自动刷新 + 重试一次）
    func request<T: Decodable>(_ path: String,
                               method: String = "GET",
                               body: Encodable? = nil,
                               query: [String: String]? = nil,
                               auth: Bool = true,
                               didRetry: Bool = false) async throws -> T {
        let (data, http) = try await raw(path, method: method, body: body, query: query, auth: auth)

        if http.statusCode == 401, auth, !didRetry, let handler = refreshHandler {
            let ok = (try? await handler()) ?? false
            if ok {
                return try await request(path, method: method, body: body, query: query,
                                         auth: auth, didRetry: true)
            }
        }

        guard (200..<300).contains(http.statusCode) else {
            throw APIError(message: errorMessage(from: data, status: http.statusCode), status: http.statusCode)
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError(message: "数据解析失败：\(error.localizedDescription)", status: http.statusCode)
        }
    }

    // 不关心返回体的写操作
    @discardableResult
    func send(_ path: String,
             method: String,
             body: Encodable? = nil,
             query: [String: String]? = nil) async throws -> OkResponse {
        try await request(path, method: method, body: body, query: query)
    }
}
