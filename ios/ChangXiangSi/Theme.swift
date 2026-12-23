import SwiftUI
import UIKit

// ============================================================
// 与网页 public/ui.css 完全对齐的深色科技风设计系统
// 近黑绿多层光晕 + 渐变网格 + 颗粒 + 玻璃拟态
// ============================================================
enum Theme {
    // 背景
    static let bg0 = Color(hex: 0x040B08)
    static let bg1 = Color(hex: 0x081A12)
    static let bg2 = Color(hex: 0x0C2519)
    static let bgEnd = Color(hex: 0x0A2116)

    // 旧引用兼容别名（视频参数：玻璃填充约 54%，模糊约 22–28px）
    static let bg = Color(hex: 0x081A12)
    static let card = Color(hex: 0x14281F).opacity(0.56)
    static let cardBorder = Color(hex: 0x9AD8BE).opacity(0.18)
    static let border = cardBorder

    // 主色
    static let primary = Color(hex: 0x34C17E)
    static let primaryHi = Color(hex: 0x5FD498)
    static let primaryDeep = Color(hex: 0x2BB36C)
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: 0x3FD18A), Color(hex: 0x2BB36C)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let dangerGradient = LinearGradient(
        colors: [Color(hex: 0xE0786F), Color(hex: 0xC2574F)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    // 文字
    static let textHi = Color(hex: 0xEEF8F1)
    static let textMd = Color(hex: 0xB7D3C4)
    static let textLo = Color(hex: 0x7FA394)

    // 兼容旧引用
    static let text = textHi
    static let sub = textMd
    static let muted = textMd
    static let faint = textLo
    static let danger = Color(hex: 0xEF7D74)
    static let warn = Color(hex: 0xE8C45A)
    static let info = Color(hex: 0x78AAFF)

    // 玻璃 / 边框（低透明度深色填充 + 背景模糊，让底层色彩透出）
    static let glass = Color(hex: 0x14281F).opacity(0.50)
    static let glassHi = Color(hex: 0x12261D).opacity(0.64)
    static let fieldBg = Color(hex: 0x0E2119).opacity(0.55)
    static let fieldFocusBg = Color(hex: 0x102A1E).opacity(0.72)
    static let accentLine = Color(hex: 0x9AD8BE).opacity(0.18)
    static let accentSoft = Color(hex: 0x34C17E).opacity(0.16)
    static let accentGlow = Color(hex: 0x34C17E).opacity(0.35)
    static let gold = Color(hex: 0xF5C04A)

    /// 卡片玻璃渐变填充（上略亮，模拟顶部受光）
    static let glassGradient = LinearGradient(
        colors: [Color(hex: 0x1A2E25).opacity(0.52),
                 Color(hex: 0x0C1A14).opacity(0.44)],
        startPoint: .top, endPoint: .bottom)

    /// 底部悬浮栏渐变
    static let tabBarGradient = LinearGradient(
        colors: [Color(hex: 0x1B2D26).opacity(0.66),
                 Color(hex: 0x0B1712).opacity(0.60)],
        startPoint: .top, endPoint: .bottom)

    /// 1px 边缘高光：顶部更亮、向下衰减（视频：上沿内描边）
    static let edgeStroke = LinearGradient(
        colors: [
            Color.white.opacity(0.22),
            Color(hex: 0x9AD8BE).opacity(0.12),
            Color(hex: 0x9AD8BE).opacity(0.05)
        ],
        startPoint: .top, endPoint: .bottom)

    /// 卡片顶部内高光
    static let topSheen = LinearGradient(
        colors: [Color.white.opacity(0.08), .clear],
        startPoint: .top, endPoint: .bottom)

    /// 底部 TabBar 深色毛玻璃外观
    static func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemThinMaterialDark)
        appearance.backgroundColor = UIColor(hex: 0x0A1B13).withAlphaComponent(0.55)
        appearance.shadowColor = UIColor(hex: 0x78D2AA).withAlphaComponent(0.18)

        let normal = UIColor(hex: 0x7FA394)
        let selected = UIColor(hex: 0x5FD498)
        let item = appearance.stackedLayoutAppearance
        item.normal.iconColor = normal
        item.normal.titleTextAttributes = [.foregroundColor: normal]
        item.selected.iconColor = selected
        item.selected.titleTextAttributes = [.foregroundColor: selected]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    // 圆角
    static let radiusLg: CGFloat = 22
    static let radiusMd: CGFloat = 16
    static let radiusSm: CGFloat = 10
    static let loginRadius: CGFloat = 20

    // 阴影
    static let shadowLg = Color.black.opacity(0.52)
    static let shadowMd = Color.black.opacity(0.40)
    static let shadowSoft = Color.black.opacity(0.30)

    static let corner: CGFloat = 22
    static let pad: CGFloat = 16

    // 徽标
    static let badgeOnFg = Color(hex: 0x7EE0AE)
    static let badgeOnBg = Color(hex: 0x34C17E).opacity(0.15)
    static let badgeOnBorder = Color(hex: 0x34C17E).opacity(0.32)
    static let badgeOffFg = Color(hex: 0xF2A29B)
    static let badgeOffBg = Color(hex: 0xEF7D74).opacity(0.13)
    static let badgeOffBorder = Color(hex: 0xEF7D74).opacity(0.30)
    static let badgeAdminFg = Color(hex: 0xA9C6FF)
    static let badgeAdminBg = Color(hex: 0x78AAFF).opacity(0.12)
    static let badgeAdminBorder = Color(hex: 0x78AAFF).opacity(0.28)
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

// MARK: - 全局背景：多层光晕 + 网格 + 颗粒（对齐 body::before/::after）
struct AppBackground: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 基础对角渐变
                LinearGradient(
                    colors: [Theme.bg0, Theme.bg1, Theme.bgEnd],
                    startPoint: .topLeading, endPoint: .bottomTrailing)

                // 三团径向光晕（加强，给玻璃提供可透出的色彩）
                RadialGradient(
                    colors: [Color(hex: 0x34C17E).opacity(0.22), .clear],
                    center: UnitPoint(x: 0.12, y: -0.08),
                    startRadius: 0, endRadius: 580)
                RadialGradient(
                    colors: [Color(hex: 0x46C88C).opacity(0.15), .clear],
                    center: UnitPoint(x: 1.08, y: 0.08),
                    startRadius: 0, endRadius: 500)
                RadialGradient(
                    colors: [Color(hex: 0x1E7854).opacity(0.20), .clear],
                    center: UnitPoint(x: 0.5, y: 1.18),
                    startRadius: 0, endRadius: 640)
                RadialGradient(
                    colors: [Color(hex: 0xF5C04A).opacity(0.05), .clear],
                    center: UnitPoint(x: 0.9, y: 0.34),
                    startRadius: 0, endRadius: 320)

                // 网格（56px，径向遮罩）
                GridLines()
                    .mask(
                        RadialGradient(
                            colors: [.black, .black.opacity(0.6), .clear],
                            center: UnitPoint(x: 0.5, y: 0.38),
                            startRadius: 40, endRadius: max(geo.size.width, geo.size.height) * 0.72)
                    )

                // 颗粒
                NoiseTexture()
                    .opacity(0.22)
                    .blendMode(.overlay)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }
}

