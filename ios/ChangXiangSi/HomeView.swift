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
                    VStack(spacing: 16) {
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
                    .padding(16)
                }
                .refreshable { await load() }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape").foregroundStyle(Theme.primary)
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now = $0 }
            .task { await load() }
        }
    }

    private var header: some View {
        let displayName = (auth.user?.name?.isEmpty == false) ? (auth.user?.name ?? "") : (auth.user?.email ?? "")
        return VStack(alignment: .leading, spacing: 6) {
            Text(String(format: L("loginSuccessWelcome"), displayName))
                .font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.text)
            Text("\(L("currentUser"))\(auth.user?.email ?? "")")
                .font(.system(size: 12)).foregroundStyle(Theme.sub)
            Text("\(L("tzInfo"))\(TimeZone.current.identifier)")
                .font(.system(size: 12)).foregroundStyle(Theme.faint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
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
