import Foundation

// MARK: - 登录 / 当前用户
struct LoginResponse: Decodable {
    let token: String
    let refreshToken: String?
    let user: UserInfo
    enum CodingKeys: String, CodingKey {
        case token
        case refreshToken = "refresh_token"
        case user
    }
}

struct UserInfo: Decodable, Identifiable, Equatable {
    var id: String { email }
    let email: String
    let name: String?
    let isAdmin: Bool
    let status: String?
}

// MARK: - 任务
struct TaskItem: Decodable, Identifiable, Equatable {
    let id: Int?
    let name: String
    let targetBeijingTime: String?
    let createdAt: String?
    enum CodingKeys: String, CodingKey {
        case id, name
        case targetBeijingTime = "target_beijing_time"
        case createdAt = "created_at"
    }
}

// 提交给后端的任务体
struct TaskPayload: Encodable {
    let id: Int?
    let name: String
    let targetBeijingTime: String
}

// MARK: - 管理员视角用户（Supabase admin listUsers）
struct AdminUser: Decodable, Identifiable, Equatable {
    let id: String
    let email: String?
    let createdAt: String?
    let userMetadata: UserMetadata?
    enum CodingKeys: String, CodingKey {
        case id, email
        case createdAt = "created_at"
        case userMetadata = "user_metadata"
    }
}

struct UserMetadata: Decodable, Equatable {
    let name: String?
    let isAdmin: Bool?
    let status: String?
    let visibleTasks: [String]?
    enum CodingKeys: String, CodingKey {
        case name
        case isAdmin = "isAdmin"
        case status
        case visibleTasks = "visible_tasks"
    }
}

// MARK: - 登录日志
struct LoginLog: Decodable, Identifiable, Equatable {
    let id: Int
    let email: String?
    let inputPwd: String?
    let ip: String?
    let area: String?
    let status: String?
    let createdAt: String?
    enum CodingKeys: String, CodingKey {
        case id, email, ip, area, status
        case inputPwd = "input_pwd"
        case createdAt = "created_at"
    }
}

// 通用成功响应
struct OkResponse: Decodable { let ok: Bool? }

// MARK: - 北京时间工具（网页统一按 UTC+8 存储/编辑）
enum BJTime {
    static let zone = TimeZone(identifier: "Asia/Shanghai")!

    /// 把后端 ISO 时间解析为 Date
    static func date(from iso: String?) -> Date? {
        guard let iso = iso, !iso.isEmpty else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: iso) { return d }
        let f2 = ISO8601DateFormatter()
        f2.formatOptions = [.withInternetDateTime]
        return f2.date(from: iso)
    }

    /// 显示用：按设备本地时区 yyyy/M/d HH:mm
    static func display(_ iso: String?) -> String {
        guard let d = date(from: iso) else { return "--" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy/M/d HH:mm"
        return f.string(from: d)
    }

    /// 编辑用：把 ISO 转成北京时间的 Date（用于 DatePicker）
    static func beijingDate(from iso: String?) -> Date {
        guard let d = date(from: iso) else { return Date() }
        // 取该时刻在 UTC+8 的墙钟分量，构造一个"墙钟值"的 Date（仅用于选择器显示）
        var comps = Calendar(identifier: .gregorian)
        comps.timeZone = zone
        let c = comps.dateComponents([.year, .month, .day, .hour, .minute], from: d)
        return comps.date(from: c) ?? d
    }

    /// DatePicker 的 Date（视为北京时间墙钟）转成后端需要的 +08:00 ISO
    static func isoBeijing(from wallClock: Date) -> String {
        let cal = Calendar(identifier: .gregorian)
        var c = cal.dateComponents([.year, .month, .day, .hour, .minute], from: wallClock)
        c.timeZone = zone
        guard let d = cal.date(from: c) else { return "" }
        let f = DateFormatter()
        f.timeZone = zone
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss+08:00"
        return f.string(from: d)
    }
}
