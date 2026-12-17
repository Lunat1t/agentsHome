## Guardrails

- Change visible text and decorative elements only. Do not touch logic, data, colors, spacing tokens or layout structure. The exceptions are chart scaffolding under U15, which may be thinned or lightened, and U17 to U20 when `--surface` is on.
- If the project already has tokens (Tailwind theme, CSS variables, a design-system package), fix toward those and not toward the fallback values in `references/tokens.md`.
- Never change a screen that has nothing to cut. See the verdict in step 3.
- When you delete an element, delete what existed only for it: its now-empty wrapper, a wrapper left holding a single child it only grouped, the margin or gap, the import or variable nothing else uses.
- Never delete `aria-label`, `alt`, `title` on icon buttons, or screen-reader-only text. If cut visible text was the only accessible name, move it into `aria-label`.
- A form field keeps a visible label tied to its input (`for` and `id`, or a wrapping `<label>`). Never swap it for a placeholder or an `aria-label`.
- Text that comes from data, props, i18n files or a CMS: edit it at its source (the translation file, the fixture) or report it, don't hard-code a replacement in the component.
- Claims you cannot verify from the code (customer counts, uptime, ratings, testimonials, customer logos): do not delete or rewrite them. List each as a task.
- If a flagged case earns its place (real state, real order, legal text), keep it and say why in the report.

## Taste file

If `.unslop-ui/taste.md` exists in the project, read it before step 1. It is the owner's list of what they want gone, and it wins over your own judgment of what is a tell.

- **Bans.** Each bullet under `## Bans` is one more tell, fixed with the same rule as the UI rules: delete first, rewrite only from what the source shows. Three have a counter rule and a fixed id: exclamation marks (**T1**), uppercase text anywhere, not only eyebrows (**T2**) and middle dots or bullets that stand alone (**T3**, a chain is U6). Any other bullet you find by reading and number T4, T5 in order. Emoji, em dashes and gradients already have U11, unslop 13 and U17, so a ban on them needs no new id.
- **Keep.** Each bullet under `## Keep` names something never to cut or rewrite, such as a badge, a brand name or legal text. List it under "Kept on purpose" when it would have been a hit.

A taste file never overrides the guardrails above. A ban on uppercase does not delete an `aria-label`, a visible form label or text that renders from real state. With no taste file, T1 to T3 do not run. See [references/taste-example.md](references/taste-example.md) for the format.

## Procedure

Copy this checklist and track it:

```
- [ ] 1. Count: python3 ${CLAUDE_SKILL_DIR}/scripts/count_tells.py [--surface] <target>   (${CLAUDE_SKILL_DIR} is this file's folder; run it from the project root so it finds .unslop-ui/taste.md)
- [ ] 2. Read every visible string and decorative element; tag each problem with U1-U20, a T number from the taste file, or an unslop rule number
- [ ] 3. Verdict: heavy, light or none
- [ ] 4. Edit
- [ ] 5. Count again with the same command
- [ ] 6. Review the result
- [ ] 7. Report
```

**Count.** The counter is a regex heuristic. It finds candidates and gives a before/after number. It cannot see U3, U4, U5, U7, U8 or U14, which need reading, and it sees only the common code forms of U12, U13, U15 and U16. For U11 it counts emojis and Tailwind-style icon tiles, not icons in other markup. With `--surface` it also counts U17 to U20; it cannot tell a hue-to-hue gradient from a tone shift inside one neutral. It flags legitimate cases too. A count above 0 after editing is fine when every remaining hit is one you kept on purpose. Never delete something legitimate to reach 0. Your reading in step 2 is the real check.

**Verdict**, from the count and your reading:

- **Heavy.** Tells in most of the rules, or the same tell repeated across the screen. Work through every rule.
- **Light.** A few tells. Fix only those. Leave everything else exactly as it is.
- **None.** The counter finds nothing, or only legitimate cases, and reading finds nothing that earns a cut. Say so, edit nothing, and name at most two optional refinements. A clean screen is a result, not a failure.

**Review.** The counter cannot check the reading rules or any guardrail, so read your diff and the edited files once more before reporting:

- Every subtitle, caption, helper text and label still on the screen: does it pass U3, U4, U5 and U7?
- Every string you wrote: is each fact in it in the source, and is it inside the length limit?
- Every deletion: is there an empty wrapper, a wrapper with one child, a leftover margin or an unused import?
- Every input still has its visible label, and every icon button still has a name.
- Nothing outside the scope changed: logic, data, layout, and without `--surface` no styling.

If you can render the screen (a dev server is running, or you have browser tools), look at it: a hole where an element was, or a row with one item left, is a leftover to fix. Fix what you find, then count again.

**Report.** The table, then up to three lists, and nothing else. Rows for rules the counter covers use its numbers, the others use your own count from step 2. Kept is how many of the After hits you left on purpose.

| Rule | Before | After | Kept |
|---|---|---|---|
| U1 eyebrow | 6 | 0 | |
| U4 botsplaining | 5 | 0 | |
| U10 status dot | 3 | 1 | 1 |
| unslop 13 em dash | 4 | 0 | |

Skip a list that has nothing in it.

**Rewritten.** Every string you wrote, old and new, with its rule. This is the part the owner has to check. Do not list deletions, the diff shows them.

```
"Finance. Simplified. Finally." → "Manage your team's money" (U8)
```

**Kept on purpose.** One line each, with the reason.

**Tasks.** Anything you found but did not edit (text from a CMS, a claim you cannot verify, a decision that is the owner's), each with its fix:

```
- [ ] src/i18n/en.json:42  U3 subtitle "Understand your data better": remove or replace with a fact
```
