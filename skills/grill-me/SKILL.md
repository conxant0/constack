---
name: "grill-me"
description: "Grill the user on the decisions that matter in a plan, decision, or design to stress-test it. Use when the user says 'grill me' or wants their thinking pressure-tested."
---

<!-- Adapted from mattpocock/skills (grill-me + grilling), MIT License, (c) 2026 Matt Pocock. -->

Interview the user until you reach a shared understanding of what they have in mind. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the frontier's questions that pass **Ask or assume** (below) in one round, highest level first (goal and who it is for, then behaviour, then scope, then anything costly to undo): number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

**Ask or assume.** Ask only if the user would notice or care which answer you pick: purpose, what someone sees or does, cost, scope, or anything costly to undo. Build details get the simplest default on the **Assumed** list. When unsure, ask. Recommend the smallest version that meets the core ask.

**Make the Assumed list quick to skim.** End every round with only the Assumed items added since the last round, in this shape:

```
📋 **Assumed this round** (reply `A3: <your answer>` to change one, or `A3?` to turn it into a question)

- ⚠️ **A3** - <decision in plain words>: <default> (<why, under 10 words>)
- **A4** - <decision in plain words>: <default>
```

- Number items `A1`, `A2`, ... across the whole session; never renumber.
- One line each, plain words, no code identifiers unless the name itself is the decision.
- Put ⚠️ first, on close calls: items you nearly asked. Give those a short reason; the rest need none.
- No new items this round: write `📋 No new assumptions.`

If the user says "defaults for the rest", move every open design question to Assumed with your recommendation; scope items still get marked one by one, as below.

**Scope is a decision too.** When a recommended answer adds something to build (a tool, a story, a link, a sync, a widget), end the ➡️ line with its rough size and the choice: `adds ~N tickets: this PR or follow-up?`. Recommend "follow-up" unless the feature's core ask fails without it. A blanket "rec for everything" settles the design questions, not the scope ones: list each added item and its ticket estimate once, and ask the user to mark each one now or follow-up before closing the grill. Follow-ups go to the spec's Out of Scope.

**A consequence is scope too.** An answer that sounds like a detail can force a new route, table, migration or tool input, or a new write to stored data. Before you recommend one, look up what the existing code already stores and does. Then end the ➡️ line with what the answer forces, the cheapest version that reuses existing code, and what the user loses with it: `forces a new write to the saved record; reading the latest run gives the same card, minus the cancelled state after a reload: full or cheaper?`. Recommend the cheaper one unless the feature's core ask fails without the full one. Such an answer is always asked, never placed on the Assumed list.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when no asked question is open: every decision the user would notice or care about is settled, and everything else is on the Assumed list. Before closing, print the full Assumed list once in the same shape, grouped under short headings by area, ⚠️ items first in each group, with any the user changed shown as their answer. /spec reads it as decided. Do not act until the user confirms you have reached a shared understanding.