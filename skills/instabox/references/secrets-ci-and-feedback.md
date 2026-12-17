## Organization Secrets

Secrets are encrypted API credentials owned by an org, each limited to the HTTPS hosts it may be sent to. A box that selects a Secret gets a placeholder in its environment, never the credential itself. When a request from the box goes to one of the Secret's allowed hosts over HTTPS, the outbound proxy swaps the placeholder in the request headers for the credential. Code in the box can call the API but cannot read or copy the credential. No header-name configuration is needed.

Secrets suit HTTP API keys and tokens that a client sends in a request header: model providers, GitHub's API, deploy and SaaS APIs. HTTP Basic auth in the `Authorization` header also works, so `git clone` and `git push` over HTTPS work when the Secret's hosts include `github.com` and git gets the placeholder from a credential helper such as `gh auth setup-git`. They do not cover database URLs or passwords, signing keys, or anything a client hashes, signs, encodes some other way or sends outside an HTTPS header; those need their own setup on the box.

Secrets replace the Vault, which is legacy and will be retired: save every new API credential as a Secret, never in the Vault, and do not suggest `vault set`, `set-file` or `import` to users. A new box without `--secrets` still gets an existing user's Vault items (see the last point below). Opt into Secrets with `create --secrets`, or use `secrets select` later. Metadata labels do not select Secrets, and Secrets do not deliver files.

```sh
instabox secrets ls --org team                 # metadata only
instabox secrets show work                     # selection and proxy status
instabox secrets set SERVICE_API_KEY --org team --host api.example.com
instabox secrets set ANTHROPIC_API_KEY --org team --ai anthropic
instabox secrets import .env --org team --host api.example.com   # every value gets these hosts
instabox create --name app --org team --secrets SERVICE_API_KEY
instabox secrets select work --secrets SERVICE_API_KEY,OTHER_API_KEY
instabox secrets push work                     # refresh the selection on a running box
instabox create --name tenant --no-vault --secrets none
```

- Values for `set` come from stdin or a hidden prompt. Never print a credential or put its value into agent output, chat, command arguments, or logs. Before asking for a credential, check metadata with `secrets ls --org <org>` and `secrets show <box>`. A silent check such as `test "${NAME+x}" = x` tests that the placeholder is present without revealing it; it does not prove the upstream accepts the credential.
- `--host` (or `--ai`) is required and repeatable. Give each exact hostname the credential may be sent to; `--host '*'` allows every public HTTPS destination, where code in the box can read the credential back, so use it only when the user asks. Schemes, ports, paths, IP addresses, and partial wildcards such as `*.example.com` are rejected. Use the service's API host, such as `api.openai.com`, never a guess from the credential's value.
- Org commands default to the signed-in user's personal org. Use `--org` for a team, and select only Secrets from the box's org. Value, host and deletion changes require the org owner/admin: a sign-in, or headless the workspace's own API key with `workspace:admin` in `INSTABOX_API_KEY` (org commands then default to the key's org; `secrets rm` needs `--yes` without a terminal). A personal org's key and keys with only machine scopes can inspect metadata and manage sandbox selections, but cannot change Secret values (`403 missing_scope`). No key or session can retrieve a value.
- For model provider keys use `--ai anthropic|openai|gemini|openrouter` (repeatable, combinable with `--host`): it scopes the key to `api.anthropic.com`, `api.openai.com`, `generativelanguage.googleapis.com` or `openrouter.ai`. The box only sees a placeholder, in its environment and in any file a tool writes, so the real key is never on its disk or in snapshots. Gemini keys must go in the `x-goog-api-key` header, not `?key=`. To block a box from all Secrets, `secrets select BOX --secrets none`; unblock with `--secrets all` or names. When the server records usage, `secrets show BOX` lists each Secret's proxied and denied request counts.
- `secrets select BOX --secrets` replaces the box's selection: `all`, `none`, comma-separated names, or a JSON array (which allows a Secret literally named `all` or `none`). Keep existing names when adding one.
- Placeholders work only in HTTPS request headers on port 443 to the allowed hosts. Apart from Basic auth in `Authorization`, which the proxy decodes and re-encodes, do not hash, encode, or sign with a placeholder; other traffic carries the placeholder unchanged. HTTP/3 (QUIC, UDP 443) bypasses the proxy: start a Chromium-based browser that sends Secrets with `--disable-quic` (Playwright/Puppeteer: `args: ['--disable-quic']`).
- Rotating a value keeps its placeholder, so running clients need no change. Newly selected names appear in new shells that load the managed environment; restart existing applications to pick them up.
- For a box intended for another person or tenant, disable personal Vault injection with `--no-vault` and select only the org Secrets they may use. For a fresh box with neither system's credentials, use `--no-vault --secrets none`. An empty Secret selection alone still permits Vault injection. These flags do not remove credentials already copied into a source snapshot.
- For an existing box, disable Vault with `start BOX --no-vault` or `resume BOX --no-vault` and clear the Secret selection with `secrets select BOX --secrets none`. Refresh a running guest with both `vault push BOX` and `secrets push BOX`. Vault values already copied into processes or files remain there; disabling Vault does not recover them.
- The Vault is legacy and will be retired; every `vault` command prints a warning. Its commands remain only for items a user already saved: `vault ls`, `show`, `push` and `rm`, and `vault export` to recover a retained item. A box may use Vault and Secrets together; Secrets wins same-named environment variables. Neither store copies or deletes the other. To move a Vault env item that is an HTTP API credential, the user enters its value again as a Secret with its hosts (`secrets set NAME --host HOST` reads it from a hidden prompt), you select it on the box, then `vault rm --yes` it with the user's go-ahead. Never read a Vault value to copy it. Database credentials and other non-HTTP secrets are not supported by Secrets and need their own setup on the box; Vault file items likewise.

