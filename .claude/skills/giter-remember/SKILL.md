---
name: giter-remember
description: Add or update persistent project memory in .ai/ — conventions, gotchas, commands, safety rules. Use when the user asks to remember/save/add a rule, 加入记忆/规则/记住, or to capture something learned during work.
---

# Remember (add project memory)

Project memory lives in `.ai/` — shared by Claude Code, opencode, and Cursor. **Never** duplicate shared facts into `AGENTS.md`, `CLAUDE.md`, or `.cursor/rules/`.

## User-invoked workflow

1. **Capture** — the user's words or a one-sentence summary from context.
2. **Route** — pick the target `.ai/` file (routing table below). If it spans files, split or pick the primary home.
3. **Draft** — imperative, terse, real paths/commands. Show the user: target file, section, and exact text to add or change.
4. **Confirm** — wait for yes. Never write silently.
5. **Write** — merge into the right section. Skip if already present or redundant.

## Routing

| Kind of memory                                                                 | Target file                                               |
| ------------------------------------------------------------------------------ | --------------------------------------------------------- |
| Coding convention, naming, helpers, gotchas                                    | `.ai/coding-style.md`                                     |
| Build / test / lint / format commands, verification steps, release, GitHub ops | `.ai/workflow.md`                                         |
| Test framework, run-one-test, per-area test commands                           | `.ai/testing.md`                                          |
| Repo map, layers, entry points, hotspot files                                  | `.ai/architecture.md`                                     |
| Safety, auth, destructive ops, secrets                                         | `.ai/security.md`                                         |
| Project background, response language                                          | `.ai/project.md`                                          |
| Personal or machine-only preference                                            | `CLAUDE.local.md` / `AGENTS.local.md` (gitignored)        |
| Cursor-only agent behavior (not a shared project fact)                         | `.cursor/rules/project-context.mdc` Cursor-specific notes |

## What is worth saving

- Facts the code does not show and that will recur. Skip one-off task details and folder descriptions, which go stale.
- Write each rule with its reason, so it is clear when it does not apply.
- If a tool can enforce it, propose a check in `scripts/check.sh`, a hook, or a deny rule instead of prose. Review criteria go in `REVIEW.md`.

If you notice such a fact during other work, finish the task first, then propose it in one sentence with the target file.
