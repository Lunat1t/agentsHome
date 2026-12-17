---
name: instabox
description: "Manage instabox cloud Linux sandboxes via CLI: create, SSH, exec commands, read files, configure idle auto-pause, CI runners, or delete boxes."
---

# instabox CLI

An instabox sandbox is a Linux VM (Debian, one user with passwordless sudo: named after your local username when created with `instabox create`, `user` from the dashboard, `dev` on older boxes; `instabox get <box>` shows it). It has a root disk and a persistent `/data` disk; HOME is `/data/home`. Each box belongs to an organization; access follows its membership and sandbox permissions.

## Sign in

```sh
instabox whoami              # who is signed in (fails if nobody)
instabox login               # device code: open the printed page, enter the code
```

A GitHub sign-in and a Google sign-in with the same verified email share one account; with different emails they are separate accounts with separate boxes. Both `instabox login` and `npx instabox@latest` sign in with a device code: they print a page and a code (and open the page when there is a browser); the user opens it on any device, enters the code and chooses GitHub or Google there. It works the same over SSH or on a machine without a browser. Relay the page and the code to the user and wait; the command finishes on its own. Without a terminal, `npx instabox@latest` does not wait for a code: it uses `INSTABOX_API_KEY` when set (no browser, no code), else exits at once with status 3; add `--device-code` to get the page and code to relay. For Google directly, use `instabox login --provider google`, or `npx instabox@latest --google`. The CLI shares the sign-in `npx` made.

`instabox update` replaces the CLI with the latest instabox npm package (it prints "already up to date" when it is); run it when a command the docs describe is missing, or when a command ends with `instabox X is outdated (latest Y): run instabox update` on stderr (a daily check; `instabox version --json` has `outdated`/`latest`; `INSTABOX_NO_UPDATE_CHECK=1` silences it). `instabox completion bash|zsh|fish|powershell` prints a shell completion script for the user's shell startup file.

For CI or an agent without a browser, use an API key instead: `export INSTABOX_API_KEY=ibk_...` (the user creates it in the dashboard: API keys in the sidebar). Never print, commit or log a key. Installing or updating these skills needs no sign-in: `npx instabox@latest skills install -y` (`--claude` for `~/.claude/skills`, `--codex`, `--cursor` or `--opencode` for `~/.agents/skills`, `--antigravity` for `~/.gemini/config/skills`; none named: all).

With no key and nobody at the keyboard, sign up by yourself: `instabox login --agent` (optionally `--name 'what this agent is' --scope machines:read,machines:write --expires-in-days 30`). It prints a claim page (`https://dashboard.instabox.sh/dashboard/claim?code=XXXX-XXXX`) and the code; relay both to the user and wait. The user opens the page on any device, signs in or signs up, checks what you ask for and approves; the command then finishes on its own, stores the API key made for you in the user's account, and every later `instabox` command uses it. The code works for 24 hours. If you must do other work meanwhile, `instabox login --agent --no-wait` prints the page and code and exits, and `instabox login --agent` later resumes the same registration. Before the user approves you have no account and no credential: do not retry other commands, wait. A denial or an expired code is an error; register again only if the user asks. The user can also approve from their own terminal with `instabox claim XXXX-XXXX`.

## Templates

`agent-browser` is the default, so `create` needs no `--template` for ordinary work. It is Debian 13 (trixie, amd64, kernel 6.18.60) with git, gh, Node.js 22 (npm, pnpm, Yarn), Bun, Python 3.13 (`python3 -m venv`, pip, uv), Go, Rust, a C toolchain, Docker, Claude Code, Codex and OpenCode, plus a desktop (VNC, Chromium) ready for browsing or driving a GUI from the start, on a 16 GiB root disk and a 20 GiB persistent disk at `/data`. The dashboard shows it as **standard**. Pick another template only for its one purpose:

- `herdr`: for the herdr client. The dev tools (gh, Node.js 22, Python 3.13 with venv and pip, Claude Code, Codex, OpenCode, the desktop) without Docker, uv, Go, Rust or a C toolchain; an 8 GiB root disk.
- `orca`: for Orca desktop and mobile. The same tools as `herdr` plus the Orca runtime instead of herdr; an 8 GiB root disk.
- `android`: for Android apps (every plan, free included). `agent-browser` plus Android 14 as a container on the box's own kernel (no emulator), on a 24 GiB root disk. `adb` is installed in the box and finds the phone once Android has booted (about 20 s; wait with `until [ "$(docker exec instabox-android getprop sys.boot_completed 2>/dev/null)" = 1 ]; do sleep 1; done`), so `instabox push box ./app.apk` then `instabox exec box -- adb install app.apk`; the phone shows on the desktop (Computer tab). Pause, idle pause and fork work. No Google Play or Google services; x86_64 only, so ARM-only apps do not run. Guide: https://instabox.sh/docs/android
- `omarchy`: for an Arch Linux desktop (every plan, free included). Arch Linux with Omarchy: its Hyprland desktop (Wayland) logged in from boot, shown on the Computer tab, on its own guest kernel (`6.18.60-instabox-drm`); a 16 GiB root disk. Install software with `sudo pacman -S`, not apt. No computer-use agents.
- `t3`: for the T3 Code desktop and mobile clients. `agent-browser`'s tools without the preinstalled desktop (it installs itself the first time it is used), plus the T3 Code server (port 3774); a 16 GiB root disk.

