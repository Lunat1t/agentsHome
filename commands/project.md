---
description: Start or continue work in one project listed in the agent-home catalog.
---

## Request

```text
$ARGUMENTS
```

## Workflow

1. Read `/home/bah/agent-home/repos/README.md` and resolve the project by name or path. If the request omits the project and context does not identify it, ask which project to use.
2. In that project, read `AGENTS.md` and `CLAUDE.md` when present, plus any task-relevant entrypoint they specify.
3. Check `git status --short --branch` before editing. Preserve existing user changes; do not include them in task commits.
4. Do the requested work in the project. Keep shared skills and cross-project rules in `/home/bah/agent-home`; keep project-specific rules and code in the project.
5. Run only checks appropriate to the request and project instructions. Report changed files and checks performed.

Do not clone or switch to a duplicate copy when the catalog names an existing preferred path. Do not commit or publish unless the user asks.
