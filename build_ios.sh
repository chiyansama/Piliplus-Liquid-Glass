#!/bin/bash
# 用法：在解压出的目录里运行  bash build_ios.sh
# 需要：Xcode、CocoaPods (brew install cocoapods)、PowerShell (brew install powershell)
set -e
cd "$(dirname "$0")"
for c in git pwsh pod xcodebuild; do
  command -v $c >/dev/null || { echo "缺少 $c，请先安装"; exit 1; }
done
[ -e .build_started ] && { echo "本目录已打过补丁，请重新解压 zip 再运行"; exit 1; }

# 构建脚本会修改 Flutter SDK 本身，所以单独下载一份，不动你已有的 Flutter
SDK="$(cd .. && pwd)/flutter-piliplus"
[ -e "$SDK" ] && { echo "请先删除旧的 $SDK"; exit 1; }
git clone --depth 1 -b 3.50.4 https://github.com/flutter/flutter.git "$SDK"

export FLUTTER_ROOT="$SDK" GITHUB_WORKSPACE="$PWD" GITHUB_ENV="$(mktemp)"
export PATH="$SDK/bin:$PATH"
flutter --version

touch .build_started
pwsh lib/scripts/build.ps1
pwsh lib/scripts/patch.ps1 iOS
flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json --no-pub
open ios/Runner.xcworkspace
echo "完成。接下来在 Xcode 里选 Team、改 Bundle ID，然后运行到手机。"
