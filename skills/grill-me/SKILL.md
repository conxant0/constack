---
name: grill-me
description: Align on the goal, propose the smallest design that reuses existing code, and ask only the few decisions that genuinely matter. Use when the user says 'grill me' or wants alignment before building.
---

<!-- Adapted from mattpocock/skills (grill-me + grilling), MIT License, (c) 2026 Matt Pocock. -->

Reach shared understanding fast without interrogating the user or overengineering. Read the relevant code first, open with a concrete minimal proposal, make routine craft calls yourself, and ask only the few real forks that change what gets built.

## How to run it

1. **Read before asking.** Look up repo facts, existing conventions, data models, and callers yourself (or via a subagent). Never ask the user for facts you can read from the codebase, git history, or tools.
2. **Lead with alignment.** Open turn 1 with:
   - **Goal:** 1–2 lines restating what the user is actually trying to achieve.
   - **Proposed shape:** the smallest version that solves the goal by reusing existing code, plus what you are explicitly **not** building.
   - **Calls I'm making (`A1`, `A2`, ...):** compact, scannable list of defaults you are deciding yourself (flag close calls first) so the user can override any item with `A2: ...` instead of being asked about it.
3. **Ask only genuine forks (aim for 0–3 questions, 1 round).** Ask a numbered question (with your recommended answer, biased toward the smallest option) only when **both** hold:
   - Two reasonable people with full repo context would genuinely pick differently (product intent, scope, UX tradeoff, or risk tolerance), not a craft, convention, or routine edge-case call you should just get right.
   - The answer materially changes what gets built, stored, exposed, or costs.
   Aim to settle in **one round**. Only ask a second round if an answer genuinely opens a new major fork; never invent follow-up questions to fill out a tree. If the user says "defaults for the rest", move open design questions to `A#` calls, while still confirming explicit scope additions.
4. **Price scope and persistence honestly.** Before recommending anything that adds a new story, endpoint, tool, UI surface, route, table, migration, or persistent write: inspect what existing code already stores, state the cheaper alternative that reuses existing code (plus what the user loses), and recommend the cheaper option unless the core ask fails without the full one. Never bury a scope expansion or new persistent write inside `A#` calls.
5. **Close cleanly.** If there are no genuine forks, say so and ask only for a quick confirm on the proposal and `A#` calls. Once settled, print the consolidated `A#` list reflecting any overrides (skip repeating it if nothing changed from turn 1) and confirm before acting or moving to `/spec`.
