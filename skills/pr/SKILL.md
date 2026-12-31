---
name: pr
description: Push the branch and open a draft PR a person can read in two minutes, or update the one that is open. Use when a change is ready, or when the user types /pr.
argument-hint: "[base branch]"
---

# /pr

1. **Check.** Stop on the base branch or with uncommitted changes. The base is the argument, else `git config constack.base`, else origin's default branch. Fetch, and compare against origin's copy of it. Follow `~/.claude/checks/pr.md` too when it exists.
2. **Read the whole diff** and describe what it does now, not what was planned.
3. **Write it.** Title: `type(scope): summary`. Body, leaving out what does not apply:
   - **What this does:** two or three plain sentences. The problem before, and what changes.
   - **How it works:** only when the diff does not make it obvious.
   - **Decided:** the brief's choices, and what was left out on purpose.
   - **Checked:** what was run and what it showed, with screenshots for anything visible (`--attach <file>`, never pushed to a branch). Then what was not run, and the security review line from `/final-review`, or `Security review: not run (<why>)`.
   - **Undoing it:** whether a revert undoes everything, or what stays behind (migrations, charges, messages sent, writes to other services).

   Write as "I". No em dashes and no AI attribution. Never say I approved something I did not. Tell the reviewer facts, not questions: a question for me goes in your reply.
4. **Open it.** Push, then `gh pr create --draft`, or `gh pr edit` when one is open. No reviewers, no labels, no preview first.
5. **Reply** with the title, the link, any decision that is mine, and what I should try by hand.
