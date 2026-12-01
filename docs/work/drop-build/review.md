# Delete /build and /slice: final review

Verdict: PASS
Spec: docs/work/drop-build/spec.md
Range: origin/main...0780ba0ce812c040ef4a3fa4135b156ef7e706aa
Mode: delta since 5177a16232bc2204330cfd65077f3af1fcdf12ed
Date: 2026-12-01

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | b6bbbc9 | yes | installs into a temp HOME with a stale slice link; fails if either skill file, the link or the folder remains; carried from 5177a16 |
| US-1.AC2 | 876440f | yes | f57683f respells the path only, per ruling Q1; carried from 5177a16 |
| US-1.AC3 | 0043a67 | yes | exit 2 with the usage line for all four commands, and the header is checked; re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-1.AC4 | ccf13fd | yes | re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-1.AC4b | f74b2e3 | yes | exact line and exit 1 unlisted; exit 0 and no output once listed; re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-1.AC5 | 6431127 | yes | the second case adds a ticket file listing b.sh; re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-1.AC6 | 2b9eb3f | yes | re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-1.AC7 | 371d32d | yes | exactly 2 lines: a third scanned step would fail it; carried from 5177a16 |
| US-1.AC8 | 1a8789f | yes | root .worktreeinclude plus a listed a.sh must give exit 0 and no output; then b.sh and sub/.worktreeinclude must give exit 1 and exactly those two lines with Fix:, so dropping the skip or widening it to any .worktreeinclude fails |
| US-2.AC1 | 2974827 | yes | fake claude, with and without a tickets folder; also greps afk-loop's text; re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-3.AC1 | 0d39e4a | yes | carried from 5177a16 |
| US-3.AC2 | 64c9be6 | yes | guard: its Mutation patch changes the hand-off command, and the test fails on it; carried from 5177a16 |
| US-3.AC3 | 3d86a0c | yes | carried from 5177a16 |
| US-3.AC4 | d46e583 | yes | the ruling is committed after the red commit; asserts exit 0, the exact OK frozen line naming it, and no FAIL frozen; reading the index at the red commit (the old code) fails all three |
| US-4.AC1 | 57e296a | yes | carried from 5177a16 |
| US-5.AC1 | 65707da | yes | carried from 5177a16 |
| US-5.AC2 | d8dab93 | yes | re-judged (P1 lists skills/build/scripts/wf): its test is unchanged since 5177a16 and the only wf change, 690297f, skips the root .worktreeinclude in scope() |
| US-6.AC1 | 52d2552 | yes | carried from 5177a16 |
| US-6.AC2 | 700cec9 | yes | carried from 5177a16 |
| US-6.AC3 | none (search, ruling Q1) | yes | re-judged (P4 lists skills/): `wf red` still prints spec.md:62: US-6.AC3 has no red or guard commit, as ruled (Q1, Out of Scope line). The AC's search `git grep -nE '/(build\|slice)([^/A-Za-z]\|$)\|skills/slice' -- . ':!docs/work' ':!DECISIONS.md'` prints nothing at 0780ba0 (rc=1). Decided (fable) in the previous round: accept as verified by the search, no fix line. |
| US-6.AC4 | d5f193b | yes | carried from 5177a16 |
| US-6.AC5 | bb02d55 | yes | exit 2, Fix: names skills/direct/assets/index-template.md (exists), and the output holds no `slice` |

Copy: `LANE wording: PASS` (no Python files changed).

## Full suite

`test/run-all.sh <venv python>` (review-lanes from 5177a16):

```
LANE full: PASS start=1796107272 end=1796107366
LANE clean: PASS start=1796107272 end=1796107367 unset=<db token>,PUBLIC_BASE_URL
LANE wording: PASS start=1796107272 end=1796107272
```

## Out of Scope

none. `wf scope` printed nothing. The fix diff (5177a16..HEAD) touches only wf scope(), the review-lanes Fix text and check-red-green.sh's ruling lookup: no tickets folder deleted, no shared script moved, no repo-wide /build or /slice test, no model hook on /direct, no rewording of check-red-green.sh's ticket Fix texts, no install.sh change.

## Structure

`wf size`: none
`state-machine`: none

none

## Security

none. Finder coverage (delta since 5177a16): all 10 changed files (the diff stat matched `git diff --name-only`); callers of scope(), ruling_for() and review-lanes' Test command block opened. Spot-checked caller: `skills/build/scripts/check-red-green.sh:167` calls `ruling_for "$f"` inside the frozen loop, as the report says.

Safe because: the installer removes a dangling skill link only when it points into this repo's own `skills/`, so dropping /slice prunes its old link and never touches a link it does not own (the fix diff does not change install.sh). Proof: `bash /tmp/drop-build-proof/install-prune.sh /home/lumbab/Developer/drop-build` -> `slice link: pruned`, `foreign link: kept`, `build skill: absent`.

## Behaviour

none

### Notes

- `skills/build/scripts/check-red-green.sh:185`: a fix-line check (`<index>:F01 <start>`) where the F01 line was committed after the last red commit and F01 has no red commit; `delivers` reads the index while the worktree is still detached at that red commit, finds no F01, and the run prints `OK red`, `OK green`, exit 0 with no `FAIL delivers`. Probe `bash /tmp/tmp.5bJrONNrn2/probe.sh skills/build/scripts` -> `OK   red US-1.AC1 773236bc:` `OK   green HEAD 22df14bf` `exit 0`; control with F01 present at the last red -> `FAIL delivers US-1.AC2`, exit 1. Money: no. Common: no (measured: 0 of 3 fix lines in docs/work/drop-build/index.md lack a red commit), older
- `skills/build/scripts/wf:174`: a feature started with `/direct "<task>"` (gate --task, which skips the `.worktreeinclude` check) passes, then the first fix round's `gate --direct` refuses it for an ignored folder. Common: no (measured: 0 of 3 in-flight features started on the task path), neither
- `skills/build/scripts/wf:190`: gate --final on an old ticket index (no `## Parts`, an unfinished T row) says to run /direct, which cannot build T rows. Common: no (measured: 2 of 113 indexes, discovery-question and <old feature>, both on merged features), neither

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
