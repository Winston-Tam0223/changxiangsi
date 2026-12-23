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
            Theme.bg.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("Logo")
                    .resizable()
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                Text(L("appTitle"))
                    .font(.title2.bold())
                    .foregroundStyle(Theme.text)
            }
        }
    }
}
