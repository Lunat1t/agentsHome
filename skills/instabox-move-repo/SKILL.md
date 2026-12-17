---
name: instabox-move-repo
description: "Move the current git repo and worktrees to an instabox cloud sandbox, migrate Claude Code/Codex history, and install dependencies there."
---

# Move a local repo to instabox

Moves the git repo of the current directory, with its worktrees, into one new box (see the `instabox` skill for the CLI). The box ends up with the same `git status`, HEAD, branches, stashes and worktrees, the agent conversations about the repo, and its dependencies installed.

Three scripts in `scripts/` next to this file do the parts that must be exact (Node 18+ and bash, nothing to install):

| Script | Does |
| --- | --- |
| `repo-files.mjs` | The plan: the main checkout and each linked worktree, where each lands on the box, sizes before and after, what is left out. `--list0 PATH`: the files of one checkout for `tar`. Names and sizes only, never contents. |
| `history.mjs` | Stages the Claude Code and Codex sessions of those paths with every path rewritten to the box path. Prints counts and session ids, never contents. |
| `deps.sh` | Runs on the box: detects the toolchain, installs missing runtimes and the dependencies, runs an obvious build. |

What goes over:

- All of the main checkout's `.git` (branches, tags, stashes, unpushed commits, the index so staged changes stay staged, each worktree's own HEAD and index), every tracked file, and every untracked file git does not ignore, in the main checkout and in each linked worktree.
- **Never build output or dependencies**, even when the repo forgot to ignore them: `node_modules`, `target`, `dist`, `build`, `out`, `.next`, `.nuxt`, `.svelte-kit`, `.turbo`, `.cache`, `coverage`, `__pycache__`, `.venv`, `venv`, `.tox`, `.mypy_cache`, `.pytest_cache`, `.gradle`, `bazel-*`, `*.egg-info`, `*.o`, `*.so`, `*.pyc`, `*.class`, ... (the full list is `EXCLUDED_DIRS` and `EXCLUDED_FILES` in `repo-files.mjs`). Files git ignores stay too. A **tracked** file always goes, even under such a name, so `git status` matches. `--keep NAME` copies an excluded name anyway, for a repo whose source really lives in, say, `build/` (pass it to every `repo-files.mjs` run, step 1 and step 3, through `KEEP`). It does not bring back an untracked `.env`: those stay behind (step 7 lists them).
- Claude Code and Codex conversations for the repo and its worktrees (on by default, the user can opt out).

Not moved: `.env` files that are not committed, credentials stored outside the repo (git credential helpers, gh, cloud, API keys in your environment), other local tools and config, other repos. A `.env` that is committed or staged is in `.git` and goes with it. Everything inside `.git` goes, including `.git/config` and so a remote URL with a token embedded in it (`https://x-access-token:TOKEN@...`); and only `.env`-named untracked files are held back, so an untracked `.npmrc` with a token, a `*.pem` or a `secrets.yaml` that git does not ignore goes too.

**Never read, print or paste a credential value yourself**: not a `.env`, not `gh auth token`, not `echo $SOME_KEY`.

Before starting, tell the user plainly:

- **git push/pull from the box will not work until they set up credentials there** (for example `instabox ssh <box>` then `gh auth login`; org Secrets cover HTTP API keys only, so git sign-in is set up separately).
- **The copied conversation history may contain secrets they pasted earlier** (tokens, keys, passwords). It goes by default; ask whether to skip it (or only Codex / only Claude Code).
- Their local copy stays as it is, and nothing keeps the two in sync afterwards.

## 1. The plan

Run with **bash**, anywhere inside the repo or one of its worktrees:

```bash
export MSYS2_ARG_CONV_EXCL=/data/                 # Git Bash on Windows: keep box paths as they are
instabox whoami                                   # signed in? otherwise: instabox login
S=~/.claude/skills/instabox-move-repo/scripts     # or ~/.agents/skills/instabox-move-repo/scripts: wherever this file is
W=$(mktemp -d)
node "$S/repo-files.mjs"                          # the plan, for you and the user
```

It always plans the **main checkout plus its linked worktrees** (from `git worktree list`), even when run from inside a worktree: a worktree alone is half a repo. For each it shows the branch (or detached HEAD), uncommitted changes, locked state, where it lands, and the sizes:

- `before`: everything in the directory on disk, and what "`.git` plus every file git does not ignore" would be.
- `left out`: build output and dependencies git does not ignore, biggest first, and `.env` files.
- `after`: what is actually sent.

