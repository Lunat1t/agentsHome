#!/usr/bin/env python3
"""Generate Claude Code subagents (agents/claude/*.md) from agents/codex/*.toml.

The TOML profiles are the source of truth; do not edit the generated files.
"""
import json
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "agents" / "codex"
DEST = ROOT / "agents" / "claude"
# Profiles that never write get the editing tools removed.
READ_ONLY = {"release_auditor", "repo_mapper", "researcher", "reviewer",
             "security_reviewer", "ux_reviewer"}

DEST.mkdir(parents=True, exist_ok=True)
written = set()
for profile in sorted(SOURCE.glob("*.toml")):
    data = tomllib.loads(profile.read_text(encoding="utf-8"))
    name = data["name"].replace("_", "-")
    lines = ["---", f"name: {name}",
             f"description: {json.dumps(data['description'], ensure_ascii=False)}"]
    if data["name"] in READ_ONLY:
        lines.append("disallowedTools: Edit, Write, NotebookEdit")
    lines += ["---", f"<!-- Generated from agents/codex/{profile.name}; do not edit. -->",
              "", data["developer_instructions"].strip(), ""]
    (DEST / f"{name}.md").write_text("\n".join(lines), encoding="utf-8")
    written.add(f"{name}.md")
for stale in DEST.glob("*.md"):
    if stale.name not in written:
        stale.unlink()
print(f"generated: {len(written)} Claude Code agents -> {DEST}")
