#!/bin/bash
# 用法：在解压出的目录里运行  bash build_ios.sh
# 需要：Xcode、CocoaPods、PowerShell、Go (brew install cocoapods powershell go)
set -eo pipefail
cd "$(dirname "$0")"
# 全部输出同时存到 build.log，方便排查
exec > >(tee build.log) 2>&1
for c in git pwsh pod xcodebuild go; do
  command -v $c >/dev/null || { echo "缺少 ${c}，请先安装"; exit 1; }
done
. ./restore_build.sh
restore_build_files

# 构建脚本会修改 Flutter SDK 本身，所以单独下载一份，不动你已有的 Flutter
SDK="$(cd .. && pwd)/flutter-piliplus"
VER="$(sed -n 's/.*"flutter": *"\([^"]*\)".*/\1/p' .fvmrc)"
if [ -d "$SDK/.git" ]; then
  # 复用上次下载的 SDK，先撤销之前打的补丁；上游升级版本时自动切换
  git -C "$SDK" reset -q --hard
  git -C "$SDK" clean -qfd
  git -C "$SDK" rev-parse -q --verify "refs/tags/${VER}" >/dev/null ||
    git -C "$SDK" fetch --depth 1 origin tag "$VER"
  git -C "$SDK" checkout -q "$VER"
else
  git clone --depth 1 -b "$VER" https://github.com/flutter/flutter.git "$SDK"
fi

export FLUTTER_ROOT="$SDK" GITHUB_WORKSPACE="$PWD" GITHUB_ENV="$(mktemp)"
export PATH="$SDK/bin:$PATH"
flutter --version

pwsh lib/scripts/build.ps1
pwsh lib/scripts/patch.ps1 iOS
python3 tool/apple_icons.py
bash third_party/pili_clash/build.sh
flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json --no-pub
open ios/Runner.xcworkspace
echo "完成。接下来在 Xcode 里选 Team、改 Bundle ID，然后运行到手机。"
