# Giter — Claude Code Instructions

Giter 是 Tauri 2 桌面 Git 客户端（React + Rust）。用中文回复。项目知识在 `.ai/`（与 opencode、Cursor 共享），按任务读取需要的文件：

- `.ai/project.md` — 产品边界：舱队车道与工作区车道。改 git 行为前读。
- `.ai/architecture.md` — 仓库地图、各模块归属。不确定代码该放哪时读。
- `.ai/coding-style.md` — 代码里看不出来的约定与坑。写代码前读。
- `.ai/security.md` — 破坏性操作与密钥规则。碰 git 写入、删除、凭据时读。
- `.ai/testing.md` — 单独跑某类测试的命令。
- `.ai/workflow.md` — 命令、CI、发布流程。

完成标准：`bash scripts/check.sh` 通过。Stop hook 和 PR 的 CI 跑的是同一脚本。

发现 `.ai/` 缺少的稳定约定或坑时，先提议、经确认再写入（`/giter-remember`）。个人偏好放 `CLAUDE.local.md`（gitignored）。
