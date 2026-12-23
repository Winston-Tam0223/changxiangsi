import SwiftUI

enum Theme {
    // 与网页 ui.css 对齐的深绿底 + 薄荷绿主色
    static let primary = Color(hex: 0x34C17E)
    static let primaryDark = Color(hex: 0x1F8F5C)
    static let bg = Color(hex: 0x0A2E1F)
    static let bg2 = Color(hex: 0x0E3826)
    static let card = Color(hex: 0x123A29)
    static let cardBorder = Color(hex: 0x21553D)
    static let text = Color(hex: 0xEAF6EF)
    static let sub = Color(hex: 0x9CC7B2)
    static let faint = Color(hex: 0x6FA089)
    static let danger = Color(hex: 0xE56B6B)
    static let warn = Color(hex: 0xE8C45A)
    static let info = Color(hex: 0x6FB7E8)

    // 别名（与网页 class 命名对应）
    static let muted = sub
    static let border = cardBorder

    static let corner: CGFloat = 16
    static let pad: CGFloat = 16
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// 通用卡片容器
struct CardModifier: ViewModifier {
    var padding: CGFloat = 14
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: Theme.corner))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.corner)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
    }
}

extension View {
    func card(padding: CGFloat = 14) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// 主按钮
struct PrimaryButton: View {
    let title: String
    var loading: Bool = false
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if loading { ProgressView().tint(.white) }
                Text(title).font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.primary)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(loading)
    }
}

struct GhostButton: View {
    let title: String
    var danger: Bool = false
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .padding(.horizontal, 14).padding(.vertical, 9)
                .foregroundStyle(danger ? Theme.danger : Theme.primary)
                .background((danger ? Theme.danger : Theme.primary).opacity(0.12))
                .clipShape(Capsule())
        }
    }
}

// 输入框
struct Field: View {
    var title: String? = nil
    var icon: String? = nil
    let placeholder: String
    @Binding var text: String
    var secure: Bool = false
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if let title, !title.isEmpty {
                Text(title).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.sub)
            }
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.faint)
                        .frame(width: 18)
                }
                Group {
                    if secure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(keyboard)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                }
                .foregroundStyle(Theme.text)
            }
            .padding(13)
            .background(Theme.bg2)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardBorder, lineWidth: 1))
        }
    }
}

// 状态徽标
struct Badge: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 9).padding(.vertical, 4)
            .foregroundStyle(color)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

// Toast
struct ToastView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.system(size: 13))
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(Color.black.opacity(0.78))
            .clipShape(Capsule())
            .padding(.bottom, 40)
    }
}
