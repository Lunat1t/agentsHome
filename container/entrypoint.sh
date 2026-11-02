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

exec "$@"
