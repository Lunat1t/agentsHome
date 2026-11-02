---
name: galaxy-idea-tournament
description: Run an eight-agent adversarial tournament for a Galaxy question or idea, with attacks, judging, a surviving proposal, and token-usage analysis. Use for competing viewpoints; not ordinary single-answer questions.
---

# Galaxy idea tournament

Use this skill to test a question against genuinely different approaches and return only ideas that survive serious criticism. Seek truth, not agreement with the user or a satisfying winner. Agents may reject the user's premise, and the final verdict may be that no proposal survives. Disagreement must follow from arguments and evidence; do not manufacture conflict when evidence strongly favors one answer.

## Set up

1. Restate the user's exact question, intended outcome, constraints, and what would count as a useful answer. Treat the user's proposed answer or framing as a hypothesis to challenge, not a criterion for winning. If a missing constraint would change the outcome, ask once; otherwise state a reasonable assumption.
2. Recruit exactly eight independent contender agents for every tournament. Give each a distinct reasoning mandate: first principles, empirical skeptic, failure and misuse analysis, user-value advocate, implementation realist, systems thinker, historical analogist, and radical alternative finder. Assign the mandates before seeing any answers. Each agent must defend its own thesis and name a plausible condition under which that thesis is wrong; it may recommend doing nothing. Prefer substantively competing proposals over cosmetic variants, but never demand an indefensible position merely for variety. Keep the same question and constraints for all eight.
3. Brief each contender independently, without other contenders' answers. The coordinating agent is the judge; do not spawn a ninth judge agent. Respect concurrency limits and run entrants in waves if necessary, but still use eight real contender agents. If eight independent agents cannot be run, explain the limitation and do not present a smaller or simulated bracket as the requested tournament.
4. At the start, note which reliable token counters the environment exposes. Where available, record input, output, and total tokens for each contender and the coordinating judge across the opening, attack, rebuttal, revision, and synthesis phases. Never ask agents to guess their own token counts.

## Bracket

1. Collect a short opening proposal from every contender: a falsifiable central claim, reasoning, evidence versus assumptions, strongest anticipated objection, and a practical test. If two proposals are effectively identical, ask those agents to sharpen their genuine disagreement or identify precisely where they agree before the bracket begins.
2. Seed and pair entrants before evaluating their answers. For each match, exchange the two proposals. Each side first states the opponent's strongest point, then attacks at least one decisive assumption, causal link, or feasibility claim with a concrete counterexample, failure mode, or contrary evidence. Each side asks one question whose answer could change the verdict. Give both sides the opponent's attack and question; require a direct answer, an explicit concession where warranted, and a revised claim. Do not accept generic praise, vague objections, or repeated opening statements as a debate.
3. As the coordinating judge, score both sides against the same stated criteria: fit to the user's actual goal, quality of evidence, survival under the strongest critique, feasibility, and clarity about uncertainty. Penalize evasion, invented evidence, and unsupported certainty. The user's preference is a constraint only when explicitly stated as such; it is not evidence that their favored idea works. Explain the decisive issue and what evidence would reverse the verdict. Advance a combined proposal only when its parts are compatible and the combination survives the same scrutiny. If neither side clears a reasonable evidentiary bar, mark the match as having no defensible winner and carry that finding forward rather than inventing a champion.
4. Run quarterfinals, semifinals, and a final for proposals that survive. Before each next match, let the winner revise its proposal using the strongest surviving objection and valuable insight from the loser. Preserve the origin of those changes. A revision must answer the objection, not merely soften the wording. Do not let a winning label erase an unresolved flaw.

## Result

Give the user:

- The surviving proposal, if any, with the reason it survived and the next concrete step. If none survives, say so plainly and identify the cheapest decisive test.
- A compact bracket showing each matchup, winner, and decisive objection.
- Valuable ideas from eliminated contenders that improve or qualify the winner.
- The strongest objection to the final verdict and the judge's answer; distinguish a real resolution from an unresolved dispute.
- Open uncertainties, falsification tests, and any claim that needs an external source or experiment. Separate observed facts, sourced claims, and hypotheses.
- A token-usage analysis: report measured input, output, and total tokens by agent and for the judge when available; sum them into a tournament total and identify the most expensive phase or match when the counters support it. Explain what work consumed the tokens and whether it changed the outcome. If only partial counters exist, label the measured scope and leave the rest unknown. If no counters are exposed, state that exact token use is unavailable and give a qualitative cost analysis without invented numbers. Do not equate token counts with billed cost unless billing data is actually available.

For Galaxy product work, honor the current product direction in `notes/product-direction.md`, `notes/core-architecture.md`, and `notes/context-retirement.md`. The retired repository-context system is out of scope without a new explicit owner decision. Consult relevant Galaxy memories or vault notes when useful, and show their provenance and status. Never turn an agent's tournament opinion into a confirmed memory. If the user asks to save the result, store it through the existing memory or Markdown-vault workflow with source, uncertainty, losing alternatives, and correction history intact.

Keep the number of agent turns proportional to the question. Stop after the planned final and one synthesis; do not create an endless debate or claim consensus where there is none.
