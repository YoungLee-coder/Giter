#!/bin/bash
# Stop：代码有改动时，scripts/check.sh 通过才算完成。
# exit 2 让 Claude 继续修；连续失败 3 次后放行并提示用户，避免死循环。
set -u
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0

INPUT=$(cat)
SESSION=$(printf '%s' "$INPUT" | jq -r '.session_id // "unknown"' 2> /dev/null | tr -cd 'a-zA-Z0-9_-')
ACTIVE=$(printf '%s' "$INPUT" | jq -r '.stop_hook_active // false' 2> /dev/null)

STATE="$(git rev-parse --absolute-git-dir)/claude-check"
mkdir -p "$STATE"
TRIES="$STATE/tries-${SESSION:-unknown}"
[ "$ACTIVE" = "true" ] || rm -f "$TRIES"

BASE=$(git merge-base HEAD origin/main 2> /dev/null || git rev-parse HEAD)
CODE=(src src-tauri tests scripts index.html package.json pnpm-lock.yaml
  pnpm-workspace.yaml .prettierrc.json ':(glob)tsconfig*.json' ':(glob)vite*.config.ts')

# 相对 main 的代码改动（已提交、未提交、未跟踪）；没有就不用检查。
CHANGES=$(
  git diff "$BASE" -- "${CODE[@]}"
  git ls-files -z --others --exclude-standard -- "${CODE[@]}" |
    while IFS= read -r -d '' f; do shasum "$f"; done
)
[ -z "$CHANGES" ] && exit 0

# 同一份改动已通过就不重复跑。
KEY=$(printf '%s %s' "$BASE" "$CHANGES" | shasum | cut -d' ' -f1)
[ "$(cat "$STATE/passed" 2> /dev/null)" = "$KEY" ] && exit 0

if OUTPUT=$(bash scripts/check.sh 2>&1); then
  printf '%s' "$KEY" > "$STATE/passed"
  rm -f "$TRIES"
  exit 0
fi

COUNT=$(($(cat "$TRIES" 2> /dev/null || echo 0) + 1))
if [ "$COUNT" -ge 3 ]; then
  rm -f "$TRIES"
  echo '{"systemMessage":"scripts/check.sh 连续 3 次未通过，已停止重试。合并前请先处理。"}'
  exit 0
fi
echo "$COUNT" > "$TRIES"
{
  echo "scripts/check.sh 未通过（第 $COUNT 次）。请修复原因，不要删测试或绕过检查；修不了就向用户说明。"
  printf '%s\n' "$OUTPUT" | tail -n 80
} >&2
exit 2
