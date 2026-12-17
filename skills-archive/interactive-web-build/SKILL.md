---
name: interactive-web-build
description: Coordinate substantial React web pages and interactive 3D experiences across the user's projects from visual brief through implementation and review. Use for a new page, a 3D scene, or a significant interactive redesign; not for small isolated fixes.
---

# Interactive web build

Coordinate substantial web work from the user's intended outcome through a coherent, reviewable result. Avoid turning a product-sized request into a long chain of isolated UI tweaks. Use the primary agent as coordinator; keep the workflow light and bring in a specialist only for a bounded contribution that will materially help.

For complex work with independent parts or multiple repositories, also use `development-orchestrator` for task contracts, native agent launches, integration, and checkpoints. This skill supplies the web-specific design and implementation decisions; the primary agent remains the coordinator.

## Start with the outcome

1. Read the project `AGENTS.md`, inspect the relevant code and current Git state, and identify existing constraints before proposing edits. Preserve unrelated user changes.
2. Translate the request into a short delivery brief: target user, problem, primary user journey, required behavior, acceptance criteria, and known exclusions. Infer routine details from the code and context; ask only when a missing decision would materially change the product or make safe progress impossible.
3. For broad requests, first map the app's routes, core flows, data boundaries, and visible inconsistencies. Present a prioritized roadmap grouped into coherent batches. Then execute the highest-value authorized batch instead of stopping at a diagnosis or making scattered cosmetic edits. Keep the roadmap proportional to the request; do not impose a planning ceremony on a small, clear change.
4. Before coding, state the chosen batch and what observable result will count as done. Keep requirements stable during implementation; record new requests as a follow-up batch unless they reveal a real defect in the current work.

## Design and implementation

5. For a new or substantially redesigned page, use `frontend-design` to choose a specific visual direction before implementation. Ask `frontend_designer` for a focused brief only when parallel input adds value. Do not copy a reference site's assets or exact composition.
6. For React components, consult `vercel-react-best-practices`; use `vercel-composition-patterns` when designing reusable or compound components. For visual quality and accessibility review, use `web-design-guidelines`.
7. For a 3D scene, consult `threejs-react-three-fiber` first, then relevant `threejs-fundamentals`, `threejs-interaction`, or `threejs-animation` guidance. Check version-specific APIs against the installed package. Use `gsap-react` and `gsap-scrolltrigger` only when the task calls for those tools.
8. Implement by complete user journeys or vertical slices, including loading, empty, error, success, and permission states that apply. Prefer one coherent change across the necessary UI, data, and access-control layers over a surface-only patch. Avoid unrelated refactors.
9. If useful, delegate an isolated 3D scene to `implementer` with the relevant Three.js skills in its task contract, or a design breakdown to `architect`. Keep file ownership disjoint and avoid delegation for small or tightly coupled work.

## Review and handoff

10. Inspect the final diff and check that every acceptance criterion maps to an implemented behavior. For substantial changes, use `reviewer` for a read-only review. Do not add or run tests unless the user asks to test or verify the implementation. Report checks actually performed, open browser/device checks, and any remaining product decision; never imply an unverified flow works.
11. Keep 3D loading and rendering proportional to the experience. Include keyboard and touch affordances where applicable, respect reduced motion, and provide a useful fallback if WebGL is unavailable.
12. End with a compact handoff: what changed, the user-visible result, files or routes of interest, checks performed, and the next concrete step if work remains. Avoid asking the user to approve routine reversible edits already authorized.

## Suggested command prompts

These are useful entry points for the companion web-build plugin. Treat them as workflows, not rigid scripts:

- **Scout and roadmap:** "Inspect this app, map its main user journeys, identify the highest-impact problems, and propose a short prioritized roadmap. Don't edit yet."
- **Build a complete slice:** "Take the highest-priority approved slice, implement it end to end, and return with the observable result and remaining checks."
- **Batch the polish:** "Review the current app for related rough edges, group them into one coherent batch, fix that batch, and summarize the user-visible changes."
- **Review the result:** "Check the changed user journey against its acceptance criteria, inspect the diff, and report concrete defects or unverified behavior."
