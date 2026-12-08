#!/usr/bin/env bash
# 编译并打包 NetMonitor.app（需要 macOS + Xcode 命令行工具）
# 用法：scripts/build-app.sh [版本号]
# 产物：build/NetMonitor.app、build/NetMonitor-v<版本>-macOS-universal.zip 及其 .sha256
# 安装包命名与 MacAppShell 在线更新约定一致：<releaseAssetPrefix>-v<version>-macOS-*.zip
set -euo pipefail

cd "$(dirname "$0")/.."
VERSION="${1:-0.1.0}"
BUILD="${GITHUB_RUN_NUMBER:-$(date +%Y%m%d%H%M)}"
OUT=build
APP="$OUT/NetMonitor.app"

# 同时编译 Apple Silicon 与 Intel
swift build -c release --arch arm64 --arch x86_64
BIN_DIR=$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/NetMonitor" "$APP/Contents/MacOS/NetMonitor"
cp Resources/AppIcon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist"

# 本地临时签名（ad-hoc），未经公证
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

ZIP="NetMonitor-v${VERSION}-macOS-universal.zip"
(cd "$OUT" && rm -f NetMonitor-*.zip NetMonitor-*.zip.sha256 \
  && ditto -c -k --keepParent NetMonitor.app "$ZIP" \
  && shasum -a 256 "$ZIP" > "$ZIP.sha256")
echo "已生成 ${APP}、${OUT}/${ZIP} 及其 SHA-256 校验文件"
