import SwiftUI
import UIKit

// ============================================================
// 浅色 pastel 玻璃设计系统（对齐参考图：粉紫桃渐变 / 白卡 / 黑胶囊 / 彩色标签）
// ============================================================
enum Theme {
    // 背景：粉 / 桃 / 薰衣草紫的柔和弥散渐变
    static let bg0 = Color(hex: 0xF4DCEA)
    static let bg1 = Color(hex: 0xF8E4D2)
    static let bg2 = Color(hex: 0xE6DBF6)
    static let bgEnd = Color(hex: 0xDDD2F1)

    // 旧引用兼容别名
    static let bg = Color(hex: 0xF3E9F1)
    static let card = Color.white.opacity(0.72)
    static let cardBorder = Color(hex: 0xECECF3)
    static let border = cardBorder

    // 主色：参考图以近黑作为主操作色
    static let ink = Color(hex: 0x17171F)
    static let primary = ink
    static let primaryHi = Color(hex: 0x2C2C36)
    static let primaryDeep = Color(hex: 0x0E0E14)
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: 0x2B2B34), Color(hex: 0x121218)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let dangerGradient = LinearGradient(
        colors: [Color(hex: 0xF0837B), Color(hex: 0xDF5B53)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    // 品牌辅助绿（成功/进行中）
    static let brand = Color(hex: 0x12965C)
    static let brandHi = Color(hex: 0x27B576)

    // 文字
    static let textHi = Color(hex: 0x17171F)
    static let textMd = Color(hex: 0x6A6A7A)
    static let textLo = Color(hex: 0x9C9CAE)

    // 兼容旧引用
    static let text = textHi
    static let sub = textMd
    static let muted = textMd
    static let faint = textLo
    static let danger = Color(hex: 0xE05A52)
    static let warn = Color(hex: 0xD9931F)
    static let info = Color(hex: 0x3F74D6)

    // 玻璃 / 边框（浅色磨砂）
    static let glass = Color.white.opacity(0.62)
    static let glassHi = Color.white.opacity(0.82)
    static let fieldBg = Color(hex: 0xF1EFF6)
    static let fieldFocusBg = Color.white
    static let accentLine = Color(hex: 0xE9E9F1)
    static let accentSoft = Color(hex: 0x17171F).opacity(0.06)
    static let accentGlow = Color(hex: 0x17171F).opacity(0.12)
    static let gold = Color(hex: 0xE3B341)

    /// 卡片近实色白（对齐参考图 #F9F8F8）。
    /// 用实色而非半透明渐变，避免滚动时懒加载 cell 复用 + 半透明离屏合成导致背景闪烁/丢失。
    static let glassGradient = LinearGradient(
        colors: [Color(hex: 0xF9F8F8), Color(hex: 0xF9F8F8)],
        startPoint: .top, endPoint: .bottom)

    /// 底部悬浮栏白色玻璃
    static let tabBarGradient = LinearGradient(
        colors: [Color.white.opacity(0.92), Color.white.opacity(0.78)],
        startPoint: .top, endPoint: .bottom)

    /// 1px 边缘高光（浅色：顶部更亮）
    static let edgeStroke = LinearGradient(
        colors: [
            Color.white.opacity(0.95),
            Color(hex: 0xE7E7F0).opacity(0.9),
            Color(hex: 0xE2E2EC).opacity(0.7)
        ],
        startPoint: .top, endPoint: .bottom)

    /// 卡片顶部内高光
    static let topSheen = LinearGradient(
        colors: [Color.white.opacity(0.7), .clear],
        startPoint: .top, endPoint: .bottom)

    // 圆角（参考图大圆角）
    static let radiusLg: CGFloat = 24
    static let radiusMd: CGFloat = 20
    static let radiusSm: CGFloat = 16
    static let loginRadius: CGFloat = 28

    // 柔和阴影
    static let shadowLg = Color.black.opacity(0.14)
    static let shadowMd = Color.black.opacity(0.09)
    static let shadowSoft = Color.black.opacity(0.06)

    static let corner: CGFloat = 24
    static let pad: CGFloat = 18

    // 彩色状态徽标（pastel 底 + 深字）
    static let badgeOnFg = Color(hex: 0x15804F)
    static let badgeOnBg = Color(hex: 0xDDF6E8)
    static let badgeOnBorder = Color(hex: 0xBCEBD3)
    static let badgeOffFg = Color(hex: 0xD45049)
    static let badgeOffBg = Color(hex: 0xFDE3E1)
    static let badgeOffBorder = Color(hex: 0xF8C9C5)
    static let badgeAdminFg = Color(hex: 0x3566C4)
    static let badgeAdminBg = Color(hex: 0xE2EBFD)
    static let badgeAdminBorder = Color(hex: 0xC6D7FA)
    static let badgeWarnFg = Color(hex: 0xA96E12)
    static let badgeWarnBg = Color(hex: 0xFBEDD0)
    static let badgeWarnBorder = Color(hex: 0xF1DCAE)
    static let badgeMemberFg = Color(hex: 0x5B6472)
    static let badgeMemberBg = Color(hex: 0xEEF1F5)
    static let badgeMemberBorder = Color(hex: 0xDDE3EA)

    /// 原生 TabBar 完全透明（实际使用自定义悬浮栏，避免底部安全区出现白底）
    static func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = nil
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear

        let normal = UIColor(hex: 0x9C9CAE)
        let selected = UIColor(hex: 0x17171F)
        let item = appearance.stackedLayoutAppearance
        item.normal.iconColor = normal
        item.normal.titleTextAttributes = [.foregroundColor: normal]
        item.selected.iconColor = selected
        item.selected.titleTextAttributes = [.foregroundColor: selected]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().backgroundColor = .clear
        UITabBar.appearance().shadowImage = UIImage()

        // 清掉 TabBarController 根视图的不透明白底，让全局渐变铺到 Home 指示条区域
        UIView.appearance(whenContainedInInstancesOf: [UITabBarController.self]).backgroundColor = .clear
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255
        let g = CGFloat((hex >> 8) & 0xFF) / 255
        let b = CGFloat(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}

// MARK: - 背景
// 粉紫桃渐变背景：启动时预渲染成一张静态位图垫底，不用多层渐变 Shape。
// 20261238 验证：去掉多层渐变+导航毛玻璃后滑动底色不再丢失，
// 静态位图层不参与逐帧渐变合成，可安全恢复背景观感。
struct AppBackground: View {
    var body: some View {
        // 尺寸锁在容器内并裁剪：scaledToFill 的溢出会把 ZStack 撑出安全区，
        // 导致首页内容顶到状态栏、底部栏被挤下去（20261239 实测）。
        Color.clear
            .background(
                Image(uiImage: BackgroundArt.image)
                    .resizable()
                    .scaledToFill()
            )
            .clipped()
            .ignoresSafeArea()
    }
}

enum BackgroundArt {
    static let image: UIImage = {
        let size = CGSize(width: 780, height: 1688)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor(red: 0.969, green: 0.863, blue: 0.922, alpha: 1).cgColor,
                UIColor(red: 0.914, green: 0.890, blue: 0.973, alpha: 1).cgColor,
                UIColor(red: 0.992, green: 0.910, blue: 0.839, alpha: 1).cgColor
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                         colors: colors, locations: [0, 0.45, 1]) {
                cg.drawLinearGradient(gradient, start: .zero,
                                      end: CGPoint(x: 0, y: size.height), options: [])
            }
            // 柔和色晕（径向渐变，只在预渲染时画一次）
            let blobs: [(CGPoint, CGFloat, UIColor)] = [
                (CGPoint(x: 120, y: 240), 420, UIColor(red: 1.0, green: 0.75, blue: 0.84, alpha: 0.35)),
                (CGPoint(x: 700, y: 560), 460, UIColor(red: 0.75, green: 0.71, blue: 1.0, alpha: 0.30)),
                (CGPoint(x: 140, y: 1180), 440, UIColor(red: 1.0, green: 0.80, blue: 0.67, alpha: 0.30)),
                (CGPoint(x: 680, y: 1520), 420, UIColor(red: 1.0, green: 0.75, blue: 0.78, alpha: 0.30))
            ]
            for (center, radius, color) in blobs {
                let blobColors = [color.cgColor, color.withAlphaComponent(0).cgColor] as CFArray
                if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: blobColors, locations: [0, 1]) {
                    cg.drawRadialGradient(g, startCenter: center, startRadius: 0,
                                          endCenter: center, endRadius: radius, options: [])
                }
            }
        }
    }()
}