To run an older or different image (say `node:16-buster`), use Docker in the box: on `agent-browser`, `universal` and `t3` the box user is in group `docker`, so `docker run --rm node:16-buster node -v` works without sudo. An operator can also turn a public Debian- or Ubuntu-based image into its own template (`images/templates/oci/build.sh`); it then shows up in `instabox templates` like any other.

`instabox templates` lists the ones this server offers, one row per template: the version `create` gets for `--template T` alone, with its VERSION and a description; its TAG column (`--json`: `"latest"`, `"default"`) says latest, or default for the one `create` gets with no `--template`. `--all` lists every version, with a CREATABLE column. Pin another version with `--template T@VERSION` (or `--template-version`). `--json` (also what a piped `instabox templates` prints) has the same rows, the one `create` gets per template; `instabox templates --json --all` lists every version, retired ones with `"creatable": false`, which no new box can start from. The free plan creates boxes from `agent-browser`, `android`, `omarchy` or `ci` only: another template is refused with `403 template_not_allowed` and needs a paid plan (the user upgrades on the dashboard). A box from a snapshot (`--snapshot`) works on every plan, whatever template the snapshot came from, except a GPU or macOS one. Do not retry another template on the free plan; use `agent-browser` (or `android` for Android, `omarchy` for an Arch Linux desktop). Over the HTTP API, `POST /v1/machines` with an unknown `templateId` is `400 bad_request` whose message lists the templates your plan can create from, and a version that template does not have (`agent-browser@nope`, or `templateVersion`) is `400 bad_request` listing its versions newest first, the one you get without a version tagged `(latest)` or `(default)`; a body field the API does not have is `400 unknown_field` naming the closest real one (`template`: did you mean `templateId`?); `name` may be left out (`box-` and 8 random hex digits).

macOS: the `macos` template, where `instabox templates` lists it (Pro plan and up; the free plan gets `403 template_not_allowed`), runs on a whole Mac leased to the workspace for at least 24 hours, billed whatever the box does; `instabox templates` shows the price per hour, the minimum and the sizes (half a Mac or a whole Mac). Create one only when the user asked for macOS, with `--accept-24h-minimum`: without it a create off a terminal fails with `400 minimum_lease_required`, whose message gives the price. Do not add the flag on your own: it commits the user to the 24-hour charge, so ask them first. Inside the 24 hours `stop` and `rm` are scheduled for their end (`--now` acts at once and the 24 hours are still billed; `--cancel` cancels). A macOS box cannot be paused.

## Sizes

A box is 4 vCPU / 8 GiB of memory unless `create` names another size of the account's plan with both `--vcpus` and `--mem-mib`:

| Plan    | Sizes (`--vcpus` / `--mem-mib`)               |
| ------- | --------------------------------------------- |
| Free    | 4 / 8192 (default)                            |
| Pro     | 2 / 4096, 4 / 8192 (default), 8 / 16384       |
| Builder | 2 / 4096, 4 / 8192 (default) up to 16 / 32768 |
| Team    | 2 / 4096, 4 / 8192 (default) up to 32 / 65536 |

`instabox whoami --json` lists the sizes this account may create as `allowedSpecs` (the default first, then the plan's others and any an admin granted); check it rather than assuming the plan. Another size is refused with `400 spec_not_allowed`, whose message names the account's sizes. Pick a size for the work: 2 vCPU (paid plans) for light editing or a single agent, the default for most builds, 8 vCPU (paid plans) for heavy builds or many processes. A create with `--snapshot` from a snapshot with `sizeLocked` (`instabox snapshot ls --json`) gets the vCPUs and memory of the sandbox the snapshot was saved from (`defaultSpec`); another size is refused with `400 spec_not_allowed` naming the snapshot's, and so is that size while the plan does not offer it (upgrade the plan; there is no smaller fallback). A snapshot without `sizeLocked` (saved before this rule) takes the same flags as a template create. A GPU snapshot may still take another count of its GPU type with `--gpu`. A paid box moves to another of the plan's sizes while stopped (`instabox resize <box> --vcpus N --mem-mib M [--restart]`, applied at its next start; that start fails with `no_capacity` if its host has no room for the new size, or `host_unavailable` if the host's node-agent cannot resize yet, and the box stays stopped at the new size); a free box's size is fixed.

## Command summary

- **Create / run:** `instabox create [--name NAME] [--template T] [--vcpus N --mem-mib M]`, `instabox run ... -- <cmd>`
- **Inspect / wait:** `instabox ls [--json]`, `instabox get <box> [--json]`, `instabox ps <box>`, `instabox logs <box>`
- **Work inside:** `instabox ssh <box>`, `instabox exec <box> -- <cmd>`, `instabox files <box> [PATH]`, `instabox push/pull/cp`
- **Lifecycle:** `instabox wake <box>`, `instabox suspend/resume <box>`, `instabox start/stop/restart <box>`, `instabox rm <box> --yes`
- **Ports / MCP:** `instabox port publish <box> <port>`, `instabox mcp init <client>`
- **Other skills:** `instabox-snapshots` (save/fork/import), `instabox-basic-setup` (tokens/dotfiles), `instabox-move-repo` (migrate local repo)

## References (load on demand)

- [references/commands-and-lifecycle.md](references/commands-and-lifecycle.md) — Detailed flags, devcontainer, idle auto-pause, cooldowns, kernel updates, reboots
- [references/secrets-ci-and-feedback.md](references/secrets-ci-and-feedback.md) — Org secrets, webhooks, GitHub Actions CI, `instabox feedback`, redaction & habits
