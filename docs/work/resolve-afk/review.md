# /resolve runs hands-off, and stops only to say no: final review

Verdict: FAIL
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...ef87386a78cbac96edf588ed26a87296d9b0701c
Mode: full
Date: 2026-12-08

## In short

- Not ready: the three tested criteria hold and the suite passes, but pr post skips or crashes on badly written rows.
- Next: clear the session, run /direct on the spec to build the two fixes, then run /final-review again.
- Worth a look: anyone on GitHub can comment on this public repo's pull requests, and /resolve now acts on those comments without asking you.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: resolve every replied thread, not only fixed ones -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: review comment numbers items by position instead of item # -> post-sends-test.sh "settled items posted once" |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: pick rows whether or not they have a reply url -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: review-body rows with a reply url join the new comment -> post-once-test.sh "posted again sends nothing" |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: carry on sending after the Fix lines -> post-no-test.sh "unapproved no sends nothing"; skills/resolve/scripts/pr: stop only for a no decided by reviewer -> post-no-test.sh "unapproved no sends nothing" |

## Full suite

The full suite passed in both lanes: with the env files and in a clean checkout without them.

## Out of Scope

none. `wf scope` listed four test files (skills/resolve/scripts/test/lib-post.sh, post-no-test.sh, post-once-test.sh, post-sends-test.sh) that P1's `files:` names as one `post-test.sh`; they are P1's own tests, and nothing in them is out of scope. Every line under `## Changes without a test` is in the diff (skills/resolve/SKILL.md, skills/unblock/SKILL.md, skills/direct/references/decide.md).

## Structure

`wf size`: none
none

## Security

none. The finder covered all 11 changed files; spot-checked caller: skills/resolve/SKILL.md:26 calls `PR post $N $RF` as reported. Its one finding (reviewer text from anyone on this public repo is acted on with no owner approval, skills/resolve/SKILL.md:31) scored 6 of 10 in the filter, under the cutoff of 8, so it is not counted.

Safe because: `pr post` passes every resolve-file cell to `gh` as one argument through an argument list and `gh api -f`, never through a shell. Proof: a scratch script ran `skills/resolve/scripts/pr post 7 r.md` on a row whose reply text is `$(touch PWNED) ` + "`touch PWNED2`" + `; touch PWNED3 @/etc/passwd`, with a fake `gh` that logs each argument -> `R1: https://x/1`, `exit=0`, the fake gh got `[body=$(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as one argument, and 0 PWNED files were made.

## Behaviour

- skills/resolve/scripts/pr:47, a cell holding `|` or `\|` (a reviewer quoting `a || b`), Kind: bad data left, the row's cells shift so it is skipped with no word, `post` exits 0 and the run says DONE while that reviewer never gets a reply; money: no, Common: yes (measured: 0 of 0 resolve files; normal path: reviewers quote shell and code with pipes, and /resolve copies the ask into the row), probe `bash /tmp/resolve-probe.AL5R/p4-pipe-in-cell.sh` -> only `R4: ...discussion_r1`, `exit=0`; R1, R2 and R3 (a `declined` row decided by fable) left with no reply url. origin/main has no `pr post`. Decided (fable): new US-1.AC4, a row check before any send, fix line F01
- skills/resolve/scripts/pr:84, a review-body row whose item # is empty or not a whole number, or a row missing its last cell, Kind: no way forward, thread replies go out, then a Python traceback with no Fix line, and every re-run crashes the same way; money: no, Common: no (measured: 0 of 0 resolve files; normal path: needs a bulleted review point, which has no number), probe `bash /tmp/resolve-probe.AL5R/p5-item-number.sh` -> `R1: ...`, `ValueError: invalid literal for int() with base 10: '1a'`, `exit=1`, re-run the same; `p6-whitespace.sh` -> `KeyError: 'reply url'`, `exit=1`. Caused by this branch. Decided (fable): covered by US-1.AC4, fix line F01
- skills/resolve/scripts/pr:61 with skills/unblock/SKILL.md:18, a `declined` row decided by `fable` or `reviewer`, Kind: no way forward, `post` says run /unblock, but /unblock reads only `blocked:` rows, finds none, sends the owner back to /resolve, and `post` exits 1 again; money: no, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes `blocked: no`, not `declined`, for its own no), probe `bash /tmp/resolve-probe.AL5R/p7-unblock-loop.sh` -> the Fix line, `exit=1`, then /unblock's step 1 line reading only `blocked: no` or `blocked: escalate` rows. Caused by this branch. Decided (fable): /unblock also takes a declined row not decided by you, a wording line and Manual check step 3, fix line F02

### Notes

- skills/resolve/scripts/pr:80, a fixed thread's reply sent and then `pr resolve` fails, Kind: bad data left, the row keeps its reply url so a re-run never resolves the thread, Common: no (measured: 0 of 0 resolve files; normal path: needs a gh failure), caused by this branch
- skills/resolve/scripts/pr:85, two review-body items with the same item # (a review with two lists each numbered from 1), Kind: bad data left, one comment reads `**1.** ... **1.** ...` and a later run treats the second item 1 as not new, Common: no (measured: 0 of 0 resolve files; normal path: needs two lists in one review body), caused by this branch
- skills/resolve/scripts/pr:53, an indented row or a blank line inside the item table, Kind: bad data left, every row after it is skipped with no word and exit 0, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the table itself), caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

F01 pr post refuses a malformed row before sending: fixes US-1.AC4 (Behaviour lines 1 and 2)
F02 /unblock takes a declined row not decided by you, and /resolve's wording for post's exit 2, pipes and item #: fixes Behaviour line 3 and three new Changes without a test lines (wording)

## OPEN

none
