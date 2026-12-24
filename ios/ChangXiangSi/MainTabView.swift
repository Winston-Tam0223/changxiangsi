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
            TabItem(tag: 0, icon: "clock", title: L("timePublish"))
        ]
        if auth.user?.isAdmin == true {
            list.append(contentsOf: [
                TabItem(tag: 1, icon: "list.bullet.rectangle", title: L("adminPanel")),
                TabItem(tag: 2, icon: "person.2", title: L("userManage")),
                TabItem(tag: 3, icon: "doc.text", title: L("loginLog"))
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

// MARK: - 悬浮白色玻璃底栏（图标在上、文字在下；选中黑色大胶囊）
struct FloatingTabBar: View {
    let items: [TabItem]
    @Binding var selection: Int
    @Namespace private var pillNS

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let active = selection == item.tag
                Button {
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
                    .foregroundStyle(active ? Color.white : Theme.textHi.opacity(0.72))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background {
                        if active {
                            Capsule()
                                .fill(Theme.primaryGradient)
                                .background(.ultraThinMaterial, in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                                .overlay(Capsule().fill(Theme.topSheen).allowsHitTesting(false))
                                .shadow(color: Color.black.opacity(0.26), radius: 13, x: 0, y: 8)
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
                .fill(Theme.tabBarGradient)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 30))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(Theme.edgeStroke, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 12)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }
}
