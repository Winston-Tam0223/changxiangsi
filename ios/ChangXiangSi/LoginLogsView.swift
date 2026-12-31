import SwiftUI

struct LoginLogsView: View {
    @ObservedObject var lang = LanguageManager.shared
    @State private var logs: [LoginLog] = []
    @State private var loading = false
    @State private var errorMsg: String?
    @State private var filterEmail = ""
    @State private var toast: String?

    @State private var pendingDelete: LoginLog?
    @State private var pendingDeleteEmail: String?

    @State private var csvURL: URL?

    private var emails: [String] {
        Array(Set(logs.compactMap { $0.email }.filter { !$0.isEmpty })).sorted()
    }
    private var filtered: [LoginLog] {
        filterEmail.isEmpty ? logs : logs.filter { $0.email == filterEmail }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        // 筛选 + 操作（随内容一起滚动，避免顶部硬裁切）
                        VStack(spacing: 10) {
                            Picker(L("allUsers"), selection: $filterEmail) {
                                Text(L("allUsers")).tag("")
                                ForEach(emails, id: \.self) { e in Text(e).tag(e) }
                            }
                            .pickerStyle(.menu)
                            .tint(Theme.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                            HStack {
                                if !filterEmail.isEmpty {
                                    GhostButton(title: L("deleteUserLogs"), danger: true) {
                                        pendingDeleteEmail = filterEmail
                                    }
                                }
                                Spacer()
                                if let url = csvURL {
                                    ShareLink(item: url) {
                                        Label(L("exportCsv"), systemImage: "square.and.arrow.up")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundStyle(Theme.primary)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)

                        if loading && logs.isEmpty {
                            Spacer(minLength: 60)
                            ProgressView().tint(Theme.primary)
                            Spacer(minLength: 60)
                        } else if let errorMsg, logs.isEmpty {
                            Spacer(minLength: 60)
                            VStack(spacing: 10) {
                                Text(errorMsg).foregroundStyle(Theme.danger).font(.system(size: 13))
                                GhostButton(title: L("refresh")) { Task { await load() } }
                            }
                            Spacer(minLength: 60)
                        } else if filtered.isEmpty {
                            Spacer(minLength: 60)
                            Text(L("noLogs")).foregroundStyle(Theme.muted)
                            Spacer(minLength: 60)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(filtered) { r in logCard(r) }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
            .topFade()
            .navigationTitle(L("loginLogTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) {
                GlassIconButton(icon: "arrow.clockwise", size: 40) { Task { await load() } }
            } }
            .task { await load() }
            .onChange(of: filterEmail) { _ in buildCSV() }
            .onChange(of: logs) { _ in buildCSV() }
            .alert(L("confirmDeleteLog"), isPresented: Binding(
                get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })) {
                Button(L("cancel"), role: .cancel) {}
                Button(L("delete"), role: .destructive) {
                    if let r = pendingDelete { Task { await deleteOne(r) } }
                }
            }
            .confirmationDialog(
                String(format: L("confirmDeleteUserLogs"), pendingDeleteEmail ?? ""),
                isPresented: Binding(get: { pendingDeleteEmail != nil },
                                      set: { if !$0 { pendingDeleteEmail = nil } })) {
                Button(L("delete"), role: .destructive) {
                    if let e = pendingDeleteEmail { Task { await deleteAll(e) } }
                }
                Button(L("cancel"), role: .cancel) {}
            }
            .overlay(alignment: .top) { if let toast { ToastView(message: toast) } }
        }
    }

    private func logCard(_ r: LoginLog) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(r.email ?? "-").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                Spacer()
                Badge(text: r.status == "success" ? L("loginSuccess") : L("loginFailed"),
                      color: r.status == "success" ? Theme.primary : Theme.danger)
            }
            line(L("logPwd"), r.inputPwd ?? "-")
            line(L("logIp"), r.ip ?? "-")
            line(L("logArea"), AreaMapper.translate(r.area))
            line(L("logTime"), BJTime.display(r.createdAt))
            HStack {
                Spacer()
                GhostButton(title: L("delete"), danger: true) { pendingDelete = r }
            }
        }
        .card()
    }

    private func line(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top) {
            Text(k + ":").font(.system(size: 12)).foregroundStyle(Theme.faint)
            Text(v).font(.system(size: 12)).foregroundStyle(Theme.sub)
            Spacer()
        }
    }

    // MARK: 数据
    private func load() async {
        loading = true; defer { loading = false }
        do {
            logs = try await APIClient.shared.request("/api/login-logs")
            buildCSV()
        } catch let e as APIError { errorMsg = e.message }
        catch { errorMsg = L("errConn") }
    }

    private func deleteOne(_ r: LoginLog) async {
        do {
            try await APIClient.shared.send("/api/login-logs/\(r.id)", method: "DELETE")
            logs.removeAll { $0.id == r.id }
            show(L("deleted"))
        } catch let e as APIError { show(e.message) }
    catch { show(L("errConn")) }
    }

    private func deleteAll(_ email: String) async {
        do {
            try await APIClient.shared.request(
                "/api/login-logs", method: "DELETE", query: ["email": email]) as OkResponse
            logs.removeAll { $0.email == email }
            filterEmail = ""
            show(L("deleteUserLogsDone"))
        } catch let e as APIError { show(e.message) }
    catch { show(L("errConn")) }
    }

    // MARK: CSV（带 BOM，Excel 中文不乱码）
    private func buildCSV() {
        let list = filtered
        guard !list.isEmpty else { csvURL = nil; return }
        let head = [L("logAccount"), L("logPwd"), L("logIp"), L("logArea"), L("logResult"), L("logTime")]
        let rows = list.map { r -> String in
            [r.email ?? "", r.inputPwd ?? "", r.ip ?? "", AreaMapper.translate(r.area),
             r.status == "success" ? L("loginSuccess") : L("loginFailed"),
             BJTime.display(r.createdAt)].map(csvEscape).joined(separator: ",")
        }
        let csv = "\u{FEFF}" + ([head.map(csvEscape).joined(separator: ",")] + rows).joined(separator: "\r\n")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("login_logs_\(Int(Date().timeIntervalSince1970)).csv")
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            csvURL = url
        } catch { csvURL = nil }
    }

    private func csvEscape(_ s: String) -> String {
        if s.contains(",") || s.contains("\"") || s.contains("\n") {
            return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return s
    }

    private func show(_ m: String) {
        toast = m
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { if toast == m { toast = nil } }
    }
}
