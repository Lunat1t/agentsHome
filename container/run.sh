#!/usr/bin/env bash
# Run an isolated agent shell with the shared skills mounted read-only.
#   ./run.sh                 # current directory as /work
#   ./run.sh ~/Labs          # explicit project
# Works with rootless podman; falls back to docker.
set -euo pipefail

PROJECT="${1:-$PWD}"
AGENT_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="${ENGINE:-$(command -v podman || command -v docker)}"

"$ENGINE" build -t agent-home:latest "$(dirname "${BASH_SOURCE[0]}")"

exec "$ENGINE" run --rm -it \
  -v "$AGENT_HOME:/agent-home:ro" \
  -v "$PROJECT:/work" \
  -w /work \
  -e AGENT_HOME=/agent-home \
  agent-home:latest
