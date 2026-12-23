import SwiftUI

struct HomeView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared

    @State private var tasks: [TaskItem] = []
    @State private var loading = false
    @State private var errorMsg: String?
    @State private var now = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 0) {
                        header
                        content
                        navBox
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 18)
                    .padding(.bottom, 30)
                }
                .refreshable { await load() }
            }
            .navigationBarHidden(true)
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now = $0 }
            .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
                Task { await load() }
            }
            .task { await load() }
        }
    }

    // MARK: 页头
    private var header: some View {
        let displayName = (auth.user?.name?.isEmpty == false)
            ? (auth.user?.name ?? "")
            : (auth.user?.email ?? "")
        return PageHeader(
            logo: true,
            title: L("appTitle"),
            subs: [
                "\(L("currentUser"))\(displayName)",
                "\(L("tzInfo"))\(TimeZone.current.identifier)"
            ]
        )
    }

    // MARK: 任务列表
    @ViewBuilder
    private var content: some View {
        if loading && tasks.isEmpty {
            ProgressView().tint(Theme.primary).padding(.top, 40)
        } else if let errorMsg, tasks.isEmpty {
            VStack(spacing: 12) {
                Text("⚠️ \(errorMsg)")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.danger)
                    .multilineTextAlignment(.center)
                SmallButton(title: L("refresh"), kind: .plain) { Task { await load() } }
            }
            .padding(.top, 40)
        } else if tasks.isEmpty {
            Text(L("noTasks"))
                .font(.system(size: 14))
                .foregroundStyle(Theme.textLo)
                .padding(.top, 40)
        } else {
            VStack(spacing: 16) {
                ForEach(tasks) { t in taskCard(t) }
            }
        }
    }

    private func taskCard(_ t: TaskItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(t.name)
                .font(.system(size: 23, weight: .bold))
                .foregroundStyle(Theme.textHi)

            Text("\(L("targetTime"))：\(BJTime.display(t.targetBeijingTime))")
                .font(.system(size: 13.5))
                .foregroundStyle(Theme.textLo)
                .padding(.top, 7)

            Text(Countdown.text(for: t.targetBeijingTime, now: now))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.primaryHi)
                .shadow(color: Theme.primary.opacity(0.4), radius: 10)
                .padding(.top, 11)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: 24)
    }

    // MARK: 底部导航（与网页 .nav-row 一致）
    @ViewBuilder
    private var navBox: some View {
        if auth.user?.isAdmin == true {
            NavGrid {
                NavLinkPill(title: L("userManage")) { UsersView() }
                NavLinkPill(title: L("adminPanel")) { TaskAdminView() }
                NavLinkPill(title: L("loginLog")) { LoginLogsView() }
                NavPill(title: L("logout"), kind: .danger) { auth.logout() }
            }
        } else {
            NavPill(title: L("logout"), kind: .danger) { auth.logout() }
                .padding(.top, 30)
        }
    }

    private func load() async {
        loading = true
        errorMsg = nil
        defer { loading = false }
        do {
            tasks = try await APIClient.shared.request("/api/tasks")
        } catch let e as APIError {
            errorMsg = e.message
        } catch {
            errorMsg = L("errLoadTasks")
        }
    }
}
