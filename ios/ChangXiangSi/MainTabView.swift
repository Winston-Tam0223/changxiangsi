import SwiftUI

struct TabItem: Identifiable {
    let id = UUID()
    let tag: Int
    let icon: String
    let title: String
}

struct MainTabView: View {
    @EnvironmentObject var auth: AuthStore
    @State private var tab = 0

    init() { Theme.configureTabBar() }

    private var items: [TabItem] {
        var list = [
            TabItem(tag: 0, icon: "clock.fill", title: L("timePublish"))
        ]
        if auth.user?.isAdmin == true {
            list.append(contentsOf: [
                TabItem(tag: 1, icon: "list.bullet.rectangle", title: L("adminPanel")),
                TabItem(tag: 2, icon: "person.2.fill", title: L("userManage")),
                TabItem(tag: 3, icon: "doc.text.fill", title: L("loginLog"))
            ])
        }
        return list
    }

    var body: some View {
        TabView(selection: $tab) {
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
        .tint(Theme.primary)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) {
            FloatingTabBar(items: items, selection: $tab)
        }
    }
}

// MARK: - 悬浮玻璃底部栏（参考视频：深色毛玻璃 + 弹性胶囊选中）
struct FloatingTabBar: View {
    let items: [TabItem]
    @Binding var selection: Int
    @Namespace private var pillNS

    var body: some View {
        HStack(spacing: 2) {
            ForEach(items) { item in
                let active = selection == item.tag
                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                        selection = item.tag
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: active ? .semibold : .regular))
                        if active {
                            Text(item.title)
                                .font(.system(size: 12.5, weight: .semibold))
                                .fixedSize()
                                .transition(.opacity.combined(with: .move(edge: .leading)))
                        }
                    }
                    .foregroundStyle(active ? Theme.textHi : Theme.textLo)
                    .padding(.horizontal, active ? 15 : 12)
                    .padding(.vertical, 11)
                    .background {
                        if active {
                            Capsule()
                                .fill(Theme.primaryGradient)
                                .background(.ultraThinMaterial, in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                                .overlay(Capsule().fill(Theme.topSheen).allowsHitTesting(false))
                                .shadow(color: Color.black.opacity(0.28), radius: 12, x: 0, y: 7)
                                .matchedGeometryEffect(id: "activePill", in: pillNS)
                        }
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(7)
        .background(
            RoundedRectangle(cornerRadius: 27)
                .fill(Theme.tabBarGradient)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 27))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 27)
                .stroke(Theme.edgeStroke, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.5), radius: 24, x: 0, y: 14)
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
    }
}
