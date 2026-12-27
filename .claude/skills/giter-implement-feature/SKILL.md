---
name: giter-implement-feature
description: Implement a new feature in Giter, following project conventions from .ai/ files. Use when asked to add a feature / implement something / build X.
---

# Implement Feature

目标：功能可用，有对应测试，`bash scripts/check.sh` 通过。

先判断属于哪条车道（`.ai/project.md`）：批量操作只能 fetch 和快进；会改写工作区或历史的功能只能放在单仓库工作区。

容易漏的联动：

- **新 IPC 命令**改三处：`src-tauri/src/commands.rs` 实现、`src-tauri/src/lib.rs` 注册、`src/lib/tauri.ts` 的 `api` 暴露（类型用 camelCase 对齐）。`pnpm dev` 要能预览时，再补 `src/dev/browserMock.ts`。
- **用户可见文案**同时改 `src/i18n/locales/en.json` 和 `zh-CN.json`；后端进度消息在 `src/i18n/messages.ts` 映射。
- **git/gh 调用**写在 `src-tauri/src/git/`，解析逻辑配 Rust 单测。
- **破坏性操作**在前端二次确认。

用户能感知的改动记入 `CHANGELOG.md` 的 `## [Unreleased]`。
