---
name: last30days
description: "Research what people say about any topic in the last 30 days across Reddit, X, YouTube, TikTok, HN, Polymarket, GitHub, and web."
---

# last30days v3.26.0

Research any topic from the last 30 days using the bundled Python engine (`scripts/last30days.py`), optionally supplemented by WebSearch.

## Mandatory contract

1. **Always run `scripts/last30days.py`** — never answer from WebSearch alone or invent stats.
2. **Use `SKILL_DIR` = directory of this `SKILL.md`** (`/home/bah/agent-home/skills/last30days`).
3. **Output format:** start line 1 with the engine badge `🌐 last30days v{VERSION} · synced {YYYY-MM-DD}`, keep bold-lead-in paragraphs (`What I learned:` for general queries), keep the emoji-tree footer, and **never** append a trailing `Sources:` / `References:` block (LAW 1). Read [references/output-contract-and-laws.md](references/output-contract-and-laws.md) before emitting output.

## Runtime preflight (Python 3.12+)

```bash
LAST30DAYS_PYTHON=""
for py in python3.14 python3.13 python3.12 python3; do
  if command -v "$py" >/dev/null 2>&1 && "$py" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3,12) else 1)'; then
    LAST30DAYS_PYTHON="$py"; break
  fi
done
if [ -z "$LAST30DAYS_PYTHON" ] && command -v uv >/dev/null 2>&1; then
  LAST30DAYS_PYTHON="$(uv python find '>=3.12' 2>/dev/null || (uv python install 3.12 >/dev/null 2>&1 && uv python find '>=3.12'))"
fi
```

## Quick execution flow

1. **First run / setup check:** if unconfigured or user runs `setup`/`--diagnose`, see [references/setup-wizard.md](references/setup-wizard.md).
2. **Query resolution & planning:** parse intent (general, comparison, news, person, product, discover), run query-quality pre-flight, and resolve `--x-handle`, `--subreddits`, `--github-user`, `--github-repo`, `--trustpilot-domain`, or `--plan` file. Full steps in [references/query-resolution.md](references/query-resolution.md). If WebSearch is unavailable on the host, pass `--auto-resolve`.
3. **Run the engine (with explicit `timeout`, foreground):**

```bash
SKILL_DIR="/home/bah/agent-home/skills/last30days"
LAST30DAYS_MEMORY_DIR="${LAST30DAYS_MEMORY_DIR:-$HOME/Documents/Last30Days}"
timeout 240 "${LAST30DAYS_PYTHON}" "${SKILL_DIR}/scripts/last30days.py" $ARGUMENTS --emit=compact --save-dir="${LAST30DAYS_MEMORY_DIR}" --save-suffix=v3
```

   - For `--discover`: see the 3-leg protocol in [references/discover-protocol.md](references/discover-protocol.md).
   - If passing `--plan`, write JSON via `mktemp` (`cat >| "$QUERY_PLAN_FILE" <<'PLAN_EOF'`) directly in shell (never wrapped in `bash -lc '...'`).
4. **Synthesize & deliver:** supplement with WebSearch if needed, then follow [references/synthesis-and-templates.md](references/synthesis-and-templates.md). For HTML brief export, see [references/save-html-brief.md](references/save-html-brief.md).

## References

- [references/output-contract-and-laws.md](references/output-contract-and-laws.md) — Badge & 11 output LAWs
- [references/query-resolution.md](references/query-resolution.md) — Intent parsing, pre-flight resolution, query plans
- [references/synthesis-and-templates.md](references/synthesis-and-templates.md) — Synthesis templates, comparison mode, context memory
- [references/discover-protocol.md](references/discover-protocol.md) — 3-leg `--discover` protocol
- [references/setup-wizard.md](references/setup-wizard.md) — First-run setup wizard & `--diagnose`
- [references/save-html-brief.md](references/save-html-brief.md) — Shareable HTML briefing export
- [references/security-and-permissions.md](references/security-and-permissions.md) — Network endpoints, credentials, privacy boundaries