private struct GridLines: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let step: CGFloat = 56
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(Color(hex: 0x8CDCB4).opacity(0.07)), lineWidth: 1)
        }
    }
}

private struct NoiseTexture: View {
    static let image: UIImage = {
        let side = 180
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side))
        return renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setFillColor(UIColor.white.withAlphaComponent(0.5).cgColor)
            for _ in 0..<(side * side / 3) {
                let x = CGFloat.random(in: 0..<CGFloat(side))
                let y = CGFloat.random(in: 0..<CGFloat(side))
                let a = CGFloat.random(in: 0.05...0.5)
                cg.setFillColor(UIColor(white: CGFloat.random(in: 0.2...1), alpha: a).cgColor)
                cg.fill(CGRect(x: x, y: y, width: 1, height: 1))
            }
        }
    }()

    var body: some View {
        Image(uiImage: Self.image)
            .resizable()
            .scaledToFill()
    }
}

// MARK: - 玻璃卡片
struct GlassCardModifier: ViewModifier {
    var padding: CGFloat = 22
    var radius: CGFloat = Theme.radiusLg
    var shadow: Bool = true

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(Theme.glassGradient)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(Theme.edgeStroke, lineWidth: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .fill(Theme.topSheen)
                    .allowsHitTesting(false)
            )
            .shadow(color: shadow ? Theme.shadowMd : .clear, radius: 22, x: 0, y: 16)
    }
}

