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
            .tint(Theme.primary)
            .toolbar(.hidden, for: .tabBar)
            .onAppear { router.selected = 0 }
            .safeAreaInset(edge: .bottom) {
                FloatingTabBar(items: items, selection: $router.selected) {
                    router.requestHomeRefresh()
                }
                // 恢复底部白色安全区色块（含 Home 指示条区域），顶部分割线
                .background(
                    Color.white
                        .ignoresSafeArea(edges: .bottom)
                )
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.black.opacity(0.06))
                        .frame(height: 1)
                }
            }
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
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.74)) {
                        selection = item.tag
                    }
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
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }
}
