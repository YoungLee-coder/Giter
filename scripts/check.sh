#!/bin/bash
# 提交 PR 前的唯一检查入口。本地、Claude Stop hook 与 CI 都跑这一份。
# 各项互不依赖，并行执行；任一失败则打印该项日志末尾并以 1 退出。
set -u
cd "$(dirname "$0")/.." || exit 1

LOGS=$(mktemp -d)
trap 'rm -rf "$LOGS"' EXIT

# 先串行同步依赖，否则下面并行的 pnpm 会各自触发安装。
if ! pnpm install --frozen-lockfile --prefer-offline > "$LOGS/install" 2>&1; then
  echo "FAIL install"
  tail -n 40 "$LOGS/install"
  exit 1
fi
# tauri::generate_context! 在编译期要求 frontendDist 目录存在。
mkdir -p dist

run_pnpm() { pnpm --config.verify-deps-before-run=false run "$1"; }

check_versions() {
  local pkg tauri cargo
  pkg=$(node -p 'require("./package.json").version')
  tauri=$(node -p 'require("./src-tauri/tauri.conf.json").version')
  cargo=$(sed -n 's/^version = "\(.*\)"/\1/p' src-tauri/Cargo.toml | head -n 1)
  echo "package.json=$pkg tauri.conf.json=$tauri Cargo.toml=$cargo"
  [ -n "$pkg" ] && [ "$pkg" = "$tauri" ] && [ "$pkg" = "$cargo" ]
}

NAMES=()
PIDS=()
start() {
  local name=$1
  shift
  "$@" > "$LOGS/$name" 2>&1 &
  NAMES+=("$name")
  PIDS+=("$!")
}

start versions check_versions
start typecheck run_pnpm typecheck
start format run_pnpm format:check
start unit run_pnpm test:unit
start rust cargo test --locked --manifest-path src-tauri/Cargo.toml

STATUS=0
for i in "${!PIDS[@]}"; do
  if wait "${PIDS[$i]}"; then
    echo "ok   ${NAMES[$i]}"
  else
    STATUS=1
    echo "FAIL ${NAMES[$i]}"
    tail -n 40 "$LOGS/${NAMES[$i]}"
  fi
done
exit "$STATUS"
