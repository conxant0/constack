---
name: babysit
description: Run afk-loop for this worktree's feature in the background and report PASS, FAILED or BLOCKED, with the next action, when it ends. On PASS it opens the draft PR.
disable-model-invocation: true
argument-hint: "[feature]"
---

# /babysit

1. The feature is `$ARGUMENTS`, else the current folder's name. Its index is `docs/work/<feature>/index.md` (`afk-loop` lets `/direct` write it if missing; `spec.md` must exist).
2. From the worktree root, start it in the background:
   `AFK_TTY=/dev/null ~/.claude/skills/direct/scripts/afk-loop docs/work/<feature>/index.md`
   Tell the user it started, that closing this session stops it, and that you will report when it ends. Do not poll.
3. When it exits, read its last 20 lines (and any log or `review.md` it names on non-PASS). Reply in two lines: the result, then the single next action.
4. On PASS, open the draft PR right away by following `~/.claude/skills/pr/SKILL.md` with no argument. If `/pr` stops before pushing, reply with PASS, what stopped it, and `/pr` as the next action.
5. Once the PR is open, run the spec's Manual check on a local server and post the result of each step, with screenshots, as one PR comment via `gh pr comment --attach`. A step that cannot run locally is `not run` with the reason. Reply with PASS, the PR title and URL, the comment link, any decision `/pr` reported as the user's to make, and the next action (the steps not run + PR review on GitHub).
