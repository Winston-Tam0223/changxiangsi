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
    @State private var showSettings = false

    var body: some View {
        ZStack {
            AppBackground()
            GeometryReader { geo in
            ScrollView {
                VStack(spacing: 22) {
                    Spacer(minLength: 24)
                    VStack(spacing: 16) {
                        Image("LoginIcon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 116, height: 116)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .shadow(color: Color.black.opacity(0.22), radius: 18, x: 0, y: 10)
                        VStack(spacing: 7) {
                            Text(L("brand"))
                                .font(.system(size: 27, weight: .heavy))
                                .foregroundStyle(Theme.textHi)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text(L("loginWelcome"))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Theme.textMd)
                            Text(L("loginSub"))
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.muted)
                        }
                    }

                    VStack(spacing: 14) {
                        Field(icon: "envelope", placeholder: L("emailPh"), text: $email, keyboard: .emailAddress)
                        Field(icon: "lock", placeholder: L("pwdPh"), text: $password, secure: true)

                        HStack {
                            Button {
                                remember.toggle()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: remember ? "checkmark.square.fill" : "square")
                                        .foregroundStyle(remember ? Theme.primary : Theme.muted)
                                    Text(L("rememberMe")).font(.system(size: 13))
                                        .foregroundStyle(Theme.muted)
                                }
                            }
                            Spacer()
                            Button(L("forgotPwd")) { showForgot = true }
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.primary)
                        }

                        if let errorMsg {
                            Text(errorMsg)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.danger)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        PrimaryButton(title: loading ? L("loggingIn") : L("loginBtn"),
                                      loading: loading) {
                            dismissKeyboard()
                            Task { await doLogin() }
                        }
                    }
                    .card()

                    // 底部功能信息条（与网页一致，四个方框）
                    HStack(spacing: 6) {
                        infoChip("shield.checkered", L("secureLogin"), L("secureLoginTip"))
                        infoChip("clock.badge.checkmark", L("timePublish"), L("timePublish"))
                        infoChip("cpu", L("smartSystem"), L("smartSystemTip"))
                        infoChip("nosign", L("leakWarn"), L("leakPenalty"))
                    }
                    .padding(.bottom, 0)

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 22)
                .frame(minHeight: geo.size.height)
            }
            }

            if countdown != nil { successOverlay }
        }
        .overlay(alignment: .topTrailing) {
            Button { showSettings = true } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(Theme.textHi)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Theme.glass))
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(Theme.edgeStroke, lineWidth: 1))
                    .shadow(color: Theme.shadowSoft, radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PressScale())
            .padding(.trailing, 16)
            .padding(.top, 8)
        }
        .alert(L("forgotPwd"), isPresented: $showForgot) {
            Button(L("save"), role: .cancel) {}
        } message: {
            Text(lang.current == "en"
                 ? "Please contact an administrator to reset your password."
                 : "请联系管理员在「用户管理」中重置密码。")
        }
        .onAppear {
            if email.isEmpty, let e = auth.savedEmail { email = e }
            if password.isEmpty, let p = auth.savedPassword { password = p }
            remember = auth.remember
            GeoService.prefetch()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(preLogin: true)
        }
    }

    private func infoChip(_ icon: String, _ title: String, _ sub: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 18)).foregroundStyle(Theme.primary)
            Text(title).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.text)
            Text(sub).font(.system(size: 10)).foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center).lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.card)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.edgeStroke, lineWidth: 1))
    }

    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56)).foregroundStyle(Theme.primary)
                Text(String(format: L("loginSuccessWelcome"),
                           auth.pendingUser?.name ?? auth.pendingUser?.email ?? ""))
                    .font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.text)
                Text(L("loginSuccessTip"))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.danger)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                if let c = countdown {
                    Text(String(format: L("enterHomeIn"), c))
                        .font(.system(size: 13)).foregroundStyle(Theme.textLo)
                }
            }
            .padding(.horizontal, 34)
            .padding(.vertical, 30)
            .background(.ultraThinMaterial)
            .background(Theme.glassHi)
            .clipShape(RoundedRectangle(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(Theme.edgeStroke))
            .shadow(color: Theme.shadowLg, radius: 30, x: 0, y: 20)
        }
    }

    /// 点击登录后收起键盘（无论校验是否通过都先收回）
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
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
