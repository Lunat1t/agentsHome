---
name: rtk
description: "Configure, verify, or troubleshoot RTK's native Codex command-output filtering across projects. Use when the user asks about RTK setup or its behavior."
---

# RTK for Codex

RTK is a CLI output filter. For all Codex projects, its native integration belongs in the global Codex configuration, not in each repository.

- Check installation with `command -v rtk` and `rtk --version`.
- Check global integration with `rtk init -g --codex --show`. If any global item is missing, use `rtk init -g --codex` after inspecting existing `/home/bah/.codex/AGENTS.md`, `RTK.md`, and `hooks.json` so unrelated instructions are preserved.
- Verify a supported rewrite with `rtk hook check --agent codex git status --short`. An explicit `rtk` command can be used when the hook is unavailable.
- In Codex CLI, use ordinary shell commands and let the global hook handle supported rewrites. In Codex Desktop, follow the global `RTK.md` fallback and use RTK explicitly for large supported output. Do not claim every command is rewritten; `rtk hook check` can report `No rewrite`.
- If output is unusably shortened, recover it with `rtk bypass <command>` as described in the global `RTK.md`.
- `rtk gain` depends on its tracking database and can fail under filesystem sandboxing. Treat that as a metrics access issue, not proof that the CLI or hook is broken.
