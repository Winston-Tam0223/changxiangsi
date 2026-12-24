import SwiftUI
import UIKit

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared
    @StateObject private var router = TabRouter()

    init() {
        // 导航栏实色不透明、无模糊材质：毛玻璃盖在滚动内容上疑似参与
        // 离屏合成导致滑动时卡片/按钮底色丢失，先改实色排除。
        let edgeAppearance = UINavigationBarAppearance()
        edgeAppearance.configureWithOpaqueBackground()
        edgeAppearance.backgroundColor = UIColor(hex: 0xF3E6EF)
        edgeAppearance.shadowColor = .clear

        let standardAppearance = UINavigationBarAppearance()
        standardAppearance.configureWithOpaqueBackground()
        standardAppearance.backgroundColor = UIColor(hex: 0xF3E6EF)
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
