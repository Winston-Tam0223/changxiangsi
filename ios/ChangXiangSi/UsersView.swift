import SwiftUI
import UIKit

// 文本输入弹层（改名 / 重置密码）
struct TextInputSheet: View {
    let title: String
    let placeholder: String
    let initial: String
    var secure: Bool = false
    let onSubmit: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(title: String, placeholder: String, initial: String, secure: Bool = false,
         onSubmit: @escaping (String) -> Void) {
        self.title = title; self.placeholder = placeholder; self.initial = initial
        self.secure = secure; self.onSubmit = onSubmit
        _text = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 16) {
                    Field(placeholder: placeholder, text: $text, secure: secure)
                    PrimaryButton(title: L("save")) {
                        onSubmit(text); dismiss()
                    }
                    Spacer()
                }
                .padding(16)
            }
            .topFade()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button(L("cancel")) { dismiss() } } }
        }
    }
}

struct UsersView: View {
    @EnvironmentObject var auth: AuthStore
    @ObservedObject var lang = LanguageManager.shared

    @State private var users: [AdminUser] = []
    @State private var tasks: [TaskItem] = []
    @State private var loading = false
    @State private var toast: String?

    // 创建账号
    @State private var newEmail = ""
    @State private var newPwd = ""

    // 弹层
    @State private var renameTarget: AdminUser?
    @State private var resetTarget: AdminUser?
    @State private var visibleTarget: AdminUser?
    @State private var visibleSelection: Set<Int> = []

    // 确认操作
    enum ConfirmKind { case disable, enable, delete }
    @State private var confirm: (kind: ConfirmKind, user: AdminUser)?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    // 账号数量级小，用非懒加载 VStack，避免滑动时 cell 复用导致按钮/卡片背景层丢失
                    VStack(spacing: 16) {
                        Text(L("userManageSub"))
                            .font(.system(size: 12)).foregroundStyle(Theme.sub)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        createCard
                        Text(L("allAccounts")).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if loading && users.isEmpty {
                            ProgressView().tint(Theme.primary).padding(.top, 30)
                        } else {
                            ForEach(users) { u in userCard(u) }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
            .topFade()
            .navigationTitle(L("userManage"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) {
                GlassIconButton(icon: "arrow.clockwise", size: 40) { Task { await reload() } }
            } }
            .task { await reload() }
            .sheet(item: $renameTarget) { u in
                TextInputSheet(title: L("setNameTitle"), placeholder: L("nameInputPh"),
                               initial: u.userMetadata?.name ?? "") { name in
                    Task { await rename(u, name: name) }
                }
            }
            .sheet(item: $resetTarget) { u in
                TextInputSheet(title: L("resetPwd"), placeholder: L("resetPwdPh"), initial: "", secure: true) { pwd in
                    Task { await resetPwd(u, pwd: pwd) }
                }
            }
            .sheet(item: $visibleTarget) { u in
                visibleSheet(u)
            }
            .confirmationDialog(confirmTitle, isPresented: Binding(
                get: { confirm != nil }, set: { if !$0 { confirm = nil } }), titleVisibility: .visible) {
                Button(confirmActionTitle, role: .destructive) {
                    if let c = confirm { Task { await doConfirm(c) } }
                }
                Button(L("cancel"), role: .cancel) {}
            } message: {
                Text(confirmMessage)
            }
            .overlay(alignment: .top) { if let toast { ToastView(message: toast) } }
        }
    }

