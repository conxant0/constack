# Behaviour note checks

Status: approved
Branch: feature/behaviour-note-checks
Base: origin/main
Date: 2026-11-28

## Problem

The final review's behaviour notes grade "Common" as a bare yes or no and copy old notes forward with "carried from <sha>" even when the cited file has changed since. A wrong "Common: no" hid a real bug for two review rounds, and 25 of the 53 notes across all reviews were copied with no count and no re-run. Nothing checks the format today, so the reviewer can skip the measurement.

## User stories

### US-1 The review checker refuses unmeasured or stale behaviour notes

As the owner reading a final review, I want the review checker to fail a behaviour finding or note that has no measured count, or that was copied forward after its file changed, so that every "Common" grade I read rests on a number and current code.

- US-1.AC1: Given a review whose Behaviour section holds the bullet `- a.sh:3: empty input prints nothing. Common: no. neither`, when the review checker runs, then it exits 1 and prints that bullet's file:line in the review with a `Fix:` telling the reviewer to count the real rows, folders or callers and write `Common: yes|no (measured: <n> of <m> ...)`; and given the same bullet reading `Common: no (measured: 0 of 12 callers)`, it prints nothing about it; words may come before the count inside the brackets, so `Common: yes (measured: 10 rows in 4 files across 2 of 15 folders)` passes, while `Common: yes (measured: 10 rows)` with no `of <m>` fails. This holds for findings and for lines under Notes alike, and a section reading `none` passes.
- US-1.AC2: Given a review whose Range end is commit E and a note `- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from S)`, when `a.sh` differs between S and E, then the review checker exits 1, prints the note's line with a `Fix:` telling the reviewer to re-run the probe and paste its output or drop the note; and when `a.sh` is the same at S and E, it prints nothing about that note.
- US-1.AC3: Given a note that says `carried from <sha>` but has no `<file>:<line>`, cites a file that does not exist at that sha (for example `wf:367` when the file lives at a longer path), or whose sha is not a commit in the repo, when the review checker runs, then it exits 1 and prints the note's line with a `Fix:` asking for `<file>:<line> ... carried from <sha>`.
- US-1.AC4: Given a note carried from S whose file changed between S and the reviewed commit, when the review checker runs, then the line it prints keeps US-1.AC2's `Fix:` and adds that after a re-run the reviewer drops `carried from <sha>` from the line; and given that note rewritten with the probe's output pasted and no `carried from`, it prints nothing about it.

## Decisions

- Testing seams: the review checker's exit code and printed lines, run on a review file in a throwaway git repo (the existing check-review test harness).
- Item: every line starting `- ` inside the Behaviour section (findings above `### Notes` and notes under it) is one item; the count must appear on that bullet line itself, not on an indented continuation line.
- Count format: `Common: yes` or `Common: no`, then ` (measured:`, then inside those brackets `<n> of <m>`, with any words before or after it (owner ruling 2026-11-28). Both verdicts are checked.
- Carried marker: the words `carried from <sha>`, any case, anywhere on the bullet line. The cited file is the first `<path>:<line>` token on the line (backticks stripped), read from the repo root.
- Changed means the whole file differs between the sha and the Range end, so any edit to the file forces a re-run (errs toward re-testing; accepted by the user).
- When the Range end is not a commit, the existing Range end failure is printed and the carried check is skipped.
- The behaviour pass instructions and the review template state the count format and the carried rule, so the reviewer writes notes the checker accepts.

## Out of Scope

- Re-running carried notes' probes automatically (costs tokens; the user narrowed the check to a git comparison).
- Checking the `Money:` grade or the `older`/`neither` label.
- Comparing only the cited line range instead of the whole file.
- Checking carried rows in the AC table or Verify section.
- Rewriting existing review files to the new format.
- Making `wf check-plan` or review-lanes reject or ignore text after the backticked command on the index's `Test command:` line (review-lanes runs the whole line; this branch's index is fixed by hand).
- Quoting the carried marker in the US-1.AC4 message as it is written on the note's line (the message quotes it in lowercase, so a note written "Carried from <sha>" has no exact match for the quoted text; the check still fails until the marker is removed).

## Manual check

1. In this repo, copy any merged review file, add under `### Notes` the line `- skills/build/scripts/wf:10: x. Common: no. neither`, and run `wf check-review` on it: it exits 1 with a `Fix:` naming the measured count.
2. Change that line to `- skills/build/scripts/wf:10: x. Common: no (measured: 0 of 3 callers). neither (carried from <a sha before the last change to wf>)`: it exits 1 with a `Fix:` saying to re-run the probe or drop the note.
