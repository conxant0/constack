---
name: grill-me
description: Grill the user on the decisions that matter in a plan, decision, or design to stress-test it. Use when the user says 'grill me' or wants their thinking pressure-tested.
---

<!-- Adapted from mattpocock/skills (grill-me + grilling), MIT License, (c) 2026 Matt Pocock. -->

Interview the user until you reach a shared understanding. Map decisions as a **design tree** and work through it in **rounds**: ask every unsettled decision whose prerequisites are already answered (the current frontier), highest level first (goal and users, then behaviour, then scope and irreversible choices), with a numbered recommendation for each. Wait for answers before asking downstream questions.

## Core guidelines

- **Ask vs assume.** Ask only when the user would notice or care which option you pick: purpose, visible behaviour, cost, scope, or anything hard to undo. Put implementation defaults on a compact **Assumed** list (numbered `A1`, `A2`, ... across the session, flagging close calls first) so the user can skim and override any item. Recommend the smallest option that meets the core ask. If the user says "defaults for the rest", move open design questions to Assumed, but still confirm scope additions explicitly.
- **Look up facts yourself.** Never ask the user for facts you can read from the repo, git history, or tools. If you dispatch a subagent to check a fact, ask the rest of the current frontier immediately and hold only questions downstream of that lookup.
- **Surface scope and data-model consequences.** Whenever a recommended answer adds new work (a new story, endpoint, tool, or UI surface) or forces a new route, table, migration, or persistent write: inspect what existing code already stores first, state the rough effort and the cheaper alternative that reuses existing code (plus what the user loses), and recommend the cheaper option unless the core ask fails without the full one. Never bury a scope or persistence change in the Assumed list.
- **Close cleanly.** You are done when every user-visible decision is settled. Print the consolidated Assumed list grouped by area (reflecting any overrides) and confirm shared understanding before acting or moving to `/spec`.
