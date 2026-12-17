#!/bin/sh
# Point every harness inside the container at the mounted agent-home.
set -e
H="${HOME:-/home/agent}"

mkdir -p "$H/.agents" "$H/.codex" "$H/.config/opencode" "$H/.gemini/config"

ln -sfn /agent-home/skills "$H/.agents/skills"
ln -sfn /agent-home/skills "$H/.codex/skills"
ln -sfn /agent-home/skills "$H/.config/opencode/skills"
ln -sfn /agent-home/skills "$H/.gemini/config/skills"

ln -sfn /agent-home/memory/AGENTS.md "$H/.codex/AGENTS.md"
ln -sfn /agent-home/memory/AGENTS.md "$H/.config/opencode/AGENTS.md"
ln -sfn /agent-home/memory/AGENTS.md "$H/.gemini/config/AGENTS.md"

# Claude Code: entry-by-entry links, same layout as scripts/sync.sh.
mkdir -p "$H/.claude/skills" "$H/.claude/agents" "$H/.claude/commands"
for f in /agent-home/skills/*/SKILL.md; do
  [ -f "$f" ] && ln -sfn "${f%/SKILL.md}" "$H/.claude/skills/"
done
for f in /agent-home/agents/claude/*.md; do
  [ -f "$f" ] && ln -sfn "$f" "$H/.claude/agents/"
done
for f in /agent-home/commands/*.md; do
  [ -f "$f" ] && ln -sfn "$f" "$H/.claude/commands/"
done
ln -sfn /agent-home/memory/claude-global.md "$H/.claude/CLAUDE.md"

exec "$@"
