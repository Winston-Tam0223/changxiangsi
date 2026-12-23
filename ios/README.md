# 长相思联盟 · 原生 iOS（SwiftUI）

真正的原生 iOS App，**不使用 WebView / 网页套壳**。通过 URLSession 直连现有 Express + Supabase 后端，不另建数据库，与网站数据双向同步。

## 功能

- 邮箱登录、记住我、token 自动刷新、登录成功倒计时欢迎页
- 首页任务实时倒计时（按北京时间存储，按设备本地时区显示）
- 管理员：任务增删改（北京时间选择器）、用户管理（创建/改名/可见任务/重置密码/启停/删除）、登录日志（地区中文化、筛选、CSV 导出、单删/按邮箱清空）
- 简体 / 繁体 / English 三语，深绿 + 薄荷绿主题，适配 iPhone
- 服务器地址可在「设置」中修改（默认 Render 备用站）

## 技术

- iOS 16+，Swift 5.9，零第三方依赖（无 CocoaPods / SPM 依赖）
- XcodeGen 生成工程：`ios/project.yml`
- Bundle ID：`dev.rain3853.ursa3746`（与现有 Ad Hoc 描述文件 `profile.mobileprovision` 匹配；如需独立 App ID 可改回 `com.changxiangsi.matchtime` 并重建描述文件）
- 网络：`APIClient`（Bearer 鉴权 + 401 refresh 重试一次）
- 持久化：`UserDefaults`（token / refresh / 记住的账号）

## 本地构建（需 macOS + Xcode）

一键脚本（自动装 XcodeGen、生成工程、无签名编译并打包 IPA）：

```bash
cd ios
chmod +x build-ipa.sh
./build-ipa.sh
```

产物为 `ios/ChangXiangSi-unsigned.ipa`，用「全能签」等工具签名后安装。

手动步骤：

```bash
cd ios
brew install xcodegen
xcodegen generate
open ChangXiangSi.xcodeproj
```

命令行无签名编译：

```bash
xcodebuild -project ChangXiangSi.xcodeproj -scheme ChangXiangSi \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
```

产物在 `build/Build/Products/Release-iphoneos/ChangXiangSi.app`，放入 `Payload/` 后压缩为 `.ipa`。

## CI

推送到 `ios-native` 分支（或手动触发）会运行
`.github/workflows/build-ios-native.yml`，在 `macos-15-intel` 上生成未签名 IPA 并上传为 artifact。
可用「全能签」等工具用自己的证书重签后安装。

## 后端接口

沿用现有 `server.js`，未改动后端：`/api/login`、`/api/refresh`、`/api/user`、
`/api/tasks`、`/api/task`、`/api/task/:id`、`/api/all-users`、`/api/create-user`、
`/api/set-user-*`、`/api/reset-pwd`、`/api/user/:uid`、`/api/login-logs`。
