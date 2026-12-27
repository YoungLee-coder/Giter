# Review 标准

所有 PR 审查（`/code-review`、`/giter-review-pr`、`.claude/agents/`）共用这一份。

## 严重程度

**P0 — 必须修**：可能丢用户数据、泄露凭据，或越过产品边界。

- 「移除」仓库时删除了磁盘文件，而不只是改 `repos.json`。
- 批量路径（`batch_fetch` / `batch_update` / `update_one`）能走到 stash、merge、rebase、reset、clean，或非 `--ff-only` 的 pull。
- 出现 `push --force`（无 lease）、`clean -fd`、`rebase -i`；或 `--hard`、force-with-lease 没有前端二次确认。
- 绕过 `src-tauri/src/git/` 调用 `git` / `gh`；路径、URL、分支名未经处理就传给它们，可被当成选项或命令。
- 提交私钥或 token，或把凭据写进 `repos.json`、设置文件、日志。

**P1 — 应该修**：行为错误，或违反 `.ai/coding-style.md`、`.ai/architecture.md`。

- IPC 三处不一致：`commands.rs`、`lib.rs` 注册、`src/lib/tauri.ts`。
- 组件里直接 `invoke`，或手写 Query key。
- 用户可见文案没走 i18next；后端进度消息没在 `src/i18n/messages.ts` 映射。
- 状态解析、provider 检测、`.git` 校验、FF-only 规则有改动却没有测试。
- Tauri capabilities 超出功能所需。

**Nit**：其余小问题，每次最多 5 条，多的只报数量。

## 证据

- 每条都给 `文件:行号`、触发条件和后果。先读上下文，确认没有别处已经处理。
- 无法从代码确认的标 `UNVERIFIED`，并写明怎样才能确认。

## 不要报

- `scripts/check.sh` 已覆盖的：格式、类型、i18n 键同步、版本号一致。
- lockfile、`src-tauri/gen/` 等生成内容。
- 测试代码里的 `unwrap` / `expect` / `panic`。
- 与本次改动无关的重构建议；没有实际攻击路径的理论漏洞。
- 工作区车道里经用户确认的 merge / rebase / stash / force-with-lease，这是设计如此。
