import SwiftUI

struct TabItem: Identifiable {
    // 用 tag 做稳定身份，避免每次 body 求值都生成新 UUID 导致整栏重建
    var id: Int { tag }
    let tag: Int
    let icon: String
    let title: String
    /// 动作项（如「刷新时间」）：点击只执行动作，不切换 Tab
    var isRefresh: Bool = false
}

struct MainTabView: View {
    @EnvironmentObject var auth: AuthStore
    @EnvironmentObject var router: TabRouter

    init() { Theme.configureTabBar() }

    private var items: [TabItem] {
        var list = [
            TabItem(tag: 0, icon: "clock", title: L("timePublish"))
        ]
        if auth.user?.isAdmin == true {
            list.append(contentsOf: [
                TabItem(tag: 1, icon: "list.bullet.rectangle", title: L("adminPanel")),
                TabItem(tag: 2, icon: "person.2", title: L("userManage")),
                TabItem(tag: 3, icon: "doc.text", title: L("loginLog"))
            ])
        } else {
            // 普通成员：时间发布 + 刷新时间（刷新为动作项，不切换页面）
            list.append(TabItem(tag: 99, icon: "arrow.clockwise", title: L("refreshTime"), isRefresh: true))
        }
        return list
    }

    var body: some View {
        ZStack {
            // 全局渐变铺底，覆盖底部安全区/悬浮栏周围，避免出现白色块
            AppBackground()
            VStack(spacing: 0) {
            TabView(selection: $router.selected) {
                HomeView()
                    .tag(0)

                if auth.user?.isAdmin == true {
                    TaskAdminView()
                        .tag(1)
                    UsersView()
                        .tag(2)
                    LoginLogsView()
                        .tag(3)
                }
            }
            .background(Color.clear)
            // 底部渐变过渡带：内容滑到底部时慢慢淡入底栏衬底色，不再硬切。
            // 静态 CAGradientLayer（非 SwiftUI 渐变 Shape、不进滚动区），
            // 不参与逐帧合成，避免重现滑动底色闪烁；不挡触摸。
            .overlay(alignment: .bottom) {
                BottomFadeStrip()
                    .frame(height: 44)
                    .allowsHitTesting(false)
            }
            .tint(Theme.primary)
            .toolbar(.hidden, for: .tabBar)
            .onAppear { router.selected = 0 }
            .frame(maxHeight: .infinity)
            // 底栏占布局空间而非悬浮叠加：各页 ScrollView 到底栏上方为止，
            // 内容再也滑不进底栏下面（safeAreaInset 时滚动内容会钻进 inset 区）。
            FloatingTabBar(items: items, selection: $router.selected) {
                router.requestHomeRefresh()
            }
            }
        }
    }
}

/// 底部渐变过渡带：UIKit 静态 CAGradientLayer，从透明渐变到与底栏衬底
/// 相同的粉色（0xF7E9EF）不透明，与衬底无缝衔接。
struct BottomFadeStrip: UIViewRepresentable {
    final class FadeView: UIView {
        override class var layerClass: AnyClass { CAGradientLayer.self }
        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            let base = UIColor(hex: 0xF7E9EF)
            let gradient = layer as! CAGradientLayer
            gradient.colors = [
                base.withAlphaComponent(0).cgColor,
                base.withAlphaComponent(0.55).cgColor,
                base.withAlphaComponent(1).cgColor
            ]
            gradient.locations = [0, 0.55, 1]
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    }

    func makeUIView(context: Context) -> FadeView { FadeView() }
    func updateUIView(_ uiView: FadeView, context: Context) {}
}

/// 顶部渐变过渡带：挂在带导航栏页面的内容顶部（导航栏下沿），
/// UIKit 静态 CAGradientLayer，从导航栏底色不透明渐变到透明，
/// 内容滑上去时慢慢淡掉，不再在栏下沿硬切一条直线。不挡触摸。
struct TopFadeStrip: UIViewRepresentable {
    final class FadeView: UIView {
        override class var layerClass: AnyClass { CAGradientLayer.self }
        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            // 与导航栏渐变图底部同色（App.swift navBarGradientImage 终点色）
            let base = UIColor(red: 0.969, green: 0.863, blue: 0.922, alpha: 1)
            let gradient = layer as! CAGradientLayer
            gradient.colors = [
                base.withAlphaComponent(1).cgColor,
                base.withAlphaComponent(0.55).cgColor,
                base.withAlphaComponent(0).cgColor
            ]
            gradient.locations = [0, 0.45, 1]
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    }

    func makeUIView(context: Context) -> FadeView { FadeView() }
    func updateUIView(_ uiView: FadeView, context: Context) {}
}

extension View {
    /// 导航栏下沿渐变过渡（管理员后台/用户管理/登录日志/设置一致）
    func topFade() -> some View {
        overlay(alignment: .top) {
            TopFadeStrip()
                .frame(height: 44)
                .allowsHitTesting(false)
        }
    }
}

// MARK: - 悬浮白色玻璃底栏（图标在上、文字在下；选中黑色大胶囊）
struct FloatingTabBar: View {
    let items: [TabItem]
    @Binding var selection: Int
    var onRefresh: (() -> Void)? = nil
    @Namespace private var pillNS

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let active = selection == item.tag
                Button {
                    if item.isRefresh {
                        onRefresh?()
                        return
                    }
                    // 不用 withAnimation 切页：会让两个页面交叉淡入重叠；
                    // 黑胶囊滑动动画由底栏自身的 animation(value:) 驱动。
                    selection = item.tag
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 21, weight: active ? .medium : .regular))
                            .symbolRenderingMode(.monochrome)
                            .frame(height: 24)
                        Text(item.title)
                            .font(.system(size: 11.5, weight: active ? .semibold : .medium))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .foregroundStyle(active ? Color.white : Color.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background {
                        if active {
                            Capsule()
                                .fill(Color.black)
                                .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 6)
                                .matchedGeometryEffect(id: "activePill", in: pillNS)
                        }
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(item.title)
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 36, style: .continuous).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 36, style: .continuous).stroke(Color(hex: 0xEDEAF2), lineWidth: 1))
        .animation(.spring(response: 0.4, dampingFraction: 0.74), value: selection)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        // 底栏后方整条实色衬底：页面内容滑到底部时被衬底挡住，
        // 不再从悬浮栏四周缝隙透出来与底栏重叠。
        .background(
            Color(hex: 0xF7E9EF)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
