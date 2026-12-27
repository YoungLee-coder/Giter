#!/bin/bash
# PreToolUse(Bash)：拦截不可逆命令。补 settings.json deny 规则的漏
# （参数换序、git -C、命令串联、sh -c）。只匹配文本，不是安全边界。
# exit 0 放行；exit 2 拦截，stderr 会反馈给 Claude。
set -u

if ! command -v jq > /dev/null 2>&1; then
  echo "block-dangerous.sh: 未找到 jq，危险命令检查未生效" >&2
  exit 1
fi

COMMAND=$(jq -r '.tool_input.command // empty' 2> /dev/null)
[ -z "$COMMAND" ] && exit 0

S='[[:space:]]'
# 命令起点：行首、; & | 之后，子 shell 的 ( 之后，或 sh -c 的引号之后。
# 避免误伤 grep/echo 里的文本，以及 Bash(git ...) 这类权限规则。
START="(^|[;&|]|(^|[^[:alnum:]_])\(|sh$S+-l?c$S+['\"])$S*(sudo$S+)?"
GIT="${START}git($S+-[Cc]$S+[^[:space:]]+)*$S+"
ARGS='[^;&|]*'
END="($S|[;&|)'\"]|\$)"
HOME_DIR="(~|\\\$HOME|\\\$\{HOME\}|/Users/[^/[:space:]]+)"
RM="${START}rm$S+(-[^[:space:]]+$S+)*[\"']?"

block() {
  if printf '%s\n' "$COMMAND" | grep -qE -e "$1"; then
    echo "已拦截：$2。如确有必要，请让用户自己执行。" >&2
    exit 2
  fi
}

block "${GIT}reset$S$ARGS--hard" "git reset --hard 会丢弃未提交改动"
block "${GIT}clean$S$ARGS(-[a-zA-Z]*f|--force)" "git clean 会永久删除未跟踪文件"
block "${GIT}checkout$S($ARGS$S)?(--$S|\.$END)" "git checkout 路径会丢弃未提交改动"
block "${GIT}stash$S+(drop|clear)$END" "删除 stash 难以恢复"
block "${GIT}push$S($ARGS$S)?(--force|-[a-zA-Z]*f)$END" "强推会覆盖远端历史（功能分支请用 --force-with-lease）"
block "${GIT}push$S($ARGS$S)?\+[^[:space:]]" "+refspec 等同强推"
block "${GIT}push$S$ARGS--force-with-lease$ARGS$S([^[:space:]]*:)?(main|master)$END" "不得改写 main 历史"
block "${GIT}push$S$ARGS$S(main|master)$S$ARGS--force-with-lease" "不得改写 main 历史"
block "${RM}(/|$HOME_DIR)[\"']?/?\*?$END" "不得删除根目录或主目录"
block "${RM}$HOME_DIR/[^/[:space:]]+[\"']?/?$END" "不得删除主目录下的顶层目录"

# git restore 只有仅作用于暂存区时才安全。
RESTORE=$(printf '%s\n' "$COMMAND" | grep -oE -e "${GIT}restore$S$ARGS" || true)
if [ -n "$RESTORE" ]; then
  while IFS= read -r line; do
    if ! printf '%s' "$line" | grep -qE -e "$S(--staged|-S)($S|\$)" ||
      printf '%s' "$line" | grep -qE -e "$S(--worktree|-W|-SW|-WS)($S|\$)"; then
      echo "已拦截：git restore 会丢弃未提交改动（仅取消暂存请用 --staged）。" >&2
      exit 2
    fi
  done <<< "$RESTORE"
fi
exit 0
