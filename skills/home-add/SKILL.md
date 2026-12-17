---
name: home-add
description: "Add a reusable skill, shared agent rule, document, or tool to the agent-home Home Repo."
---

# Add to the Home Repo

Work in `/home/bah/agent-home`. Inspect root `AGENTS.md`, relevant README sections, existing skills and scripts, and `git status --short --branch`. Preserve pre-existing changes.

Choose the smallest fitting location:

- Reusable agent capability: `skills/<kebab-case-name>/SKILL.md`.
- Rule intended for every session: `memory/AGENTS.md`; keep it concise.
- Home Repo navigation or workflow: root `AGENTS.md` or `repos/README.md`.
- Reusable executable helper: `scripts/`, with a short README update if needed.
- Reference material: an appropriate Markdown file linked from its owning entrypoint.

For a new or updated skill, read and follow `skills/.system/skill-creator/SKILL.md`. Check for an existing skill before creating one, use concise discriminating frontmatter, keep the folder name equal to the skill `name`, and validate new skills with the creator's `quick_validate.py` when available. Do not copy skills into tool-specific directories; run `scripts/sync.sh` afterwards so every harness, including Claude Code, sees the change.

Implement a clear request directly. Ask only if a missing choice materially changes the result. Update the relevant index, validate the addition, and report files changed and checks performed. Do not edit other repositories or commit/publish unless asked.
