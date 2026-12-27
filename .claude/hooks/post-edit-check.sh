#!/bin/bash
# PostToolUse(Edit|Write)：只格式化刚编辑的文件，失败不阻塞编辑。
# 类型检查与测试由 on-stop.sh 统一跑。
set -u
command -v jq > /dev/null 2>&1 || exit 0

FILE=$(jq -r '.tool_input.file_path // empty' 2> /dev/null)
[ -f "$FILE" ] || exit 0
ROOT=${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}

case "$FILE" in
  "$ROOT"/src-tauri/*.rs)
    # 直接调用 rustfmt 时默认 2015，会因 async fn 报错；须与 Cargo.toml 一致。
    rustfmt --edition 2021 "$FILE" > /dev/null 2>&1
    ;;
  "$ROOT"/src/*.ts | "$ROOT"/src/*.tsx | "$ROOT"/src/*.css | "$ROOT"/src/*.json | \
    "$ROOT"/tests/*.ts | "$ROOT"/tests/*.tsx)
    "$ROOT/node_modules/.bin/prettier" --write "$FILE" > /dev/null 2>&1
    ;;
esac
exit 0
