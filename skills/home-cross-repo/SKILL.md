---
name: home-cross-repo
description: "Coordinate a task that changes or depends on two or more local repositories using shared agent-home rules."
---

# Work across repositories

Use `/home/bah/agent-home` as the shared entrypoint.
For substantial cross-repository work, also follow `skills/development-orchestrator/SKILL.md` and its playbook.

1. Identify the repositories needed from the user's paths, current workspace, and `repos/README.md`. Use existing local projects even if the catalog has no entry for them.
2. Before editing each repository, read its `AGENTS.md` and `CLAUDE.md` when present, follow relevant entrypoints, and check `git status --short --branch`.
3. Briefly map dependencies and intended changes. If the request is clear, proceed; ask only when a material product or scope choice is unresolved.
4. Make each change in its owning repository and preserve existing user changes.
5. Check each repository independently using its documented commands. Report changed files, checks, and integration behavior that remains unverified.

Do not clone duplicates, commit, push, publish, or deploy unless asked.