    // MARK: 创建账号
    private var createCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("newAccountLabel")).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.text)
            Field(placeholder: L("newEmailPh"), text: $newEmail, keyboard: .emailAddress)
            Field(placeholder: L("newPwdPh"), text: $newPwd, secure: true)
            PrimaryButton(title: L("createAccount")) { Task { await create() } }
        }
        .card()
    }

    // MARK: 用户卡片
    private func userCard(_ u: AdminUser) -> some View {
        let isSelf = u.email?.lowercased() == auth.user?.email.lowercased()
        let isAdmin = u.userMetadata?.isAdmin == true
        let disabled = u.userMetadata?.status == "disabled"

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(u.userMetadata?.name?.isEmpty == false ? (u.userMetadata?.name ?? "") : (u.email ?? ""))
                        .font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(u.email ?? "")
                        .font(.system(size: 12)).foregroundStyle(Theme.sub)
                }
                Spacer()
                Badge(text: isAdmin ? L("admin") : L("normal"), color: Theme.info)
                Badge(text: disabled ? L("disabled") : L("enabled"),
                      color: disabled ? Theme.danger : Theme.primary)
            }
            if let created = u.createdAt {
                Text("\(L("createdAt")): \(BJTime.display(created))")
                    .font(.system(size: 11)).foregroundStyle(Theme.faint)
            }

            if isSelf {
                HStack {
                    GhostButton(title: L("setName")) { renameTarget = u }
                    Spacer()
                    Text(L("notOperable")).font(.system(size: 11)).foregroundStyle(Theme.faint)
                }
            } else {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        actionBtn(L("setName")) { renameTarget = u }
                        actionBtn(L("setVisibleTasks")) { openVisible(u) }
                        actionBtn(L("resetPwd")) { resetTarget = u }
                    }
                    HStack(spacing: 8) {
                        actionBtn(disabled ? L("enable") : L("disable")) {
                            confirm = (disabled ? .enable : .disable, u)
                        }
                        actionBtn(L("delUser"), danger: true) { confirm = (.delete, u) }
                        // 占位，保证第二行两个按钮与第一行三列等宽对齐
                        Color.clear
                            .frame(maxWidth: .infinity)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
        .card()
    }

    private func actionBtn(_ title: String, danger: Bool = false, action: @escaping () -> Void) -> some View {
        SolidUIKitButton(
            title: title,
            background: danger ? UIColor(hex: 0xFDE3E1) : UIColor(hex: 0xD2D2D8),
            foreground: danger ? UIColor(hex: 0xE05A52) : UIColor(hex: 0x1C1C22),
            fontSize: 14,
            cornerRadius: 12,
            horizontalPadding: 8,
            verticalPadding: 13,
            fullWidth: true,
            border: danger ? UIColor(hex: 0xF8C9C5) : nil,
            action: action
        )
        .frame(maxWidth: .infinity)
    }

    // MARK: 可见任务弹层
    @ViewBuilder
    private func visibleSheet(_ u: AdminUser) -> some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(L("setVtTitle"))\(u.email ?? "")")
                        .font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(L("vtHint")).font(.system(size: 12)).foregroundStyle(Theme.sub)
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(tasks) { t in
                                Button {
                                    guard let id = t.id else { return }
                                    if visibleSelection.contains(id) { visibleSelection.remove(id) }
                                    else { visibleSelection.insert(id) }
                                } label: {
                                    HStack {
                                        Image(systemName: visibleSelection.contains(t.id ?? -1)
                                              ? "checkmark.square.fill" : "square")
                                            .foregroundStyle(Theme.primary)
                                        Text(t.name).foregroundStyle(Theme.text)
                                        Spacer()
                                    }
                                    .padding(12)
                                    .solidBackground(color: UIColor(hex: 0xF1EFF6), radius: 14, border: UIColor(hex: 0xCFC8E2), borderWidth: 1.5)
                                }
                            }
                        }
                    }
                    PrimaryButton(title: L("save")) {
                        Task { await saveVisible(u) }
                    }
                }
                .padding(16)
            }
            .topFade()
            .navigationTitle(L("setVisibleTasks"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button(L("cancel")) { visibleTarget = nil } } }
        }
        .onAppear {
            visibleSelection = Set((u.userMetadata?.visibleTasks ?? []).compactMap { Int($0) })
        }
    }

    // MARK: 数据操作
    private func reload() async {
        loading = true; defer { loading = false }
        do {
            async let us: [AdminUser] = APIClient.shared.request("/api/all-users")
            async let ts: [TaskItem] = APIClient.shared.request("/api/tasks")
            users = try await us
            tasks = try await ts
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func create() async {
        guard !newEmail.trimmingCharacters(in: .whitespaces).isEmpty, newPwd.count >= 6 else {
            show(newPwd.count < 6 ? L("newPwdPh") : L("emailPwdRequired")); return
        }
        struct Body: Encodable { let email: String; let password: String }
        do {
            try await APIClient.shared.request("/api/create-user", method: "POST",
                                               body: Body(email: newEmail.trimmingCharacters(in: .whitespaces),
                                                          password: newPwd)) as OkResponse
            show(L("createOk"))
            newEmail = ""; newPwd = ""
            await reload()
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func rename(_ u: AdminUser, name: String) async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { show(L("nameRequired")); return }
        struct Body: Encodable { let userId: String; let name: String }
        do {
            try await APIClient.shared.send("/api/set-user-name", method: "POST",
                                            body: Body(userId: u.id, name: name))
            show(L("nameSaved")); await reload()
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func resetPwd(_ u: AdminUser, pwd: String) async {
        guard pwd.count >= 6 else { show(L("newPwdPh")); return }
        struct Body: Encodable { let userId: String; let newPwd: String }
        do {
            try await APIClient.shared.send("/api/reset-pwd", method: "POST",
                                            body: Body(userId: u.id, newPwd: pwd))
            show(L("resetOk"))
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func saveVisible(_ u: AdminUser) async {
        struct Body: Encodable { let userId: String; let taskIds: [Int] }
        do {
            try await APIClient.shared.send("/api/set-user-tasks", method: "POST",
                                            body: Body(userId: u.id, taskIds: Array(visibleSelection)))
            show(L("vtSaved")); visibleTarget = nil; await reload()
        } catch let e as APIError { show(e.message) }
        catch { show(L("errConn")) }
    }

    private func doConfirm(_ c: (kind: ConfirmKind, user: AdminUser)) async {
        switch c.kind {
        case .disable, .enable:
            let status = c.kind == .disable ? "disabled" : "active"
            struct Body: Encodable { let userId: String; let status: String }
            do {
                try await APIClient.shared.request("/api/set-user-status", method: "POST",
                                                   body: Body(userId: c.user.id, status: status)) as OkResponse
                show(c.kind == .disable ? L("disabledOk") : L("enabledOk"))
                await reload()
            } catch let e as APIError { show(e.message) }
            catch { show(L("errConn")) }
        case .delete:
            do {
                try await APIClient.shared.send("/api/user/\(c.user.id)", method: "DELETE")
                show(L("userDeleted")); await reload()
            } catch let e as APIError { show(e.message) }
            catch { show(L("errConn")) }
        }
    }

    private var confirmTitle: String {
        guard let c = confirm else { return "" }
        switch c.kind {
        case .disable: return L("confirmDisable")
        case .enable: return L("confirmEnable")
        case .delete: return L("confirmDelUser")
        }
    }
    private var confirmMessage: String { confirm?.user.email ?? "" }
    private var confirmActionTitle: String {
        guard let c = confirm else { return L("delete") }
        switch c.kind {
        case .disable: return L("disable")
        case .enable: return L("enable")
        case .delete: return L("delete")
        }
    }

    private func openVisible(_ u: AdminUser) { visibleTarget = u }

    private func show(_ m: String) {
        toast = m
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { if toast == m { toast = nil } }
    }
}