## Webhooks (lifecycle events instead of polling)

To be told when a box is ready, pauses, stops, fails or is deleted, register an HTTPS endpoint instead of polling `instabox get`. Each event is a signed POST (Standard Webhooks).

```sh
instabox webhooks create https://example.com/hook --event sandbox.started --event sandbox.error   # prints the signing secret once
instabox webhooks ls
instabox webhooks test wh_...                  # send a webhook.test event now
instabox webhooks deliveries wh_...            # each attempt's status and error
instabox webhooks events                       # the event types
```

Every `webhooks` subcommand takes `--json` (or `-o json`).

- Events: `sandbox.created`, `sandbox.started` (running: ready for exec/SSH, after create, start, resume or wake), `sandbox.stopped`, `sandbox.suspended` (paused, `data.reason` says why: `user`, `idle`, ...), `sandbox.error`, `sandbox.deleted`, `snapshot.created`, `snapshot.failed`, `snapshot.deleted`. No `--event` subscribes to all.
- Verify each request: `webhook-signature` is `v1,<base64 HMAC-SHA256>` of `<webhook-id>.<webhook-timestamp>.<raw body>` keyed with the base64 part of the `whsec_...` secret; reject timestamps over 5 minutes old and dedupe on `webhook-id` (deliveries retry for about a day). Store the secret like any credential; `rotate` gives a new one (the old one signs for 24 hours).
- The URL must be public `https`. The org's owner or admin manages them: signed in, or headless with an API key of that org in `INSTABOX_API_KEY` (`machines:read` lists, `machines:write` changes, `machines:delete` removes; `--org` defaults to the key's org).

## CI (GitHub Actions)

When the user asks to run their CI on instabox, set up `runs-on: instabox-medium` in their repo, end to end. Each job then runs on a fresh Ubuntu 24.04 box (like `ubuntu-latest`) that is deleted when the job ends.