// MARK: - 白色玻璃卡片
struct GlassCardModifier: ViewModifier {
    var padding: CGFloat = 20
    var radius: CGFloat = Theme.radiusLg
    var shadow: Bool = true

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 滚动列表内的卡片只用实色填充 + 实色描边，不用渐变/阴影：
            // 阴影与渐变会让整卡走离屏合成，滑动时出现整卡/按钮底色间歇丢失。
            .solidBackground(color: .white, radius: radius,
                             border: UIColor(hex: 0xCFC8E2), borderWidth: 1.5)
    }
}

/// UIKit 实心底色层：SwiftUI Shape 填充在渐变/图片背景之上会整层丢失
/// （20261239 卡片变透明、头像绿圆消失），改用 UIView 自身 layer 底色，
/// 与按钮同理，不受该渲染问题影响。radius 传 999 表示胶囊。
struct SolidBackground: UIViewRepresentable {
    var color: UIColor
    var radius: CGFloat
    var border: UIColor? = nil
    var borderWidth: CGFloat = 1.5

    final class SolidView: UIView {
        var radius: CGFloat = 0
        override func layoutSubviews() {
            super.layoutSubviews()
            layer.cornerRadius = radius >= 999 ? min(bounds.width, bounds.height) / 2 : radius
        }
    }

