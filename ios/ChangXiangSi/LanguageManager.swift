import SwiftUI

// 语言切换可观察对象，切换后所有界面刷新
final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    @Published var current: String = Lang.current {
        didSet { Lang.current = current }
    }
    private init() {}
}

// 倒计时格式化（与网页一致：剩余 X天 X时 X分；已开始）
enum Countdown {
    static func text(for iso: String?, now: Date = Date()) -> String {
        guard let d = BJTime.date(from: iso) else { return L("started") }
        let diff = d.timeIntervalSince(now)
        if diff <= 0 { return L("started") }
        let s = Int(diff)
        let day = s / 86400
        let h = (s % 86400) / 3600
        let m = (s % 3600) / 60
        let fmt = L("remaining")
        return String(format: fmt, day, h, m)
    }
}
