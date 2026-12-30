#!/bin/bash
# 用法：bash sync_upstream.sh   拉取上游 PiliPlus 最新代码，并保留本地的修改
set -eo pipefail
cd "$(dirname "$0")"
export GIT_COMMITTER_NAME="${GIT_COMMITTER_NAME:-local}"
export GIT_COMMITTER_EMAIL="${GIT_COMMITTER_EMAIL:-local@localhost}"
export GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-local}"
export GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-local@localhost}"

. ./restore_build.sh
restore_build_files

if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --no-tags --unshallow origin
fi
git fetch --no-tags origin main

if ! git rebase --autostash origin/main; then
  git rebase --abort
  echo "上游改了同一处代码，无法自动合并。已恢复原状，请把上面的输出发给 Claude。"
  exit 1
fi
if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
  echo "代码已更新，但本地未提交的改动有冲突（改动仍保存在 git stash 里），请把 git status 的输出发给 Claude。"
  exit 1
fi
# 记录同步到的上游提交时间，用于应用内的更新提醒
if git remote get-url origin | grep -qi 'bggRGjQaUbCoE/PiliPlus'; then
  t="$(git log -1 --format=%ct origin/main)"
  for f in ios/Flutter/Release.xcconfig ios/Flutter/Debug.xcconfig; do
    sed -i '' "s/^UPSTREAM_BASE_TIME=.*/UPSTREAM_BASE_TIME=$t/" "$f" 2>/dev/null || sed -i "s/^UPSTREAM_BASE_TIME=.*/UPSTREAM_BASE_TIME=$t/" "$f"
  done
fi

echo "同步完成。运行 bash build_ios.sh 重新构建。"