    func makeUIView(context: Context) -> SolidView {
        let v = SolidView()
        v.isUserInteractionEnabled = false
        v.clipsToBounds = true
        return v
    }

    func updateUIView(_ v: SolidView, context: Context) {
        v.backgroundColor = color
        v.radius = radius
        v.layer.borderWidth = border == nil ? 0 : borderWidth
        v.layer.borderColor = border?.cgColor
        v.setNeedsLayout()
    }
}

extension View {
    func solidBackground(color: UIColor, radius: CGFloat,
                         border: UIColor? = nil, borderWidth: CGFloat = 1.5) -> some View {
        background(SolidBackground(color: color, radius: radius,
                                   border: border, borderWidth: borderWidth))
    }

    func glassCard(padding: CGFloat = 20, radius: CGFloat = Theme.radiusLg) -> some View {
        modifier(GlassCardModifier(padding: padding, radius: radius))
    }

    /// 旧调用兼容
    func card(padding: CGFloat = 18) -> some View {
        glassCard(padding: padding)
    }
}

/// iOS 27 透明玻璃（Liquid Glass 风格）：半透明 + 背景模糊 + 镜面高光边。
/// 只用于不参与滚动的悬浮元素（底部栏、悬浮按钮、Toast）；
/// 滚动列表内的卡片/按钮继续实色，避免滑动时底色丢失复发。
struct LiquidGlassModifier: ViewModifier {
    var radius: CGFloat = 34

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.white.opacity(0.38))
            )
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: radius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.9), Color.white.opacity(0.25)],
                            startPoint: .top, endPoint: .bottom),
                        lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.10), radius: 18, x: 0, y: 8)
    }
}

extension View {
    func liquidGlass(radius: CGFloat = 34) -> some View {
        modifier(LiquidGlassModifier(radius: radius))
    }
}

// MARK: - 按压动效
struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - 圆形图标按钮（参考图：黑实心主操作 / 白磨砂次操作）
struct GlassIconButton: View {
    let icon: String
    var size: CGFloat = 44
    var filled: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(filled ? Color.white : Theme.textHi)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(filled ? Color(hex: 0x1C1C22) : Color.white)
                )
                .overlay(
                    Circle().stroke(Color(hex: 0xEDEAF2), lineWidth: 1)
                )
        }
        .buttonStyle(PressScale())
    }
}

// MARK: - UIKit 实心按钮
// 底色直接画在 UIButton 自身的 layer.backgroundColor 上，与标题同一图层，
// 不再依赖 SwiftUI Shape 填充层在滚动合成时的绘制，避免滑动时底色间歇丢失、只剩文字。
final class SolidUIButton: UIButton {
    var capsule: Bool = false { didSet { setNeedsLayout() } }
    var fixedCornerRadius: CGFloat = 12 { didSet { setNeedsLayout() } }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = capsule ? bounds.height / 2 : fixedCornerRadius
    }
}

