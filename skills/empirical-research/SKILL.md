---
name: empirical-research
description: Test an idea before building or adopting it. Compares it with doing nothing on real cases and returns yes or no with the numbers. Use for "is this worth it?", "should we adopt X?", a choice an experiment could settle, or any change to a skill or CLAUDE.md that claims to make agents better.
---

# /empirical-research

1. **Say what would settle it.** Write the question, what it should improve (this project's goals, if it has them written down), and which result means yes and which means no. Do this before running anything.
2. **Look for an answer that exists.** Past decisions, git history, closed PRs, session logs, the docs for the version in use.
3. **Run the cheapest real test.** Use the real code or tool, not a description of it. Always include doing nothing, or today's version, on the same input. Work in a scratch folder and spend nothing that costs money without a yes.
4. **Try to prove yourself wrong.** Add a case you did not design the idea around. Hide which version is which from whoever scores it. Repeat anything that varies, and say how much it varies.
5. **Answer.** Yes, no, or not yet. Give the numbers for both sides, what the test could not show, and the smallest next step. No difference means no: the simpler version wins.

For a skill or rule, "doing nothing" means a run without it. If agents do as well without it, delete it.
