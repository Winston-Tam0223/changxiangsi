import Foundation

/// App 端直连解析当前网络归属地，作为服务端限流/不可达时的兜底。
/// 结果按 IP 缓存 10 分钟；登录页出现时预取，登录时优先使用缓存，避免拖慢登录。
enum GeoService {
    private static var cache: (area: String, at: Date)?

    static func prefetch() {
        Task { _ = await currentArea() }
    }

    static func currentArea(timeout: TimeInterval = 2.0) async -> String? {
        if let c = cache, Date().timeIntervalSince(c.at) < 600 {
            return c.area
        }
        guard let url = URL(string: "https://ipwho.is/") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue("changxiangsi-ios", forHTTPHeaderField: "User-Agent")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  json["success"] as? Bool != false else { return nil }
            let parts = [json["country"], json["region"], json["city"]]
                .compactMap { ($0 as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            let area = parts.joined(separator: " ")
            guard !area.isEmpty else { return nil }
            cache = (area, Date())
            return area
        } catch {
            return nil
        }
    }
}