struct SolidUIKitButton: UIViewRepresentable {
    let title: String
    let background: UIColor
    let foreground: UIColor
    var fontSize: CGFloat = 15
    var capsule: Bool = false
    var cornerRadius: CGFloat = 12
    var horizontalPadding: CGFloat = 20
    var verticalPadding: CGFloat = 11
    var fullWidth: Bool = false
    var isEnabled: Bool = true
    var border: UIColor? = nil
    var action: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(action: action) }

    func makeUIView(context: Context) -> SolidUIButton {
        let button = SolidUIButton(type: .custom)
        button.addTarget(context.coordinator, action: #selector(Coordinator.tap), for: .touchUpInside)
        button.adjustsImageWhenHighlighted = false
        button.showsTouchWhenHighlighted = false
        button.clipsToBounds = true
        button.titleLabel?.lineBreakMode = .byTruncatingTail
        button.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return button
    }

    func updateUIView(_ button: SolidUIButton, context: Context) {
        context.coordinator.action = action
        button.setTitle(title, for: .normal)
        for state: UIControl.State in [.normal, .highlighted, .disabled, .selected] {
            button.setTitleColor(foreground, for: state)
        }
        button.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .semibold)
        button.backgroundColor = background
        button.layer.borderWidth = border == nil ? 0 : 1
        button.layer.borderColor = border?.cgColor
        button.capsule = capsule
        button.fixedCornerRadius = cornerRadius
        button.contentEdgeInsets = UIEdgeInsets(
            top: verticalPadding, left: horizontalPadding,
            bottom: verticalPadding, right: horizontalPadding)
        button.isEnabled = isEnabled
        button.setContentHuggingPriority(fullWidth ? UILayoutPriority(1) : .defaultHigh, for: .horizontal)
        button.accessibilityLabel = title
    }

    /// 高度锁定为字号+上下内边距，防止在 VStack 里被拉伸成大椭圆（20261242 登录按钮）。
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: SolidUIButton,
                      context: Context) -> CGSize? {
        let height = ceil(fontSize * 1.3) + verticalPadding * 2
        if fullWidth, let w = proposal.width, w.isFinite {
            return CGSize(width: w, height: height)
        }
        let textWidth = (title as NSString).size(
            withAttributes: [.font: UIFont.systemFont(ofSize: fontSize, weight: .semibold)]).width
        return CGSize(width: ceil(textWidth) + horizontalPadding * 2, height: height)
    }

    final class Coordinator: NSObject {
        var action: () -> Void
        init(action: @escaping () -> Void) { self.action = action }
        @objc func tap() { action() }
    }
}

// MARK: - 主按钮：近黑实心（参考图黑色 CTA）
struct PrimaryButton: View {
    let title: String
    var loading: Bool = false
    var fullWidth: Bool = true
    var action: () -> Void

    var body: some View {
        SolidUIKitButton(
            title: title,
            background: UIColor(hex: 0x17171F),
            foreground: .white,
            fontSize: 16,
            capsule: true,
            horizontalPadding: 24,
            verticalPadding: 16,
            fullWidth: fullWidth,
            isEnabled: !loading
        ) {
            guard !loading else { return }
            action()
        }
        .frame(maxWidth: fullWidth ? .infinity : nil)
    }
}

