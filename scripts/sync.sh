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
link "$AGENT_HOME/agents/codex" "$HOME_DIR/.codex/agents"

# OpenCode (global agent-compatible path)
link "$AGENT_HOME/skills" "$HOME_DIR/.agents/skills"
link "$AGENT_HOME/memory/AGENTS.md" "$HOME_DIR/.config/opencode/AGENTS.md"

# Antigravity
link "$AGENT_HOME/skills" "$HOME_DIR/.gemini/config/skills"
link "$AGENT_HOME/memory/AGENTS.md" "$HOME_DIR/.gemini/config/AGENTS.md"

# Claude Code
# ~/.claude/{skills,agents,commands} also hold files owned by Claude Code and
# other installers, so link entry by entry instead of replacing the directory.
link_each() { # link_each <destdir> <source>...
  local dest="$1" source path
  shift
  mkdir -p "$dest"
  # Drop links to entries that were removed from agent-home.
  for path in "$dest"/*; do
    if [ -L "$path" ] && [ ! -e "$path" ] && [[ "$(readlink "$path")" == "$AGENT_HOME/"* ]]; then
      rm "$path"
      echo "gone: $path"
    fi
  done
  for source in "$@"; do
    [ -e "$source" ] || continue
    link "$source" "$dest/$(basename "$source")" || true
  done
}

skill_dirs=()
for skill_file in "$AGENT_HOME"/skills/*/SKILL.md; do
  skill_dirs+=("$(dirname "$skill_file")")
done
python3 "$AGENT_HOME/scripts/claude-agents.py"
link_each "$HOME_DIR/.claude/skills" "${skill_dirs[@]}"
link_each "$HOME_DIR/.claude/agents" "$AGENT_HOME"/agents/claude/*.md
link_each "$HOME_DIR/.claude/commands" "$AGENT_HOME"/commands/*.md
# Claude Code gets a copy of the shared rules without Codex-only imports.
grep -v '^@.*/\.codex/' "$AGENT_HOME/memory/AGENTS.md" > "$AGENT_HOME/memory/claude-global.md"
link "$AGENT_HOME/memory/claude-global.md" "$HOME_DIR/.claude/CLAUDE.md"

echo
echo "Skills visible: $(find "$AGENT_HOME/skills" -maxdepth 2 -name SKILL.md | wc -l)"
