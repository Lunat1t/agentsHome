#!/usr/bin/env bash
# Enable Spec Kit in a project: .specify scaffolding + Codex integration.
# Skills themselves are global (~/agent-home/skills), so only scaffolding is added.
set -euo pipefail

dir="${1:-$PWD}"
cd "$dir"

[ -d .git ] || echo "warning: $dir is not a git repository" >&2

if [ -d .specify ]; then
  echo "already initialized: $dir/.specify"
  exit 0
fi

specify init --here --force --non-interactive --integration codex

# Project copies would duplicate the global skills read from ~/.codex/skills.
rm -rf .agents/skills/speckit-* 2>/dev/null || true

echo "spec-kit ready in $dir"
