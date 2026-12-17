#!/usr/bin/env bash
# Generate global OpenCode slash commands for Spec Kit and agent-home.
# Home commands are source-controlled under ~/agent-home/commands/.
set -euo pipefail

dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/commands"
mkdir -p "$dest"

home_commands="$(cd "$(dirname "${BASH_SOURCE[0]}")/../commands" && pwd)"
copied=0
for command_file in "$home_commands"/*.md; do
  [ -f "$command_file" ] || continue
  cp "$command_file" "$dest/"
  copied=$((copied + 1))
done
echo "copied: $copied agent-home commands -> $dest"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

(cd "$tmp" && git init -q \
  && specify init --here --force --non-interactive --ignore-agent-tools \
       --integration opencode >/dev/null)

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
