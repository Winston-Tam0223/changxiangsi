import SwiftUI

struct HomeView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared

    @State private var tasks: [TaskItem] = []
    @State private var loading = false
    @State private var errorMsg: String?
    @State private var now = Date()
    @State private var showSettings = false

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
                .refreshable { await load() }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) { SettingsView() }
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now = $0 }
            .task { await load() }
        }
    }

    private var header: some View {
        let displayName = (auth.user?.name?.isEmpty == false) ? (auth.user?.name ?? "") : (auth.user?.email ?? "")
        let email = auth.user?.email ?? ""
        let isAdmin = auth.user?.isAdmin == true
        // 管理员头像固定显示 Admin；普通用户优先取英文名首字母，中文名则回退到邮箱首字母
        let avatarText: String = {
            if isAdmin { return "Admin" }
            if let latin = displayName.first(where: { $0.isASCII && $0.isLetter }) {
                return String(latin).uppercased()
            }
            return String(email.prefix(1)).uppercased()
        }()
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L("welcomeLeader"))
                        .font(.system(size: 27, weight: .bold))
                        .foregroundStyle(Theme.textHi)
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
                        if auth.user?.isAdmin == true {
                            Badge(text: L("admin"), kind: .admin)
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
