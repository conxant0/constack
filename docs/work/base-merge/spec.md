# Every round starts from a fresh Base

Status: approved
Branch: feature/base-merge
Base: origin/main
Date: 2026-12-02

## Problem

Workflow branches drift behind main while the AFK loop runs: on 2026-12-02 three branches were 41, 102 and 120 commits behind origin/main. That caused 3 of their 15 fix lines, pulled main's files into /encode-comments' diff, and left one branch testing a script main had already deleted. afk-loop never fetches or merges Base, and nothing stops a fix round on a stale branch.

## User stories

### US-1 The loop merges Base before each round

As the owner, I want afk-loop to merge the branch's Base at the top of every round, and the fix-round gate to refuse a stale branch, so that no round is spent building or reviewing against an old main.

- US-1.AC1: Given a branch 2 commits behind its Base `origin/main` with no conflicting change, and a review that says FAIL whose Range ends before those 2 commits, when afk-loop starts a round, then HEAD contains `origin/main` before that round's first session starts, and that round's review session is called with `FULL`.
- US-1.AC2: Given a branch and its Base `origin/main` that both changed line 1 of `a.sh`, when afk-loop starts a round, then no session starts, `git status --porcelain` is empty, it exits 1 and prints `Fix: run git merge origin/main, resolve the conflicts, commit, then run afk-loop again.`
- US-1.AC3: Given an index with fix line `F01` still `todo` on a branch that does not contain its Base `origin/main`, when the /direct gate runs on its spec, then it exits 1 and prints a line ending `Fix: run git merge origin/main, then re-run.`; with every fix line `done`, or no fix line, it prints nothing about Base.

## Decisions

- Merge: afk-loop fetches, then runs `git merge --no-ff <Base>` at the top of every round, round 1 included, before any session. If the fetch fails or Base does not resolve, it skips the merge (the existing loop tests have no origin and stay as they are).
- Conflict: afk-loop runs `git merge --abort` and stops with its usual notify, because a conflict resolution can delete or edit existing tests, which is the owner's call.
- Full review: the round's review gets `FULL` when Base's merge-base with HEAD differs from its merge-base with the previous review's Range end, which also covers a merge the owner made by hand.
- Gate: refuses only when the index has a `todo` F line and HEAD lacks the local Base ref (the review's fetch made it fresh).
- Testing seams: afk-loop's printed lines, exit code and the commands it hands each session, with `claude` stubbed on the PATH; the gate's printed lines and exit code on a throwaway repo.

## Out of Scope

- Base moving inside a round.
- A Base refusal on a first build.
- A union merge driver for TODOS.md (TODOS line in feature/finder-cap).

## Manual check

1. On a branch behind origin/main with a FAIL review, run afk-loop: it merges origin/main first, and the round's /final-review runs as a full review.
