import SwiftUI

/// 全局底部 Tab 路由：允许管理员页保存成功后跳回首页等跨页切换。
final class TabRouter: ObservableObject {
    @Published var selected: Int = 0
    /// 底部「刷新时间」按钮触发的首页刷新计数（变化时首页执行刷新）
    @Published var homeRefreshTick: Int = 0

    func requestHomeRefresh() {
        homeRefreshTick += 1
    }
}
