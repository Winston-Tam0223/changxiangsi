import SwiftUI

struct TaskDraft: Identifiable, Equatable {
    // 身份必须稳定：已保存任务用服务端 id，load() 后不重建整卡；
    // 只有新建未保存的草稿才生成一次性 id。
    let id: String
    var serverId: Int?
    var name: String
    var date: Date

    init(serverId: Int?, name: String, date: Date) {
        self.id = serverId.map { "task-\($0)" } ?? "new-\(UUID().uuidString)"
        self.serverId = serverId
        self.name = name
        self.date = date
    }
}

struct TaskAdminView: View {
    @EnvironmentObject var router: TabRouter
    @ObservedObject var lang = LanguageManager.shared
    @State private var drafts: [TaskDraft] = []
    @State private var loading = false
    @State private var savingAll = false
    @State private var errorMsg: String?
    @State private var toast: String?
    @State private var pendingDelete: TaskDraft?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        Text(L("adminSub"))
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                            .frame(maxWidth: .infinity, alignment: .leading)


                        if loading && drafts.isEmpty {
                            ProgressView().tint(Theme.primary).padding(.top, 40)
                        } else {
                            ForEach(drafts) { d in
                                draftCard(d)
                            }
                            Button {
                                drafts.append(TaskDraft(serverId: nil, name: "", date: Date()))
                            } label: {
                                Label(L("addTask"), systemImage: "plus.circle.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Theme.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .solidBackground(color: UIColor(hex: 0xE8E6F2), radius: 14, border: UIColor(hex: 0xCFC8E2), borderWidth: 1.5)
                            }

                            PrimaryButton(title: L("saveAll"), loading: savingAll) {
                                Task { await saveAll() }
                            }
                            .padding(.top, 2)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
            .topFade()
            .navigationTitle(L("adminPanel"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GlassIconButton(icon: "arrow.clockwise", size: 40) { Task { await load() } }
                }
            }
            .task { await load() }
            .alert(L("confirmDelTask"), isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } })) {
                Button(L("cancel"), role: .cancel) {}
                Button(L("delete"), role: .destructive) {
                    if let d = pendingDelete { Task { await remove(d) } }
                }
            }
            .overlay(alignment: .top) {
                if let toast { ToastView(message: toast) }
            }
        }
    }

    private func draftCard(_ d: TaskDraft) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Field(title: L("taskNameLabel"), placeholder: L("taskNameLabel"),
                  text: binding(for: d.id, keyPath: \.name, fallback: ""))

            VStack(alignment: .leading, spacing: 6) {
                Text(L("targetBjTime")).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.sub)
                HStack {
                    DatePicker("", selection: binding(for: d.id, keyPath: \.date, fallback: Date()),
                               displayedComponents: [.date, .hourAndMinute])
                        .environment(\.timeZone, BJTime.zone)
                        .labelsHidden()
                    Spacer()
                    Text(BJTime.isoBeijing(from: d.date).prefix(16).replacingOccurrences(of: "T", with: " "))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Theme.primary)
                }
            }

            HStack {
                GhostButton(title: L("saveThisTask")) { Task { await save(d) } }
                Spacer()
                GhostButton(title: L("delete"), danger: true) { pendingDelete = d }
            }
        }
        .card()
    }

    // 按 id 取可写绑定
    private func binding<V>(for id: String, keyPath: WritableKeyPath<TaskDraft, V>, fallback: V) -> Binding<V> {
        Binding(
            get: { drafts.first(where: { $0.id == id })?[keyPath: keyPath] ?? fallback },
            set: { newValue in
                if let i = drafts.firstIndex(where: { $0.id == id }) {
                    drafts[i][keyPath: keyPath] = newValue
                }
            })
    }

    private func load() async {
        loading = true; errorMsg = nil
        defer { loading = false }
        do {
            let rows: [TaskItem] = try await APIClient.shared.request("/api/tasks")
            drafts = rows.map {
                TaskDraft(serverId: $0.id, name: $0.name, date: BJTime.beijingDate(from: $0.targetBeijingTime))
            }
        } catch let e as APIError { errorMsg = e.message }
        catch { errorMsg = L("errLoadTasks") }
    }

    private func save(_ d: TaskDraft) async {
        guard !d.name.trimmingCharacters(in: .whitespaces).isEmpty else {
            show(L("nameTimeRequired")); return
        }
        let iso = BJTime.isoBeijing(from: d.date)
        do {
            let body = TaskPayload(id: d.serverId, name: d.name.trimmingCharacters(in: .whitespaces),
                                   targetBeijingTime: iso)
            try await APIClient.shared.send("/api/task", method: "POST", body: body)
            show(L("savedOk"))
            // 保存成功后自动跳回首页并刷新；后台同步管理员列表
            router.selected = 0
            Task { await load() }
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    // 保存全部修改（与网页端一致：整组提交到 /api/tasks）
    private func saveAll() async {
        guard !savingAll else { return }
        let trimmed = drafts.map { $0.name.trimmingCharacters(in: .whitespaces) }
        guard trimmed.allSatisfy({ !$0.isEmpty }) else {
            show(L("nameTimeRequired")); return
        }
        let payload = drafts.map {
            TaskPayload(
                id: $0.serverId,
                name: $0.name.trimmingCharacters(in: .whitespaces),
                targetBeijingTime: BJTime.isoBeijing(from: $0.date)
            )
        }
        savingAll = true
        defer { savingAll = false }
        do {
            try await APIClient.shared.send("/api/tasks", method: "POST", body: payload)
            show(L("savedOk"))
            // 全部保存成功后自动跳回首页并刷新；后台同步管理员列表
            router.selected = 0
            Task { await load() }
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func remove(_ d: TaskDraft) async {
        if let sid = d.serverId {
            do {
                try await APIClient.shared.send("/api/task/\(sid)", method: "DELETE")
            } catch let e as APIError { show(e.message); return }
            catch { show(L("errConn")); return }
        }
        drafts.removeAll { $0.id == d.id }
        show(L("deleted"))
        await load()
    }

    private func show(_ m: String) {
        toast = m
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if toast == m { toast = nil }
        }
    }
}
