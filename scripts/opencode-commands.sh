#!/usr/bin/env bash
# Generate global OpenCode slash commands for Spec Kit.
# Produces ~/.config/opencode/commands/speckit.<command>.md from the installed specify CLI.
set -euo pipefail

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

(cd "$tmp" && git init -q \
  && specify init --here --force --non-interactive --ignore-agent-tools \
       --integration opencode >/dev/null)

dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/commands"
mkdir -p "$dest"

python3 - "$tmp/.opencode/commands" "$dest" <<'PY'
import re
import sys
from pathlib import Path

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
count = 0

for path in sorted(src.glob("*.md")):
    text = path.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m:
        raise SystemExit(f"no frontmatter in {path}")

    front, body = m.group(1), m.group(2)
    lines = front.splitlines()
    desc_lines = []
    for i, line in enumerate(lines):
        if line.startswith("description:"):
            value = line.split(":", 1)[1].strip()
            if value:
                desc_lines.append(value)
            else:
                for follow in lines[i + 1:]:
                    if follow.startswith((" ", "\t")):
                        desc_lines.append(follow.strip())
                    else:
                        break
            break
    if not desc_lines:
        raise SystemExit(f"no description in {path}")

    desc = " ".join(desc_lines).strip()
    (dst / path.name).write_text(
        f"---\ndescription: {desc}\n---\n{body}", encoding="utf-8"
    )
    count += 1

print(f"written: {count} commands -> {dst}")
PY
