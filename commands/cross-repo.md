---
description: Plan and carry out a task that spans two or more repositories listed in agent-home.
---

## Request

```text
$ARGUMENTS
```

## Workflow

1. Read `/home/bah/agent-home/repos/README.md`. Identify only the repositories needed for this request.
2. Before editing each repository, read its `AGENTS.md` and `CLAUDE.md` when present, follow their entrypoints, and check `git status --short --branch`.
3. Summarize the cross-repo dependency and intended changes briefly. If the user gave a clear implementation request, proceed; ask only when a real product or scope decision is missing.
4. Make the coordinated changes in their owning repositories. Preserve existing user changes and do not move project-specific instructions into the Home Repo.
5. Check each repository independently using its documented commands. Report files changed, checks, and any integration behavior that remains unverified.

Do not clone duplicates, commit, push, publish, or deploy unless the user asks.