extension View {
    func glassCard(padding: CGFloat = 22, radius: CGFloat = Theme.radiusLg) -> some View {
        modifier(GlassCardModifier(padding: padding, radius: radius))
    }

    /// 旧调用兼容
    func card(padding: CGFloat = 18) -> some View {
        glassCard(padding: padding)
    }
}

// MARK: - 按钮
struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    let title: String
    var loading: Bool = false
    var fullWidth: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if loading { ProgressView().tint(.white) }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .foregroundStyle(.white)
            .background(Theme.primaryGradient)
            .clipShape(Capsule())
            .shadow(color: Color(hex: 0x2BB36C).opacity(0.32), radius: 13, x: 0, y: 10)
            .overlay(
                Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
        }
        .buttonStyle(PressScale())
        .disabled(loading)
    }
}

/// 小按钮：primary / plain / danger，对应网页 .btn.small
struct SmallButton: View {
    enum Kind { case primary, plain, danger }
    let title: String
    var kind: Kind = .primary
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12.5, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .foregroundStyle(foreground)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: 9))
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(border, lineWidth: kind == .plain ? 1 : 0)
                )
                .shadow(color: kind == .primary ? Color(hex: 0x2BB36C).opacity(0.25)
                        : kind == .danger ? Color(hex: 0xC2574F).opacity(0.22) : .clear,
                        radius: 8, x: 0, y: 5)
        }
        .buttonStyle(PressScale())
    }

    private var foreground: Color {
        switch kind {
        case .primary: return .white
        case .danger: return .white
        case .plain: return Theme.textMd
        }
    }
    private var background: some ShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.primaryGradient)
        case .danger: return AnyShapeStyle(Theme.dangerGradient)
        case .plain: return AnyShapeStyle(Color(hex: 0x8CC8AA).opacity(0.07))
        }
    }
    private var border: Color {
        kind == .plain ? Theme.accentLine : .clear
    }
}

/// 兼容旧调用：danger 红渐变，否则绿色小按钮
struct GhostButton: View {
    let title: String
    var danger: Bool = false
    var action: () -> Void
    var body: some View {
        SmallButton(title: title, kind: danger ? .danger : .primary, action: action)
    }
}

// MARK: - 输入框（对齐 .field input / .f-input）
struct Field: View {
    var title: String? = nil
    var icon: String? = nil
    let placeholder: String
    @Binding var text: String
    var secure: Bool = false
    var keyboard: UIKeyboardType = .default
    var minHeight: CGFloat = 46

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
            .background(focused ? Theme.fieldFocusBg : Theme.fieldBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(focused ? Theme.primary : Theme.accentLine, lineWidth: 1)
            )
            .shadow(color: focused ? Theme.accentSoft : .clear, radius: 10)
            .focused($focused)
        }
    }
}

// MARK: - 徽标
struct Badge: View {
    enum Kind { case on, off, admin }
    let text: String
    var kind: Kind = .on

    init(text: String, color: Color? = nil, kind: Kind = .on) {
        self.text = text
        if let color {
            self.kind = color == Theme.danger ? .off : (color == Theme.info ? .admin : .on)
        } else {
            self.kind = kind
        }
    }

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 11)
            .padding(.vertical, 3)
            .foregroundStyle(fg)
            .background(bg)
            .overlay(Capsule().stroke(border, lineWidth: 1))
            .clipShape(Capsule())
    }

    private var fg: Color {
        switch kind {
        case .on: return Theme.badgeOnFg
        case .off: return Theme.badgeOffFg
        case .admin: return Theme.badgeAdminFg
        }
    }
    private var bg: Color {
        switch kind {
        case .on: return Theme.badgeOnBg
        case .off: return Theme.badgeOffBg
        case .admin: return Theme.badgeAdminBg
        }
    }
    private var border: Color {
        switch kind {
        case .on: return Theme.badgeOnBorder
        case .off: return Theme.badgeOffBorder
        case .admin: return Theme.badgeAdminBorder
        }
    }
}

