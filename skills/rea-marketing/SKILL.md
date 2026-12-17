---
name: rea-marketing
description: "Reverse-engineer a brand's holiday marketing (ads, collabs, offers, sales) into a two-part teardown using treg or web/browser templates."
---

# REA marketing

Brand(s) + a holiday in; a two-part teardown out.

- **Part 1 · What the marketing team did.** Per channel: what ran, in which week, at what estimated budget; what the content says and how viral posts were made; every other strategy and move.
- **Part 2 · Did it work.** Real sales numbers plus estimated sales by channel, set against spend, ending in one verdict: `worked`, `mixed`, `didn't work`, or `too early to call`.

## Tooling & safety rule (treg fallback)

- Use `treg` tools only if already connected (`mcp__treg__call`, `catalog_get`, `catalog_search`, or an already authenticated `treg` CLI).
- **If `treg` is NOT connected:** do **not** fetch `https://treg.to/llms.txt`, do **not** install the `treg` CLI, and do **not** create or sign into external accounts without explicit user permission.
- Instead, either ask the user whether they want to connect/fund `treg.to` (~$0.45+ per brand), or run the teardown framework as a methodology template using public web search / `agent-browser` (clearly marking unavailable ad-library or sales totals as `"not pulled / requires treg"` instead of extrapolating).

## Four principles

1. **Counts are pulled in full; only money is estimated.** Ads, posts, and moves are counted as found (never scale or extrapolate a count). Dollars (spend, sales) are market-rate estimates with low / mid / high ranges and cited rates.
2. **SEEN or INFERRED.** `SEEN` = shown in a call result or image (link it). `INFERRED` = reasoned from seen evidence (state from what). Never guess.
3. **HOLIDAY and BRAND(S) come from the user.** Never assume either.
4. **Public evidence only.** No accounts, forms, sign-ups, purchases, or contacting anyone.

## Working rules

- With `treg`: `catalog_get` before first endpoint call, quote price, respect cap (default $3/brand). Prefer free `treg.web.search` / `treg.web.extract` first.
- Save big JSON responses to files and parse with `python3 -I`; never page raw JSON through chat. Python does all math and writes CSVs (`volume_weekly.csv`, `timeline.csv`).
- **Social media collab** = any non-brand post the brand is behind or profits from (paid partnership, gifted/PR, affiliate/TikTok Shop, code/link, ambassador, creator ad).

## 0 · Setup: interview first

Before any data calls, confirm with the user (unless already given):
1. Holiday/season and country (e.g., US → `location_code 2840`, `language_code en`).
2. Brand or brands (user-named only).
3. Optional: user's own company/stage (for plays) and focus/exclusions.

Compute in Python from today's date (never hard-code a year): Day 0, baseline (`-70..-42`), ramp (`-28..-1`), peak (`0..end`), after (`+1..+14`), chart window (weeks `-12..+2`), `HOLIDAY_TERMS`, and mode (`live` vs `retro`).

| Holiday | Day 0 | Peak ends |
|---|---|---|
| Black Friday | Day after 4th Thu of Nov | Cyber Monday |
| Christmas | Dec 1 | Dec 24 |
| Singles' Day | Nov 11 | Nov 11 |
| Valentine's | Feb 1 | Feb 14 |
| Mother's Day (US) | 2nd Sun of May, -14 | That Sunday |
| Halloween | Oct 1 | Oct 31 |

## References (load on demand)

- **Data collection, spend/sales estimation & six-test verdict:** read [references/data-and-compute.md](references/data-and-compute.md)
- **Artifact layout (`report.html`), charts & pre-publish checks:** read [references/report-spec.md](references/report-spec.md)
