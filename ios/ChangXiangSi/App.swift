import SwiftUI
import UIKit

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared
    @StateObject private var router = TabRouter()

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
                .environmentObject(router)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var auth: AuthStore
    @State private var minSplashDone = false

    var body: some View {
        ZStack {
            Group {
                if auth.user != nil {
                    MainTabView()
                } else if auth.isRestoring {
                    RestoringView()
                } else {
                    LoginView()
                }
            }
            .tint(Theme.primary)
            .scrollIndicators(.hidden)

            // 海报固定最短停留 1.5 秒；网络慢导致登录态恢复时，改用轻量加载页承接，不一直挂海报
            if !minSplashDone {
                LaunchScreen()
                    .transition(.opacity)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            minSplashDone = true
        }
        .animation(.easeOut(duration: 0.35), value: minSplashDone)
    }
}

/// 海报结束后、登录态仍在恢复时的轻量加载页
struct RestoringView: View {
    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 14) {
                ProgressView()
                    .tint(Theme.primary)
                    .scaleEffect(1.25)
                Text(L("loading"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textMd)
            }
        }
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
