---
description: Add a reusable skill, shared agent rule, document, or tool to the agent-home repository.
---

## Request

```text
$ARGUMENTS
```

## Workflow

Work in `/home/bah/agent-home`. First inspect its `AGENTS.md`, relevant README sections, existing skills, scripts, and `git status --short --branch`. Preserve all pre-existing changes.

Choose the smallest fitting home for the requested addition:

- Reusable agent capability: `skills/<kebab-case-name>/SKILL.md`.
- Rule that should apply to every session: `memory/AGENTS.md` (keep concise).
- Home Repo navigation or project workflow: root `AGENTS.md` or `repos/README.md`.
- Reusable executable helper: `scripts/`, with a short README update if needed.
- Reference material that is not an instruction: an appropriate Markdown document linked from the owning entrypoint.

For a skill, read and follow `/home/bah/agent-home/skills/.system/skill-creator/SKILL.md`. Check for an existing skill before creating one, use a concise discriminating description, keep only useful task-specific guidance, and keep the folder name equal to the frontmatter `name`. Do not copy skills into tool-specific directories; run `scripts/sync.sh` afterwards so every harness, including Claude Code, sees the change.

Implement the request directly when its purpose is clear. If the user has only named a broad area, inspect existing structure and choose a narrow useful addition; ask only if the missing choice materially changes what should be built. Update the relevant index or README so the addition can be found. Validate a new skill with the skill creator's `quick_validate.py` when available; run appropriate checks for scripts. Report the files added and checks performed.

Do not edit other project repositories, commit, push, or publish unless the user asks.
