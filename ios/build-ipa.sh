#!/bin/bash
# 一键生成未签名 IPA（本机 macOS + Xcode）。
# 产物：ios/ChangXiangSi-unsigned.ipa，之后用「全能签」等工具签名安装。
set -euo pipefail

cd "$(dirname "$0")"
PROJECT="ChangXiangSi.xcodeproj"
SCHEME="ChangXiangSi"
APP_NAME="ChangXiangSi"
OUT_IPA="ChangXiangSi-unsigned.ipa"

echo "==> 检查 Xcode"
if ! xcode-select -p >/dev/null 2>&1; then
  echo "未安装 Xcode / 命令行工具。请先从 App Store 安装 Xcode，再执行：sudo xcode-select -s /Applications/Xcode.app"
  exit 1
fi

echo "==> 检查 XcodeGen"
# 优先使用源码安装到 ~/.local/bin 的 xcodegen
if [ -x "$HOME/.local/bin/xcodegen" ]; then
  export PATH="$HOME/.local/bin:$PATH"
fi
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "未找到 xcodegen。"
  if command -v brew >/dev/null 2>&1; then
    echo "尝试用 Homebrew 安装..."
    brew install xcodegen
  else
    echo "没有 Homebrew（Intel 黑苹果常见）。改用源码安装，执行："
    echo "  bash install-xcodegen-source.sh"
    echo "安装后按提示 export PATH，再重新运行本脚本。"
    exit 1
  fi
fi

echo "==> 生成 Xcode 工程"
xcodegen generate

echo "==> 编译（Release / 真机 SDK / 不签名）"
rm -rf build
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP_PATH="$(find build/Build/Products -maxdepth 2 -type d -name "${APP_NAME}.app" | head -n 1)"
if [ -z "$APP_PATH" ]; then
  echo "未找到 ${APP_NAME}.app，编译可能失败，请把上方报错发给开发者。"
  exit 1
fi
echo "找到 App：$APP_PATH"

echo "==> 打包 Payload/$OUT_IPA"
rm -rf Payload "$OUT_IPA"
mkdir -p Payload
cp -R "$APP_PATH" Payload/
zip -qry "$OUT_IPA" Payload
rm -rf Payload

echo ""
echo "✅ 完成：$(pwd)/$OUT_IPA"
echo "把这个 IPA 用「全能签」签名后安装到 iPhone 即可。"
