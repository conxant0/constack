---
name: resolve
description: Work through a reviewer's comments on a PR. Checks each claim against the code, fixes what is right, replies once per comment, and stops for the user before turning any request down.
argument-hint: "[pr number]"
---

# /resolve

1. **Collect everything** with `gh`: unresolved review threads, review summaries, and plain PR comments, which are easy to miss. Skip what is already answered.
2. **Check each claim** against the code, or by running it, before acting on it.
3. **Act:**
   - Right and clear: fix it, with a test when behaviour changes, and commit.
   - A question: answer it.
   - Changes what we agreed to build: run `/align` on it.
   - Something only a person can do: leave it and list it for me.
   - Wrong, or it weakens a test: stop and show me the evidence. Only I turn a reviewer down.
4. **Run `/final-review`** on the fixes when they changed product behaviour.
5. **Push, then reply** once in each thread with what changed and the commit. Resolve a thread only when all of it is fixed.
6. **Report** what was fixed, answered and left for me.