Where things land: the main checkout in `/data/workspace/<repo-name>` (`/data` is the box's persistent disk; HOME is `/data/home`); a worktree inside it (such as `.claude/worktrees/<name>`) at the same relative path; any other worktree in `/data/workspace/<repo-name>.worktrees/<its directory name>`. Pass `--dest /data/workspace/<other>` if the user wants another name. Prunable worktrees (directory gone) are listed as not moved and stay behind.

Show the user the plan in short: the worktrees with their sizes and state, the total sent, the biggest things left out, the `.env` files. If there are worktrees, ask which to leave behind (in Claude Code, AskUserQuestion with multiSelect); each one left behind is a `--skip-worktree PATH`. Ask about the history (above). Then write the final plan:

```bash
SKIP=()            # one --skip-worktree per worktree the user unchecked: SKIP+=(--skip-worktree /path/to/it)
KEEP=()            # one --keep per excluded name the user wants copied anyway: KEEP+=(--keep build)
node "$S/repo-files.mjs" "${SKIP[@]}" "${KEEP[@]}" --json > "$W/plan.json"
DEST=$(jq -r .main.box "$W/plan.json" | tr -d '\r')   # tr: Windows jq.exe ends lines in CRLF
jq -r '.totals' "$W/plan.json"                    # sendBytes must fit well inside /data: instabox usage
```

Submodules: their history comes along inside `.git/modules`; run `git submodule update --init` on the box. Uncommitted changes inside a submodule, and an untracked nested repo's files, are not copied. A bare repo with worktrees is refused: move its worktrees one by one by hand.

## 2. Create the box

```bash
instabox ls                                       # pick a box name that is not taken
BOX=<box>
instabox create --name "$BOX" --meta repo="$(basename "$DEST")"
```

Box names are lowercase letters, digits and `-`. The box gets the default size, 4 vCPU / 8 GB (the instabox skill's Sizes lists the others a plan offers). The default template (`agent-browser`, shown as standard in the dashboard) has git, Node.js 22 (npm, pnpm, Yarn), Bun, Python (uv), Go, Rust, a C toolchain, Docker and a desktop with Chromium. This box is meant to stay; it pauses itself after 30 idle minutes. The `repo=` label can match a user's existing Vault selectors (the Vault is legacy and will be retired; never save credentials there); it does not select org Secrets. Without `--secrets` the box still gets such existing Vault items. Opt into org Secrets explicitly with `--secrets NAME,NAME`. Use `--no-vault --secrets none` when neither store should deliver credentials.

## 3. Copy the repo and its worktrees

The main checkout first (it carries `.git`), then each worktree, each as its own `tar` stream:

```bash
export COPYFILE_DISABLE=1                                   # macOS tar: no ._ AppleDouble files
X='tar -xzf - --warning=no-unknown-keyword'                 # the box runs GNU tar
jq -r '.main, (.worktrees[] | select(.move)) | [.src, .box] | @tsv' "$W/plan.json" | tr -d '\r' |
while IFS=$'\t' read -r src box; do
  echo "== $src -> $box"
  node "$S/repo-files.mjs" --list0 "$src" "${SKIP[@]}" "${KEEP[@]}" </dev/null |
    tar -C "$src" --null --no-recursion -T - -czf - |
    instabox ssh "$BOX" -- "mkdir -p '$box' && $X -C '$box'"
done
```

Then point the worktrees at their new places (each worktree's `.git` file and `.git/worktrees/<id>/gitdir` still name the local paths; `git worktree repair` with the new paths rewrites both sides):

```bash
WTS=$(jq -r '[.worktrees[] | select(.move) | .box] | join(" ")' "$W/plan.json" | tr -d '\r')
[ -z "$WTS" ] || instabox ssh "$BOX" -- "cd '$DEST' && git worktree repair $WTS"
```

Box paths contain only letters, digits and `._-/`, so they are safe unquoted there.

Check that every checkout has the same state, and the same worktrees:

```bash
jq -r '.main, (.worktrees[] | select(.move)) | [.src, .box] | @tsv' "$W/plan.json" | tr -d '\r' |
while IFS=$'\t' read -r src box; do
  echo "== $box"
  diff <(cd "$src" && { git status --porcelain | sort; git rev-parse HEAD; }) \
       <(instabox exec "$BOX" --cwd "$box" -- 'git status --porcelain | sort; git rev-parse HEAD' </dev/null)
done
git worktree list; instabox exec "$BOX" --cwd "$DEST" -- git worktree list
```

The only allowed differences are `<` lines starting with `??` for what the plan left out (a build directory, an untracked `.env`, or a whole `?? dir/` that held only those), and ` M <submodule>` for a submodule with uncommitted changes inside it (those are not copied: note it for step 7). A name passed with `--keep` must not show up as a `??` difference: it was meant to go. HEADs must match, and the box's `git worktree list` must show the same branches, detached HEADs and `locked` marks at the box paths, without the worktrees left behind. Anything else: stop and look before going on.

## Steps 4–7 (history, deps, verify, report)

Continue with [references/history-deps-and-report.md](references/history-deps-and-report.md) for:
- Step 4: Migrating Claude Code & Codex session history (`$S/history.mjs`)
- Step 5: Installing dependencies (`$S/deps.sh` over SSH)
- Step 6: Verifying `git status` & `HEAD` did not change
- Step 7: Reporting box paths, `.env` left behind, and resume commands
