---
name: giter-release-check
description: Verify release readiness for Giter — run checks, confirm version, validate changelog. Use before release / 发布前检查 / release readiness.
---

# Release Check

版本号改动一进 `main` 就会自动打 tag 并发布给用户，所以要在合并前确认。只检查和报告，不要自行合并、打 tag 或触发发布。

1. `bash scripts/check.sh` 通过（含三处版本号一致）。
2. 版本号高于最新 release：`gh release view --json tagName`。
3. `CHANGELOG.md` 有 `## [{version}]` 段，并覆盖上个 tag 以来用户能感知的改动。
4. 预览发布说明：`bash .github/scripts/build-release-notes.sh {version}`。
5. 上个 tag 以来的改动若涉及 git 写入、凭据、更新器或 Tauri capabilities，用 `security-auditor` 审一遍。
6. npm 的 `@tauri-apps/*` 与 `Cargo.lock` 里的 Tauri crates 版本对齐，否则 `tauri build` 会失败。

逐项报告通过或失败；失败的写明怎么修。
