## 4. Conversation history (unless the user opted out)

```bash
H=$(mktemp -d)
node "$S/history.mjs" --plan "$W/plan.json" --out "$H" > "$W/history.json"   # --no-claude / --no-codex to skip one
jq '{claude: .claude | {sessions, bytes, recent}, codex: .codex | {sessions, bytes, recent}}' "$W/history.json"   # null: skipped
tar -C "$H" -czf - $(jq -r '.entries[]' "$W/history.json" | tr -d '\r') | instabox ssh "$BOX" -- "$X --no-overwrite-dir -C ~"
instabox ssh "$BOX" -- 'bash ~/.cache/instabox-move-repo/apply-history.sh'
rm -rf "$H"
```

What it moves, for the main checkout, each moved worktree, and any directory under them:

- Claude Code: `~/.claude/projects/<path with every non-alphanumeric character as ->/` (sessions, subagent transcripts, tool results). Which path a directory belongs to is read from the `cwd` its sessions recorded, so `/a/app-2` is never taken for `/a/app`. On the box it is stored under the box path's name, so `claude --continue` and `claude --resume` in that directory find it. The prompt history lines (`~/.claude/history.jsonl`) for those paths are appended.
- Codex: the `rollout-*.jsonl` files under `~/.codex/sessions` (and `archived_sessions`) whose `cwd` is one of those paths, and their lines of `~/.codex/history.jsonl`.
- In every copied file each local path is replaced by its box path (a longer name such as `/a/app-2` is not touched), so the sessions' `cwd` and the file paths in them point at the box. File times are kept, so the latest session stays the latest. The local files are not changed.

Do not write any notes about the move into `CLAUDE.md`, `AGENTS.md` or settings files on the box, global or in the repo.

## 5. Install dependencies

```bash
instabox ssh "$BOX" -- 'mkdir -p ~/.cache/instabox-move-repo && cat > ~/.cache/instabox-move-repo/deps.sh' < "$S/deps.sh"
instabox ssh "$BOX" -- "bash -l ~/.cache/instabox-move-repo/deps.sh '$DEST'"      # --dry-run first if you want to see the steps
```

Over `ssh`, which has no time limit (installs and builds take minutes; `instabox exec` stops at 600 seconds). It looks at the repo root and each first-level subdirectory with a lockfile of its own:

| Found | Runtime, installed only when missing or another version is pinned | Install | Smoke |
| --- | --- | --- | --- |
| `.tool-versions`, `mise.toml` | mise | `mise install` | |
| `package.json` + `pnpm-lock.yaml` / `yarn.lock` / `bun.lock(b)` / `package-lock.json` (or `packageManager`) | Node per `.nvmrc` / `.node-version` (nvm), pnpm/yarn via corepack, bun | `pnpm install --frozen-lockfile`, `yarn install --immutable` (berry) or `--frozen-lockfile`, `bun install --frozen-lockfile`, `npm ci`; no lockfile: `npm install --no-package-lock` | `<pm> run build` if there is a `build` script |
| `uv.lock`, `poetry.lock`, `Pipfile.lock`, `pdm.lock`, `requirements*.txt`, `pyproject.toml` / `setup.py` | uv (it fetches the Python in `.python-version`), poetry/pipenv/pdm via `uv tool` | `uv sync --frozen`, `poetry install`, `pipenv sync --dev`, `pdm sync`, `uv venv && uv pip install -r ...`, `uv pip install -e .` | |
| `Cargo.toml` | rustup (follows `rust-toolchain`) | `cargo fetch [--locked]` | `cargo build` |
| `go.mod` | Go (newer `go` lines are fetched by Go itself) | `go mod download` | `go build ./...` |
| `Gemfile` | ruby-full, bundler (apt, gem) | `bundle install` (gems in `~/.bundle/gems`) | |
| `pom.xml` / `build.gradle(.kts)` | JDK, Maven (apt) | `./mvnw` or `mvn dependency:go-offline` | `compile`, `./gradlew assemble` |
| `composer.json` | PHP, composer (apt) | `composer install` | |
| `mix.exs`, `deno.json`, `*.csproj`, `Package.swift`, `pubspec.yaml`, compose files | | noted, not installed | |

It never rewrites a lockfile (frozen installs only), carries on past a failed step, lists every step as ok or FAILED, adds notes (an expected `.env`, compose services not started, git status changed by an install), and exits 1 if anything failed. Failures are not the end: read each one, fix it on the box (a system library with `sudo apt-get install -y ...`, another toolchain version, a step from the README or CI config in `.github/workflows`), and run the step again, until it builds. Run tests if the project defines them and they do not need services or secrets. For a script you send over stdin instead, give anything that might prompt `-y` or `</dev/null`. Stop and ask the user when something needs a secret (private registry token, `.env` values) or a choice only they can make.

Worktrees: install only in the main checkout unless the user wants a worktree ready too (`deps.sh '<its box path>'`); each install takes disk space.

## 6. Check git did not change

```bash
instabox exec "$BOX" --cwd "$DEST" -- 'git status --porcelain | sort; git rev-parse HEAD'
```

Compare with step 3. New `??` lines from the installs (for example a lockfile the project does not commit) are worth a mention; a modified tracked file is not expected: find which step did it.

## 7. Tell the user

- The box name and where the repo is: `instabox ssh <box>`, then `cd /data/workspace/<name>`; each worktree with its box path and branch; worktrees left behind and why.
- Uncommitted work inside a submodule (a ` M <submodule>` line in step 3) did not come over: name each such submodule so the user can commit or copy that work themselves.
- Sizes: on disk before, sent after, and the biggest things left out (they were rebuilt or reinstalled on the box).
- What was installed, whether build and tests pass, and anything left to do (each FAILED step and note from `deps.sh` that is not fixed).
- Again: git push/pull needs credentials set up on the box. Ignored files and build output were not copied. Untracked `.env` files were left behind: list them by name from the plan (`jq -r '.main.envLeftOut, (.worktrees[] | select(.move) | .envLeftOut) | .[]' "$W/plan.json"`), never their contents. For an HTTP API key the project needs, the user can run `instabox secrets set NAME --host <api-host>` and select it on the box with `instabox secrets select`; database URLs and other credentials need their own setup on the box. Secrets in committed or staged files, anywhere in `.git` (such as a token in a remote URL in `.git/config`), in untracked files not named `.env*`, or in the copied history, did go over.
- How to pick up old conversations, kept short, with the session ids from step 4:
  - Claude Code, in the repo (or worktree) directory on the box: `claude --continue` (latest) or `claude --resume` (picker, or `claude --resume <id>`).
  - Codex, in that directory: `codex resume` (picker for this directory), `codex resume --last`, or `codex resume <id>`.
- The local copy is untouched; nothing keeps the two in sync after this.

Delete `$W` when done (plans and lists, no values).