// MARK: - Toast
struct ToastView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.system(size: 14))
            .foregroundStyle(Theme.textHi)
            .padding(.horizontal, 26)
            .padding(.vertical, 12)
            .background(Theme.glassHi)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Theme.accentLine, lineWidth: 1))
            .clipShape(Capsule())
            .shadow(color: Theme.shadowLg, radius: 20, x: 0, y: 10)
            .padding(.bottom, 24)
    }
}

// MARK: - 页头（居中 Logo + 标题 + 副标题）
struct PageHeader: View {
    var logo: Bool = false
    let title: String
    var titleSize: CGFloat = 24
    var subs: [String] = []

    var body: some View {
        VStack(spacing: 0) {
            if logo {
                Image("Logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.42), radius: 17, x: 0, y: 14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color(hex: 0x34C17E).opacity(0.06), lineWidth: 5)
                    )
                    .floatY()
                    .padding(.bottom, 14)
            }
            Text(title)
                .font(.system(size: titleSize, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(Theme.textHi)
                .shadow(color: Color(hex: 0x34C17E).opacity(0.28), radius: 17)
            ForEach(subs, id: \.self) { s in
                Text(s)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textLo)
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
            .offset(y: up ? -9 : 0)
            .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: up)
            .onAppear { up = true }
    }
}
extension View {
    func floatY() -> some View { modifier(FloatY()) }
}

// MARK: - 语言切换悬浮球（网页右上角 🌐）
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
                                .foregroundStyle(lang.current == code ? Theme.primaryHi : Theme.textMd)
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
                .background(Color(hex: 0x0C2017).opacity(0.94))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.accentLine, lineWidth: 1))
                .shadow(color: Theme.shadowLg, radius: 24, x: 0, y: 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) { open.toggle() }
            } label: {
                Text("🌐")
                    .font(.system(size: 18))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: 0x0E241B).opacity(0.6))
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(Theme.accentLine, lineWidth: 1))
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

// MARK: - 底部导航按钮组（网页 .nav-row，移动端两列胶囊）
struct NavGrid<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                  spacing: 10) {
            content
        }
        .padding(.top, 30)
    }
}

/// 导航大胶囊（用于首页跳转 / 退出），与网页 .btn 一致
struct NavPill: View {
    enum Kind { case primary, plain, danger }
    let title: String
    var kind: Kind = .primary
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(foreground)
                .background(background)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(border, lineWidth: kind == .plain ? 1 : 0))
                .shadow(color: shadow, radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScale())
    }

    private var foreground: Color {
        switch kind {
        case .primary, .danger: return .white
        case .plain: return Theme.textMd
        }
    }
    private var background: some ShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.primaryGradient)
        case .danger: return AnyShapeStyle(Theme.dangerGradient)
        case .plain: return AnyShapeStyle(Color(hex: 0x8CC8AA).opacity(0.07))
        }
    }
    private var border: Color { Theme.accentLine }
    private var shadow: Color {
        switch kind {
        case .primary: return Color(hex: 0x2BB36C).opacity(0.30)
        case .danger: return Color(hex: 0xC2574F).opacity(0.26)
        case .plain: return .clear
        }
    }
}

/// 可跳转的导航胶囊（NavigationLink）
struct NavLinkPill<Destination: View>: View {
    let title: String
    var kind: NavPill.Kind = .primary
    let destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(kind == .plain ? Theme.textMd : .white)
                .background(background)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Theme.accentLine, lineWidth: kind == .plain ? 1 : 0))
                .shadow(color: kind == .primary ? Color(hex: 0x2BB36C).opacity(0.30) : .clear,
                        radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScale())
    }

    private var background: some ShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(Theme.primaryGradient)
        case .danger: return AnyShapeStyle(Theme.dangerGradient)
        case .plain: return AnyShapeStyle(Color(hex: 0x8CC8AA).opacity(0.07))
        }
    }
}

// MARK: - 管理页底部导航（返回首页 / 退出登录）
struct AdminBottomNav: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var auth: AuthStore

    var body: some View {
        HStack(spacing: 10) {
            NavPill(title: L("backHome"), kind: .plain) { dismiss() }
            NavPill(title: L("logout"), kind: .danger) { auth.logout() }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(
            Rectangle()
                .fill(Theme.glassHi)
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
