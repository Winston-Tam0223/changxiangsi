import SwiftUI

@main
struct ChangXiangSiApp: App {
    @StateObject private var auth = AuthStore.shared
    @StateObject private var lang = LanguageManager.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(lang)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var auth: AuthStore

    var body: some View {
        ZStack {
            Group {
                if auth.isRestoring {
                    LaunchScreen()
                } else if auth.user != nil {
                    HomeView()
                } else {
                    LoginView()
                }
            }

            // 全局语言切换球（对齐网页右上角）
            VStack {
                HStack {
                    Spacer()
                    LanguageFab()
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                Spacer()
            }
        }
        .tint(Theme.primary)
    }
}

struct LaunchScreen: View {
    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 16) {
                Image("Logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Theme.primary.opacity(0.35), radius: 22)
                    .floatY()
                Text(L("appTitle"))
                    .font(.system(size: 24, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.textHi)
            }
        }
    }
}