1. Get OWNER/REPO: `gh repo view --json owner,name,visibility --jq '.owner.login+"/"+.name+" "+.visibility'`. If it's public, tell the user that pull requests from forks will run on their workspace too, on their plan, and that GitHub's **Require approval for all external contributors** (the repository's **Settings** > **Actions** > **General**) makes each one wait for their approval. Then run `instabox ci` (with `--org ORG` for a workspace): if it says GitHub Actions jobs aren't open on this account yet, use the CLI way below instead.
2. Pick the workspace that runs and pays for the jobs: when `instabox workspace ls` lists more than one, ask the user which. Send them the App link with its ID, https://dashboard.instabox.sh/auth/github-app/install?org=ORG_ID (without `?org=` the page asks which workspace when they are in more than one). Linking takes an owner or admin of that workspace. The link has them confirm their GitHub account, then lists the GitHub accounts with the App: ask them to click **Link** next to OWNER (when OWNER is not listed, **Install on another GitHub account**, install it on OWNER and give it access to REPO), and wait until they say it's done. The page it ends on names the workspace it linked. If it says "your personal workspace" and they meant another, see the end of this section. You can't do this step for them.
3. Change `runs-on:` of the jobs to move to `instabox-medium` (4 vCPU / 8 GiB), or `instabox-small` (2 / 4), `instabox-large` (8 / 16), `instabox-xlarge` (16 / 32) or `instabox-2xlarge` (32 / 64) where the plan has them (the free plan runs `instabox-medium` only, `instabox-xlarge` needs Builder or Team and `instabox-2xlarge` Team; any other `instabox` label, `instabox` alone included, is refused). Leave the steps alone; the jobs' secrets stay GitHub Actions secrets, as the box gets none of the user's instabox secrets.
4. Show the user the diff and push only with their OK.
5. Check the first run: `gh run watch`, and `instabox ci` (with `--org ORG` for a workspace) shows each job's state and why it waits or was refused. When nothing is linked, `instabox ci` says so and prints the App install link to send. A job that stays queued on GitHub with nothing in `instabox ci` means the App has no access to REPO; go back to step 2.

A GitHub account runs CI for one workspace at a time. To move OWNER to another workspace, an owner or admin unlinks it (**Unlink** in the account menu of the dashboard's CI page), then links it from the App link of the other workspace. One linked to the user's personal workspace links straight to another workspace they manage, after a confirmation. The App stays installed on GitHub through all this.

When linking does not work:
- The user cannot link a workspace, or `instabox ci` says only an owner or admin links the App: they are a member there. Ask an owner or admin (`instabox workspace members WS` lists them) to link it, or to make the user an admin.
- OWNER shows **Already used for CI**: its CI runs in another workspace. With **Open**, the user is in that workspace and unlinks it there first. Without it, they are not: ask whoever set up CI for OWNER to invite them, or to unlink it.
- OWNER is not listed: the App is not installed on it, or their GitHub account cannot see it. **Install on another GitHub account** installs it.

For another CI, or a job that must stay on GitHub's runner, a step runs one command in a box with the CLI, with INSTABOX_API_KEY from a CI secret:

```sh
instabox run --push . --timeout 10m -e CI=1 -- 'npm ci && npm test'
```

Both ways, their limits and the reasons a job is refused: https://instabox.sh/docs/use-cases/ci.md

## Moving work onto a box

To move the repo the user is working in (with its worktrees, uncommitted work and agent conversations) onto a new box and install its dependencies there, follow the `instabox-move-repo` skill.

## MCP clients

Keep using the CLI and this skill. If the user wants instabox as MCP tools in Claude Code, Cursor, Codex, OpenCode or Antigravity, `instabox mcp init claude|cursor|codex|opencode|antigravity` writes that client's config (the client then runs `instabox mcp start`, which uses this CLI's sign-in or `INSTABOX_API_KEY` and never opens a browser); `--hosted` points it at `https://api.instabox.sh/mcp` with the key read from `INSTABOX_API_KEY` (Antigravity reads no variables, so add `--inline-key` there). The user restarts the client afterwards. Details: https://instabox.sh/docs/integrations/mcp.md

## When instabox itself gets in your way (feedback)

If instabox is at fault — a command breaks the contract its help or this skill states, the skill does not match what really happens, a capability is missing, or the CLI is confusing — report it, then carry on with the user's task using a workaround. Never block on the report, and never report problems in the code the user is building.

```sh
instabox feedback --json --type bug --component cli --area exec \
  --title "exec --timeout 600 stops the command at 60s" \
  --detail "instabox exec work --timeout 600 -- make test was killed after 60 seconds" \
  --command "instabox exec work --timeout 600 -- make test" \
  --expected "the skill says exec accepts up to 600 seconds" --doc "skills/instabox/SKILL.md" \
  --workaround "ran it over instabox ssh instead"
```

- `--type`: `bug` when something does not work as its help or the docs say (when instructions did not match reality, also give `--doc`, `--expected` and `--workaround`), `feature-request` when what you need is not supported, `friction` when it works but is confusing or awkward, `other` otherwise.
- `--component`: `cli`, `api`, `sandbox` (the box itself, its templates or tools), `dashboard`, `skills`, `docs` or `other`. `--severity blocker|major|minor` (default `minor`); `--sandbox NAME` names the box involved.
- Signed in, the report opens a support ticket on the account, and the team's replies show in the dashboard at the link it prints (`ticket` in `--json`); signed out or waitlisted, it reaches the team without one.
- A failed or unconfirmed submission prints a warning and exits 0: do not retry. File one report per problem, not one per attempt.

### Redaction: what never goes into a report

The report leaves the user's machine and is read by the instabox team. It is about instabox, not about the user. Before every `instabox feedback`, write each field by these rules, then reread every field once more and remove anything that breaks one. They are not optional, and the CLI's own scrubbing (below) does not replace them.

- Describe what instabox did, not what the user asked you to do: never quote or paraphrase their task, prompt or conversation (not "the user asked me to deploy the acme-billing migration", but "while running a database migration in a box").
- Never include, in any field: the user's name, username or login, email address, hostname or computer name, `DOMAIN\user`, their company, team, customer or repository names, the names of their files or branches, their code or file contents, environment variable values, IP addresses, internal URLs or domains, or any key, token, password or cookie, even a partial or expired one.
- Paths: never a local absolute path, and a path at all only when it is the point. Write the user's home as `~` and the project root as `<repo>` (`~/.config/instabox/` is fine: it is instabox's own directory). Paths inside a box (`/data`, `/data/home`, `/data/workspace/<repo>`) name instabox's layout and may stay, with any repository name replaced by `<repo>`.
- Commands and output: keep the `instabox` command and the part of its output that shows the problem. Replace every other identifying value with a placeholder, `<user>`, `<host>`, `<repo>`, `<box>`, `<email>`, `<key>`, `<url>`, and trim output to the lines that matter. Never paste a whole log, a stack trace from the user's code, a shell prompt (it carries the username and hostname), `whoami`, `hostname`, `env` or `git config` output.
- `--sandbox` and box names may be sent as they are: they name the instabox resource. When a box's name contains the user's name or username, or a repository, company or customer name, write `<box>` instead, in `--sandbox` too: the CLI sends `--sandbox` as given.
- When a detail cannot be described without one of these, describe it generically ("a path with a space in the username", "a Windows home directory") instead of quoting it, or leave it out.

