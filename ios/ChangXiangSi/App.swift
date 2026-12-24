import SwiftUI
import UIKit

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared

    init() {
        // 顶部静止时导航透明、与 pastel 背景融合；滚动后出现暖白毛玻璃，
        // 避免卡片钻到标题/状态栏下重合，同时不显示底部分割线。
        let edgeAppearance = UINavigationBarAppearance()
        edgeAppearance.configureWithTransparentBackground()
        edgeAppearance.shadowColor = .clear

        let standardAppearance = UINavigationBarAppearance()
        standardAppearance.configureWithDefaultBackground()
        standardAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        standardAppearance.backgroundColor = UIColor(red: 1.0, green: 0.965, blue: 0.975, alpha: 0.72)
        standardAppearance.shadowColor = .clear

        let navBar = UINavigationBar.appearance()
        navBar.standardAppearance = standardAppearance
        navBar.scrollEdgeAppearance = edgeAppearance
        navBar.compactAppearance = standardAppearance

        // 隐藏列表右侧滚动条
        UIScrollView.appearance().showsVerticalScrollIndicator = false
        UIScrollView.appearance().showsHorizontalScrollIndicator = false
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
    @StateObject private var fpsMonitor = FPSMonitor()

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
        .scrollIndicators(.hidden)
        .overlay(alignment: .bottomTrailing) {
            FPSBadge(fps: fpsMonitor.fps)
                .padding(.trailing, 14)
                .padding(.bottom, 108)
        }
        .onAppear { fpsMonitor.start() }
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
