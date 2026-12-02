# The behaviour finder returns every bug that matters in one round

Status: approved
Branch: feature/finder-cap
Base: origin/main
Date: 2026-12-02

## Problem

The final review's behaviour finder returns at most 5 bugs, so bugs that matter arrive a few per round: ai-agent-pr1 had 10 behaviour fix lines spread across rounds. Money and common bugs become fix lines anyway, so capping them only delays them by a round. At least one late bug (loop.py:35) sat in a line that already existed at round 1, so the finder also missed a file it should have read.

## User stories

### US-1 Money and common bugs arrive in the round that can find them

As the owner, I want the behaviour finder to return every money or common bug it finds and to say which files it read, so that such bugs do not trickle in over several review rounds.

Each change is to what the behaviour finder's instructions say, so it is a wording line with no test (main's rule since test-bloat).

## Changes without a test

- wording: the behaviour finder returns every bug whose money or common is yes, and at most 5 others, on full and delta runs.
- wording: the behaviour finder's report opens with a coverage list (each changed file and the states considered in it); the reviewer compares it with `git diff --name-only <BASE>...HEAD`, `<BASE>` as the finder was given it (`PREV` on a delta run), and sends the missed files back to the finder once.
- wording: TODOS gains "Behaviour finder per part: revisit if a full review still misses a bug in a file its coverage list names (finder-cap, 2026-12-02)."
- wording: TODOS gains "Lighter lane for wording-only specs: revisit after the Base merge lands and 3 wording-only specs have run; measure sessions and commits per spec (finder-cap, 2026-12-02)."
- wording: TODOS gains "TODOS.md conflicts between branches: both sides append, and it was the conflict in 2 of 3 branches on 2026-12-02; consider `TODOS.md merge=union` in .gitattributes (finder-cap, 2026-12-02)."

## Decisions

- One finder stays (because N finders mean up to 5N probes the lead re-runs, and cross-part states are missed); the coverage list addresses the measured miss.
- The cap of 5 stays for bugs that are neither money nor common, to protect the lead's context.
- Testing seams: none; the final review checks each wording line against the diff by reading.

## Out of Scope

- One behaviour finder per part (TODOS line above).
- A check that the coverage list names every changed file.
- Changing the money and common questions.

## Manual check

1. Open the behaviour pass instructions: the finder's return rule names money or common bugs uncapped and others capped at 5, and its report starts with the coverage list.
