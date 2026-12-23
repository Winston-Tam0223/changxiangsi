import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var auth: AuthStore
    @State private var tab = 0

    init() { Theme.configureTabBar() }

    var body: some View {
        TabView(selection: $tab) {
            HomeView()
                .tabItem { Label(L("appTitle"), systemImage: "clock.fill") }
                .tag(0)

            if auth.user?.isAdmin == true {
                TaskAdminView()
                    .tabItem { Label(L("adminPanel"), systemImage: "list.bullet.rectangle") }
                    .tag(1)

                UsersView()
                    .tabItem { Label(L("userManage"), systemImage: "person.2.fill") }
                    .tag(2)

                LoginLogsView()
                    .tabItem { Label(L("loginLog"), systemImage: "doc.text.fill") }
                    .tag(3)
            }
        }
        .tint(Theme.primary)
    }
}
