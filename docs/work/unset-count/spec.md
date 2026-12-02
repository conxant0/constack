# Clean lane prints how many variables it removed

Status: approved
Branch: feature/unset-count
Base: origin/main
Date: 2026-12-02

## Problem

The final review's clean-checkout run prints the names of every variable it removed, and those names come from local env files and the private clean-suite list. The review copies that line into a committed review file, so private variable names end up in the repo.

## User stories

### US-1 Count, not names

As the owner, I want the clean lane's header to say how many variables it removed, so that private variable names never reach a committed review.

- US-1.AC1: Given a repo whose env file sets `NEEDED` and `OTHER`, and a private clean-suite list naming `OTHER` and `EXTRA`, when the lanes run, then the clean lane's header ends with `unset=3`, and none of `NEEDED`, `OTHER` or `EXTRA` appears in either lane header line.
- US-1.AC2: Given a repo with no env file and no private clean-suite list, when the lanes run, then the clean lane's header ends with `unset=0`.

## Changes without a test

- wording: the final review's step that reads the lane headers says a clean lane that fails where the full lane passed names the failing test and says it may need one of the variables the clean lane removed (the `unset=` count says how many), not a list of names.

## Decisions

- Testing seams: the lanes script's printed output, run on a throwaway git repo, as its existing test does.
- Counting: a name set by an env file and also on the private list counts once.
- The variables are still removed exactly as today; only the header changes.

## Out of Scope

- Hiding variable names that appear inside a failing test's own output (the lane body copies test output as it is).
- A flag or setting to print the names again.

## Manual check

1. In a repo whose env file is copied into build worktrees, run the final review's lanes script on an index; the `LANE clean:` line ends with `unset=<number>` and shows no variable names.
