# 撤销构建过程对仓库文件的临时改动（保留你在 Xcode 里设的 Team 和 Bundle ID）
restore_build_files() {
  { grep -h '^+++ b/' lib/scripts/bottom_sheet_ios_piliplus.patch lib/scripts/geetest_ios.patch | sed 's|^+++ b/||'
    printf '%s\n' pubspec.yaml pubspec.lock ios/Podfile.lock
    # tool/apple_icons.py 换过图标的文件
    cat .apple_icons_files 2>/dev/null || true
  } | sort -u | while read -r f; do
    if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
      git checkout -q -- "$f"
    else
      rm -f -- "$f" # 补丁新建的文件
    fi
  done
  rm -f .apple_icons_files
}
