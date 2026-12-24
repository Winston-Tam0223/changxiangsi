import SwiftUI

/// 全局底部 Tab 路由：允许管理员页保存成功后跳回首页等跨页切换。
final class TabRouter: ObservableObject {
    @Published var selected: Int = 0
}
