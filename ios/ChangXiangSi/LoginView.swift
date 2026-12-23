import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared

    @State private var email = ""
    @State private var password = ""
    @State private var remember = false
    @State private var loading = false
    @State private var errorMsg: String?
    @State private var countdown: Int?
    @State private var showForgot = false
    @State private var entryAlert: String?

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 14) {
                    logoBlock
                    loginCard
                    entriesRow
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
        }
        .overlay {
            if countdown != nil { successOverlay }
        }
        .alert(L("forgotPwd"), isPresented: $showForgot) {
            Button(L("save"), role: .cancel) {}
        } message: {
            Text(lang.current == "en"
                 ? "Please contact an administrator to reset your password."
                 : "请联系管理员在「用户管理」中重置密码。")
        }
        .alert("", isPresented: Binding(
            get: { entryAlert != nil },
            set: { if !$0 { entryAlert = nil } }
        )) {
            Button(L("save"), role: .cancel) {}
        } message: {
            Text(entryAlert ?? "")
        }
        .onAppear {
            if email.isEmpty, let e = auth.savedEmail { email = e }
            if password.isEmpty, let p = auth.savedPassword { password = p }
            remember = auth.remember
        }
    }

    // MARK: 品牌区
    private var logoBlock: some View {
        VStack(spacing: 0) {
            Image("Logo")
                .resizable()
                .scaledToFill()
                .frame(width: 84, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .black.opacity(0.42), radius: 18, x: 0, y: 14)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: 0x34C17E).opacity(0.07), lineWidth: 6)
                )
                .floatY()
                .padding(.bottom, 12)

            Text(L("brand"))
                .font(.system(size: 28, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(Theme.textHi)

            Text(L("welcomeBack"))
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textMd)
                .padding(.top, 8)

            Text(L("loginSub"))
                .font(.system(size: 15))
                .foregroundStyle(Theme.textLo)
                .padding(.top, 5)
        }
        .padding(.bottom, 14)
    }

    // MARK: 登录卡片
    private var loginCard: some View {
        VStack(spacing: 0) {
            Text(errorMsg ?? " ")
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.danger)
                .multilineTextAlignment(.center)
                .frame(minHeight: 15)
                .padding(.bottom, 8)

            VStack(spacing: 10) {
                Field(title: L("email"), placeholder: L("emailPh"),
                       text: $email, keyboard: .emailAddress)
                Field(title: L("password"), placeholder: L("pwdPh"),
                       text: $password, secure: true)

                HStack {
                    Button {
                        remember.toggle()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: remember ? "checkmark.square.fill" : "square")
                                .font(.system(size: 17))
                                .foregroundStyle(remember ? Theme.primary : Theme.textLo)
                            Text(L("rememberMe"))
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.textMd)
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        showForgot = true
                    } label: {
                        Text(L("forgotPwd"))
                            .font(.system(size: 13.5))
                            .foregroundStyle(Theme.textMd)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 2)

                PrimaryButton(title: loading ? L("loggingIn") : L("loginBtn"),
                              loading: loading) {
                    Task { await doLogin() }
                }
                .padding(.top, 4)
            }
        }
        .glassCard(padding: 20, radius: Theme.loginRadius)
    }

    // MARK: 底部四入口（金色圆形）
    private var entriesRow: some View {
        HStack(alignment: .top, spacing: 0) {
            entry(icon: "🔐", title: L("secureLogin")) { entryAlert = L("secureLogin") }
            entry(icon: "⚡", title: L("timePublish")) { entryAlert = L("timePublish") }
            entry(icon: "⭐", title: L("smartSystem")) { entryAlert = L("smartSystem") }
            entry(icon: "🚫", title: L("leakWarn")) { entryAlert = L("leakWarn") }
        }
        .padding(.top, 4)
    }

    private func entry(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Text(icon)
                    .font(.system(size: 19))
                    .frame(width: 42, height: 42)
                    .background(
                        LinearGradient(colors: [
                            Color(hex: 0xF5C04A).opacity(0.22),
                            Color(hex: 0xF5C04A).opacity(0.05)
                        ], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color(hex: 0xF5C04A).opacity(0.30), lineWidth: 1))
                    .shadow(color: .black.opacity(0.34), radius: 8, x: 0, y: 4)
                Text(title)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.textMd)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressScale())
    }

    // MARK: 登录成功欢迎弹窗
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.62)
                .background(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("👋")
                    .font(.system(size: 56))
                    .padding(.bottom, 10)

                Text(String(format: L("loginSuccessWelcome"),
                           auth.pendingUser?.name ?? auth.pendingUser?.email ?? ""))
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(Theme.textHi)

                Text(L("loginSuccessTip"))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.danger)
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)

                if let c = countdown {
                    Text(String(format: L("enterHomeIn"), c))
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.textHi)
                        .padding(.top, 16)
                }
            }
            .padding(.horizontal, 46)
            .padding(.vertical, 38)
            .background(Theme.glassHi)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(Theme.accentLine, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 26))
            .shadow(color: Theme.shadowLg, radius: 30, x: 0, y: 20)
            .padding(.horizontal, 20)
        }
    }

    private func doLogin() async {
        errorMsg = nil
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty,
              !password.isEmpty else {
            errorMsg = L("emailPwdRequired"); return
        }
        loading = true
        defer { loading = false }
        do {
            try await auth.login(email: email.trimmingCharacters(in: .whitespaces),
                                 password: password, remember: remember)
            countdown = 3
            for i in stride(from: 3, through: 1, by: -1) {
                countdown = i
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            countdown = nil
            auth.confirmEnter()
        } catch let e as APIError {
            if e.status == 403 { errorMsg = L("errDisabled") }
            else if e.status == 401 { errorMsg = L("errBadCred") }
            else if e.status == nil { errorMsg = L("errConn") }
            else { errorMsg = e.message }
        } catch {
            errorMsg = L("loginFailed")
        }
    }
}
