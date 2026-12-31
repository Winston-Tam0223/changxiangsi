import SwiftUI
import UIKit

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared
    @StateObject private var router = TabRouter()

    init() {
        // 导航栏无模糊材质：毛玻璃盖在滚动内容上疑似参与离屏合成导致
        // 滑动时卡片/按钮底色丢失。背景用静态预渲染渐变图（只画一次）：
        // 顶部浅粉渐变到页面背景顶部的粉色，底部与背景自然衔接，
        // 不再是实色横带硬切；所有带导航栏的页面一致生效。
        let navGradient = Self.navBarGradientImage()
        let edgeAppearance = UINavigationBarAppearance()
        edgeAppearance.configureWithOpaqueBackground()
        edgeAppearance.backgroundImage = navGradient
        edgeAppearance.backgroundColor = UIColor(hex: 0xF3E6EF)
        edgeAppearance.shadowColor = .clear

        let standardAppearance = UINavigationBarAppearance()
        standardAppearance.configureWithOpaqueBackground()
        standardAppearance.backgroundImage = navGradient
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

    /// 导航栏静态渐变图：浅粉 → 页面背景顶部粉色（与 BackgroundArt 顶部同色）
    private static func navBarGradientImage() -> UIImage {
        let size = CGSize(width: 4, height: 160)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let colors = [
                UIColor(hex: 0xF3E6EF).cgColor,
                UIColor(red: 0.969, green: 0.863, blue: 0.922, alpha: 1).cgColor
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                         colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(
                    gradient, start: .zero,
                    end: CGPoint(x: 0, y: size.height), options: [])
            }
        }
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