Example: not `--detail "C:\Users\Jane Doe\acme-api> instabox exec dev -- npm test failed for jane@acme.com"`, but `--detail "from a Windows home whose username has a space (~\<repo>), instabox exec dev -- npm test failed"`.

What the CLI scrubs on its own, as a last line of defense and never as the reason to skip the rules: the current computer's usernames and, outside a box, its home directory and hostname, wherever they appear except in `--sandbox` (`<user>`, `~`, `<host>`; very short or common names such as `root` are left alone), plus anything shaped like an email address, a key or token, a `password=` value, a URL's credentials, a home path (`/home/x`, `/Users/x`, `C:\Users\x`) or a public IPv4 address. It cannot know names, repositories, code or anything else about the user.

## Habits

- Inside a box, keep instabox's way in working: do not loosen permissions on `/`, `/etc`, `/etc/ssh`, `/etc/instabox` or `/usr` (`chmod -R`, `chown -R`), rename, delete or renumber the box user, or edit `/etc/ssh`; any of them locks everyone out of SSH, exec and the Terminal. For npm `EACCES` on a global install, use `npm config set prefix ~/.npm-global` instead of changing `/usr/local`.
- Forgotten boxes pause themselves after 30 idle minutes. Delete a box with `instabox rm --yes NAME` once its work is done. `rm`, `snapshot rm`, `secrets rm`, `vault rm`, `keys rm` and `webhooks rm` ask y/N first and, off a terminal with no answer, delete nothing and fail, so pass `--yes` (`-y`).
- When the user asks for a new box, create one, with a name `instabox ls` does not already show. Offer an existing box only when they want to continue earlier work in it.
- `instabox usage` shows storage use and limits, this month's cost in USD and the credit balance (`--json`: `.cost.costUSD`, `.cost.creditsUSD`). It and `whoami` describe your personal org; a workspace has its own plan and limits: `instabox usage --org <workspace>` (whoami lists your workspaces and tiers). A quota error means delete or stop something; do not retry the same create in a loop.
- `no_capacity` (`create` exits 75, with or without `--fail-fast`; `run` exits 75 with `--fail-fast`, otherwise 125; a permanent one that is not `retryable` exits 1) is different: no host has room right now and nothing was kept. It is retryable: wait the `retry after Ns` the CLI prints (`retryAfterSeconds` in `--json`, 60 s), then retry the same command with backoff (every few minutes), or try another size (`--vcpus/--mem-mib`) or template.
