#!/usr/bin/env bash
# Rebuild symlinks that expose ~/agent-home to every agent harness.
# Safe to re-run: it only replaces symlinks, never real files.
set -euo pipefail

HOME_DIR="${HOME:-/home/$(id -un)}"
AGENT_HOME="${AGENT_HOME:-$HOME_DIR/agent-home}"

link() { # link <target> <linkpath>
  local target="$1" path="$2"
  mkdir -p "$(dirname "$path")"
  if [ -e "$path" ] && [ ! -L "$path" ]; then
    echo "skip: $path exists and is not a symlink" >&2
    return 1
  fi
  ln -sfn "$target" "$path"
  echo "ok:   $path -> $target"
}

# Codex
link "$AGENT_HOME/skills" "$HOME_DIR/.codex/skills"
link "$AGENT_HOME/memory/AGENTS.md" "$HOME_DIR/.codex/AGENTS.md"

# OpenCode (global agent-compatible path)
link "$AGENT_HOME/skills" "$HOME_DIR/.agents/skills"
link "$AGENT_HOME/memory/AGENTS.md" "$HOME_DIR/.config/opencode/AGENTS.md"

# Antigravity
link "$AGENT_HOME/skills" "$HOME_DIR/.gemini/config/skills"
link "$AGENT_HOME/memory/AGENTS.md" "$HOME_DIR/.gemini/config/AGENTS.md"

echo
echo "Skills visible: $(find "$AGENT_HOME/skills" -maxdepth 2 -name SKILL.md | wc -l)"
