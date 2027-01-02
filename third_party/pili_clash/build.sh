#!/bin/bash
# 把 go/ 编译成 ios/PiliClashCore.xcframework（只含真机 arm64）
set -eo pipefail
cd "$(dirname "$0")"
command -v go >/dev/null || { echo "缺少 go，请先安装：brew install go"; exit 1; }
export GOPROXY="${GOPROXY:-https://goproxy.cn,https://proxy.golang.org,direct}"

# 在临时目录里编译，go mod tidy 不会改动仓库里的文件
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp go/go.mod go/main.go "$WORK/"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
(
  cd "$WORK"
  go mod tidy
  CGO_ENABLED=1 GOOS=ios GOARCH=arm64 \
    CC="$(xcrun --sdk iphoneos -f clang) -isysroot $SDK -arch arm64 -miphoneos-version-min=15.0" \
    go build -buildmode=c-archive -trimpath -ldflags="-s -w" -o libpiliclash.a .
)
rm -rf ios/PiliClashCore.xcframework
xcodebuild -create-xcframework -library "$WORK/libpiliclash.a" -output ios/PiliClashCore.xcframework
echo "内核编译完成"
