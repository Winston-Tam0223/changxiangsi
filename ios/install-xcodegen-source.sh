#!/bin/bash
# 不依赖 Homebrew：用 Xcode 自带 Swift 从源码编译安装 XcodeGen 到 ~/.local/bin。
# 适用 Intel 黑苹果 / Homebrew 不可用的环境。
set -euo pipefail

TAG="${1:-2.44.0}"
echo "==> 检查 swift"
command -v swift >/dev/null || { echo "未找到 swift，请先安装 Xcode（含命令行工具）。"; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

echo "==> 克隆 XcodeGen $TAG（浅克隆）"
git clone --depth 1 --branch "$TAG" https://github.com/yonaskolb/XcodeGen.git
cd XcodeGen

echo "==> 编译 release（首次会拉依赖，可能需要几分钟）"
swift build -c release

mkdir -p "$HOME/.local/bin"
cp .build/release/xcodegen "$HOME/.local/bin/xcodegen"
chmod +x "$HOME/.local/bin/xcodegen"

echo "==> 安装完成：$HOME/.local/bin/xcodegen"
"$HOME/.local/bin/xcodegen" --version || true

cat <<'TIP'

使用前把它加入 PATH（当前窗口）：
  export PATH="$HOME/.local/bin:$PATH"
或永久写入 zsh：
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc

然后回到项目执行：bash build-ipa.sh
TIP
