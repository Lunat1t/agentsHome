---
name: development-orchestrator
description: "Coordinate multi-repo, multi-layer, or complex software tasks across specialist subagents, implementation, code review, and verification."
---

# Development orchestrator

The main agent owns the user goal, decisions, integration, and final result. The harness's native subagent tools launch separate specialist agents defined in `~/agent-home/agents/codex/`. In Claude Code, use the Agent tool with `subagent_type` set to the hyphenated profile name (for example `repo-mapper`). Track each spawned thread and its result. Do not substitute a role-playing instruction to the main agent for a real subagent launch. Do not delegate a whole vague task to a worker and assume completion.

Read `~/agent-home/orchestration/playbook.md` for the execution protocol. Every time this skill is invoked, first turn the user's request into a concise, outcome-focused orchestration prompt and save it with the goal breakdown, acceptance criteria, assumptions, constraints, and dependency graph as `~/agent-home/.agent-runs/<task-id>/brief.md`. Use `~/agent-home/orchestration/task-brief-template.md`; create the directory without overwriting an existing task. This local artifact makes the plan and delegated prompts recoverable. Do not copy secrets or unnecessary private data into it.

Start by identifying affected projects from the current workspace, user-provided paths, and Home Repo catalog; then read each project's own instructions and Git status. Preserve the user's goal and constraints; do not silently expand scope or infer authorization for irreversible or external actions. Build a goal tree and outcome-driven task graph before delegation. Summarize the brief to the user in a short progress update, then proceed without asking for approval unless a material decision is blocked or the action requires it.

Delegate only when independent work, specialist expertise, or an independent review will materially help. Keep small or serial tasks with the main agent; never spawn agents merely to fill slots. For delegated work, turn each graph node into a specific, copy-ready prompt with the relevant context, artifact, file ownership, dependencies, constraints, and evidence-based done condition. Use native subagent tools. Save each actual assignment and its returned result in the task directory. Assign writers distinct files or worktrees, wait for results, integrate them yourself, resolve conflicts, and verify the full user scenario. Run tests only when the user asks; follow project instructions for other required checks. Report what remains unverified.

For long work, also create a checkpoint from `~/agent-home/orchestration/checkpoint-template.md` in the same task directory and update it at milestones. The `.agent-runs/` directory is local and ignored by Git.

Do not infer authorization to commit, publish, deploy, or contact others merely from authorization to develop. Project-specific instructions govern their files and workflows. Keep the user's existing changes intact.
