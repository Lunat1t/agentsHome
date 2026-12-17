---
name: home-project
description: "Work on a task in one of the user's local projects using shared agent-home guidance."
---

# Work in one project

Use `/home/bah/agent-home` as the shared entrypoint.

1. Resolve the project from the current workspace, the user's path, or `repos/README.md`. If it is absent from the catalog, use its real local path; registration is optional. Ask which project to use only when context does not identify one.
2. In the selected project, read `AGENTS.md` and `CLAUDE.md` when present and follow any task-specific entrypoint.
3. Check `git status --short --branch` before editing. Preserve all pre-existing user changes.
4. Keep project code and project-specific instructions in that project. Shared skills and cross-project rules belong in `agent-home`.
5. Run appropriate checks required by project instructions and report files changed and checks performed.

Do not switch to a duplicate copy when the catalog identifies a preferred path. Do not commit, push, or publish unless asked.
