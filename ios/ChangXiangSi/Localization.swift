import Foundation

// 轻量三语：简体 / 繁体 / English。未收录的 key 回退到简体，再回退 key 本身。
enum Lang {
    static let supported = ["zh-CN", "zh-TW", "en"]
    static var current: String {
        get { UserDefaults.standard.string(forKey: "app_lang") ?? "zh-CN" }
        set { UserDefaults.standard.set(newValue, forKey: "app_lang") }
    }
}

// 文案从打包的 Localization.json 读取，避免超大静态字典字面量在新系统上的初始化问题。
func L(_ key: String) -> String {
    if let v = L10n.table[Lang.current]?[key] { return v }
    if let v = L10n.table["zh-CN"]?[key] { return v }
    return key
}

enum L10n {
    static let table: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "Localization", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [String: String]].self, from: data)
        else {
            // 资源缺失时返回空表，L() 会回退到 key 本身，不会崩溃。
            return [:]
        }
        return decoded
    }()
}
