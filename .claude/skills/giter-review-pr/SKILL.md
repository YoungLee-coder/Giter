---
name: giter-review-pr
description: Review a pull request for Giter using code-reviewer and security-auditor agents. Use before merging / when asked to review a PR / 看看PR.
---

# Review PR

标准见 `REVIEW.md`。

1. 取得 PR 的 diff 和 CI 状态（`gh pr diff`、`gh pr checks`）；本地分支则对比 `main`。
2. 并行调用：
   - `code-reviewer`：总是。
   - `security-auditor`：碰到 git 写入、删除、扫描、凭据或 capabilities 时。
   - `architect`：新增模块、IPC 命令或跨层依赖时。
3. 自己读代码核实每条 P0 / P1，去掉重复和不成立的。
4. 按严重程度汇总，给出能否合并的结论。CI 没通过或没跑，也要写明。

只有用户要求时才把评论发到 GitHub。