/// 小按钮：primary 实心黑 / plain 浅灰 / danger 浅红描边
struct SmallButton: View {
    enum Kind { case primary, plain, danger }
    let title: String
    var kind: Kind = .primary
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .foregroundStyle(foreground)
                .background {
                    Capsule().fill(fill)
                }
                .overlay {
                    if kind != .primary {
                        Capsule().stroke(border, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(false)
        .opacity(1)
    }

    private var foreground: Color {
        switch kind {
        case .primary: return .white
        case .danger: return Theme.danger
        case .plain: return Theme.textHi
        }
    }
    private var fill: Color {
        switch kind {
        case .primary: return Color(hex: 0x14141A)
        case .danger: return Theme.badgeOffBg
        case .plain: return Color(hex: 0xE9E9F0)
        }
    }
    private var border: Color {
        switch kind {
        case .plain: return Theme.accentLine
        case .danger: return Theme.badgeOffBorder
        case .primary: return .clear
        }
    }
}

/// 兼容旧调用：参考图实心胶囊（主操作黑底白字 / 删除浅红底红字）
struct GhostButton: View {
    let title: String
    var danger: Bool = false
    var action: () -> Void
    var body: some View {
        SolidUIKitButton(
            title: title,
            background: danger ? UIColor(hex: 0xFDE3E1) : UIColor(hex: 0x1C1C22),
            foreground: danger ? UIColor(hex: 0xE05A52) : .white,
            fontSize: 15,
            capsule: true,
            horizontalPadding: 20,
            verticalPadding: 11,
            border: danger ? UIColor(hex: 0xF8C9C5) : nil,
            action: action
        )
    }
}

// MARK: - 输入框：浅色玻璃
struct Field: View {
    var title: String? = nil
    var icon: String? = nil
    let placeholder: String
    @Binding var text: String
    var secure: Bool = false
    var keyboard: UIKeyboardType = .default
    var minHeight: CGFloat = 50

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textMd)
            }
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.textLo)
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
                .foregroundStyle(Theme.textHi)
                .font(.system(size: 15))
            }
            .padding(.horizontal, 15)
            .frame(minHeight: minHeight)
            // 实色底，不叠材质模糊/阴影，避免滚动卡片内出现离屏合成层
            .solidBackground(color: focused ? UIColor(hex: 0xECE9F7) : UIColor(hex: 0xF1EFF6),
                             radius: 18,
                             border: focused ? UIColor(hex: 0x8E86AD) : UIColor(hex: 0xCFC8E2),
                             borderWidth: 1.5)
            .focused($focused)
        }
    }
}

// MARK: - 徽标（pastel 彩色胶囊）
struct Badge: View {
    enum Kind { case on, off, admin, warn, member }
    let text: String
    var kind: Kind = .on

    init(text: String, color: Color? = nil, kind: Kind = .on) {
        self.text = text
        if let color {
            if color == Theme.danger { self.kind = .off }
            else if color == Theme.info { self.kind = .admin }
            else if color == Theme.warn { self.kind = .warn }
            else { self.kind = .on }
        } else {
            self.kind = kind
        }
    }

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .foregroundStyle(fg)
            .solidBackground(color: bgUI, radius: 999, border: borderUI, borderWidth: 1.5)
    }

    private var fg: Color {
        switch kind {
        case .on: return Theme.badgeOnFg
        case .off: return Theme.badgeOffFg
        case .admin: return Theme.badgeAdminFg
        case .warn: return Theme.badgeWarnFg
        case .member: return Theme.badgeMemberFg
        }
    }
    private var bg: Color {
        switch kind {
        case .on: return Theme.badgeOnBg
        case .off: return Theme.badgeOffBg
        case .admin: return Theme.badgeAdminBg
        case .warn: return Theme.badgeWarnBg
        case .member: return Theme.badgeMemberBg
        }
    }
    private var bgUI: UIColor {
        switch kind {
        case .on: return UIColor(hex: 0xDDF6E8)
        case .off: return UIColor(hex: 0xFDE3E1)
        case .admin: return UIColor(hex: 0xE2EBFD)
        case .warn: return UIColor(hex: 0xFBEDD0)
        case .member: return UIColor(hex: 0xEEF1F5)
        }
    }
    private var borderUI: UIColor {
        switch kind {
        case .on: return UIColor(hex: 0x8FD8B4)
        case .off: return UIColor(hex: 0xF3A9A4)
        case .admin: return UIColor(hex: 0xA9C4F5)
        case .warn: return UIColor(hex: 0xF0CD7E)
        case .member: return UIColor(hex: 0xC4B8EC)
        }
    }
    private var border: Color {
        switch kind {
        case .on: return Theme.badgeOnBorder
        case .off: return Theme.badgeOffBorder
        case .admin: return Theme.badgeAdminBorder
        case .warn: return Theme.badgeWarnBorder
        case .member: return Theme.badgeMemberBorder
        }
    }
}

// MARK: - Toast（白色玻璃）
struct ToastView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Theme.textHi)
            .padding(.horizontal, 26)
            .padding(.vertical, 13)
            .solidBackground(color: .white, radius: 999,
                             border: UIColor(hex: 0xCFC8E2), borderWidth: 1.5)
            .padding(.top, 12)
    }
}

// MARK: - 页头
struct PageHeader: View {
    var logo: Bool = false
    let title: String
    var titleSize: CGFloat = 26
    var subs: [String] = []

