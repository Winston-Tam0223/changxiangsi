import SwiftUI
import UIKit

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared

    init() {
        // 去掉导航栏底部默认分割线，让标题与内容自然融合
        let nav = UINavigationBar.appearance()
        nav.shadowImage = UIImage()
        nav.shadowColor = .clear
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(lang)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var auth: AuthStore

    var body: some View {
        Group {
            if auth.isRestoring {
                LaunchScreen()
            } else if auth.user != nil {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .tint(Theme.primary)
    }
}

struct LaunchScreen: View {
    var body: some View {
        ZStack {
            Color(hex: 0xF6E7F0).ignoresSafeArea()
            Image("LaunchArt")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}
