# Shared agent home

Skills and global rules are stored once in `~/agent-home` and symlinked into every agent harness:

- Skills: `~/agent-home/skills/<name>/SKILL.md`
  - Codex: `~/.codex/skills` -> `~/agent-home/skills`
  - OpenCode: `~/.agents/skills` -> `~/agent-home/skills`
  - Antigravity: `~/.gemini/config/skills` -> `~/agent-home/skills`
- Global rules (this file): `~/agent-home/memory/AGENTS.md`
  - `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`, `~/.gemini/config/AGENTS.md`

Add or edit a skill once in `~/agent-home/skills`; never copy skills into per-tool directories. The folder name must equal the `name` field in `SKILL.md`. Project-local skills go to `<project>/.agents/skills/`, which Codex, OpenCode and Antigravity all read.

Use `~/agent-home/scripts/sync.sh` to rebuild the symlinks on a new machine and `~/agent-home/container/` for containerized tooling.

# Spec Kit

The user has authorized Spec Kit for their projects. The `specify` CLI and core `speckit-*` skills are installed globally. Use Spec Kit when the user requests it or invokes a `speckit-*` skill; do not impose its workflow on unrelated tasks.

Before running a Spec Kit skill in a project, check for `.specify/` at that project's root. If absent, identify the actual project root, inspect `.specify/` and `.agents/skills/` for conflicting files, and initialize it with `specify init --here --force --integration codex --non-interactive` from that root. The `--force` flag is needed for existing nonempty projects; use it only after checking that it will not overwrite user changes. If there is a conflict, preserve the user's files and resolve it before initialization. Never initialize the home directory or an unrelated folder.

Use the project's generated `.agents/skills/speckit-*` skills after initialization; the global copies make the commands discoverable across projects. The CLI version can be checked with `specify version`.

@/home/bah/.codex/RTK.md