    var body: some View {
        VStack(spacing: 0) {
            if logo {
                Image("Logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 12)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.6), lineWidth: 1))
                    .floatY()
                    .padding(.bottom, 14)
            }
            Text(title)
                .font(.system(size: titleSize, weight: .bold))
                .tracking(1)
                .foregroundStyle(Theme.textHi)
            ForEach(subs, id: \.self) { s in
                Text(s)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textMd)
                    .multilineTextAlignment(.center)
                    .padding(.top, 9)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 26)
    }
}

private struct FloatY: ViewModifier {
    @State private var up = false
    func body(content: Content) -> some View {
        content
            .offset(y: up ? -7 : 0)
            .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: up)
            .onAppear { up = true }
    }
}
extension View {
    func floatY() -> some View { modifier(FloatY()) }
}

// MARK: - 语言悬浮球（白色玻璃）
struct LanguageFab: View {
    @ObservedObject var lang = LanguageManager.shared
    @State private var open = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            if open {
                VStack(spacing: 2) {
                    ForEach(Lang.supported, id: \.self) { code in
                        Button {
                            lang.current = code
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) { open = false }
                        } label: {
                            Text(languageName(code))
                                .font(.system(size: 13.5, weight: lang.current == code ? .bold : .regular))
                                .foregroundStyle(lang.current == code ? Theme.ink : Theme.textMd)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(lang.current == code ? Theme.accentSoft : .clear)
                                .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                }
                .padding(6)
                .frame(width: 150)
                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.glassHi))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.edgeStroke, lineWidth: 1))
                .shadow(color: Theme.shadowLg, radius: 24, x: 0, y: 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) { open.toggle() }
            } label: {
                Text("🌐")
                    .font(.system(size: 18))
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Theme.glass))
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(Theme.edgeStroke, lineWidth: 1))
                    .shadow(color: Theme.shadowSoft, radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PressScale())
        }
    }

    private func languageName(_ code: String) -> String {
        switch code {
        case "zh-CN": return "简体中文"
        case "zh-TW": return "繁體中文"
        default: return "English"
        }
    }
}

// MARK: - 旧版导航组件（保留兼容，随新配色）
struct NavGrid<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) { content }
            .padding(.top, 30)
    }
}

struct NavPill: View {
    enum Kind { case primary, plain, danger }
    let title: String
    var kind: Kind = .primary
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .foregroundStyle(foreground)
                .background(Capsule().fill(background))
                .overlay(Capsule().stroke(border, lineWidth: kind == .plain ? 1 : 0))
                .shadow(color: shadow, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScale())
    }
    private var foreground: Color {
        switch kind { case .primary, .danger: return .white; case .plain: return Theme.textMd }
    }
    private var background: some ShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.primaryGradient)
        case .danger: return AnyShapeStyle(Theme.dangerGradient)
        case .plain: return AnyShapeStyle(Color.white.opacity(0.72))
        }
    }
    private var border: Color { Theme.accentLine }
    private var shadow: Color {
        switch kind {
        case .primary: return Color.black.opacity(0.18)
        case .danger: return Color.red.opacity(0.16)
        case .plain: return .clear
        }
    }
}

struct NavLinkPill<Destination: View>: View {
    let title: String
    var kind: NavPill.Kind = .primary
    let destination: () -> Destination
    var body: some View {
        NavigationLink { destination() } label: {
            Text(title).font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .foregroundStyle(kind == .plain ? Theme.textMd : .white)
                .background(Capsule().fill(background))
                .overlay(Capsule().stroke(Theme.accentLine, lineWidth: kind == .plain ? 1 : 0))
                .shadow(color: kind == .primary ? Color.black.opacity(0.18) : .clear, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScale())
    }
    private var background: some ShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.primaryGradient)
        case .danger: return AnyShapeStyle(Theme.dangerGradient)
        case .plain: return AnyShapeStyle(Color.white.opacity(0.72))
        }
    }
}

struct AdminBottomNav: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var auth: AuthStore
    var body: some View {
        HStack(spacing: 10) {
            NavPill(title: L("backHome"), kind: .plain) { dismiss() }
            NavPill(title: L("logout"), kind: .danger) { auth.logout() }
        }
        .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 12)
        .background(
            Rectangle().fill(Theme.glassHi)
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
