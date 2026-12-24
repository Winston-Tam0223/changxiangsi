import SwiftUI

struct HomeView: View {
    @EnvironmentObject var auth: AuthStore
    @EnvironmentObject var router: TabRouter
    @ObservedObject var lang = LanguageManager.shared

    @State private var tasks: [TaskItem] = []
    @State private var loading = false
    /// 进行中的加载任务：下拉/底部按钮/切 Tab 同时触发时合并为同一个请求，避免并发超时
    @State private var loadTask: Task<Bool, Never>?
    @State private var errorMsg: String?
    @State private var now = Date()
    @State private var showSettings = false
    @State private var toast: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    LazyVStack(spacing: 16) {
                        header
                        if loading && tasks.isEmpty {
                            ProgressView().tint(Theme.primary).padding(.top, 40)
                        } else if let errorMsg, tasks.isEmpty {
                            VStack(spacing: 10) {
                                Text(errorMsg).foregroundStyle(Theme.danger).font(.system(size: 13))
                                GhostButton(title: L("refresh")) { Task { await load() } }
                            }.padding(.top, 40)
                        } else if tasks.isEmpty {
                            Text(L("noTasks")).foregroundStyle(Theme.muted).padding(.top, 50)
                        } else {
                            ForEach(tasks) { t in taskCard(t) }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 104)
                }
                .refreshable { await manualRefresh() }
            }
            .navigationBarHidden(true)
            .overlay(alignment: .top) {
                if let toast {
                    ToastView(message: toast)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now = $0 }
            .task { await load() }
            .onChange(of: router.selected) { newTab in
                // 从管理员页保存成功切回首页时自动刷新
                if newTab == 0 { Task { await load() } }
            }
            .onChange(of: router.homeRefreshTick) { _ in
                Task { await manualRefresh() }
            }
        }
    }

    private var header: some View {
        let displayName = (auth.user?.name?.isEmpty == false) ? (auth.user?.name ?? "") : (auth.user?.email ?? "")
        let email = auth.user?.email ?? ""
        let isAdmin = auth.user?.isAdmin == true
        // 仅盟主本人显示「欢迎盟主」；其他成员显示其设置的名称，未设置名称时显示通用欢迎语
        let trimmedName = auth.user?.name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasName = trimmedName?.isEmpty == false
        let isLeader = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "1757349561@qq.com"
        let welcomeText: String = {
            if isLeader { return L("welcomeLeader") }
            if hasName, let n = trimmedName { return String(format: L("welcomeUser"), n) }
            return L("welcomeBack")
        }()
        // 管理员头像固定显示 Admin，普通用户显示 Other
        let avatarText = isAdmin ? "Admin" : "Other"
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(welcomeText)
                        .font(.system(size: 27, weight: .bold))
                        .foregroundStyle(Theme.textHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("\(L("currentUser"))\(email)")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMd)
                    Text("\(L("tzInfo"))\(TimeZone.current.identifier)")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textLo)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(Theme.textHi)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(Theme.glass))
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(Theme.edgeStroke, lineWidth: 1))
                        .shadow(color: Theme.shadowSoft, radius: 10, x: 0, y: 5)
                }
                .buttonStyle(PressScale())
            }

            // 头像资料卡
            HStack(spacing: 14) {
                Text(avatarText)
                    .font(.system(size: avatarText.count > 1 ? 11 : 23, weight: .bold))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                    .background(
                        Circle()
                            .fill(LinearGradient(colors: [Theme.brandHi, Theme.brand],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .shadow(color: Theme.brand.opacity(0.35), radius: 14, x: 0, y: 8)

                VStack(alignment: .leading, spacing: 6) {
                    Text(displayName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Theme.textHi)
                    HStack(spacing: 8) {
                        Text(email)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.textMd)
                            .lineLimit(1)
                        if isAdmin {
                            Badge(text: L("admin"), kind: .admin)
                        } else {
                            Badge(text: L("member"), kind: .member)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .card()
        }
    }

    private func taskCard(_ t: TaskItem) -> some View {
        let started: Bool = {
            guard let iso = t.targetBeijingTime,
                  let d = BJTime.date(from: iso) else { return false }
            return d <= now
        }()
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(t.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
                if started {
                    Badge(text: L("started"), color: Theme.warn)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("\(L("targetTime"))\(BJTime.display(t.targetBeijingTime))")
                    .font(.system(size: 12)).foregroundStyle(Theme.sub)
                if !started {
                    Text(Countdown.text(for: t.targetBeijingTime, now: now))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.primary)
                }
            }
        }
        .card()
    }

    @discardableResult
    private func load() async -> Bool {
        // 已有请求在飞：直接等同一个结果，避免下拉与首屏/切 Tab 并发打慢服务器
        if let running = loadTask {
            return await running.value
        }
        let task = Task<Bool, Never> {
            loading = true
            errorMsg = nil
            defer {
                loading = false
                loadTask = nil
            }
            do {
                tasks = try await APIClient.shared.request("/api/tasks")
                return true
            } catch is CancellationError {
                return false
            } catch let e as APIError {
                errorMsg = e.message
                return false
            } catch {
                errorMsg = L("errLoadTasks")
                return false
            }
        }
        loadTask = task
        return await task.value
    }

    /// 下拉刷新 / 底部「刷新时间」：成功或失败都给出顶部提示
    private func manualRefresh() async {
        let ok = await load()
        if ok {
            showToast(L("refreshSuccess"))
        } else {
            let msg = (errorMsg?.isEmpty == false) ? errorMsg! : L("refreshFail")
            showToast(msg)
        }
    }

    private func showToast(_ m: String) {
        withAnimation(.easeInOut(duration: 0.25)) { toast = m }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if toast == m {
                withAnimation(.easeInOut(duration: 0.25)) { toast = nil }
            }
        }
    }
}
