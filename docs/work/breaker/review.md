# Each part's tests are broken on purpose before it merges: final review

Verdict: PASS
Spec: docs/work/breaker/spec.md
Range: origin/main...c44ef23499927ed965313a4dfada30b13f628786
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | b62ae19 | yes | Tries: skills/direct/scripts/breaker-check: exit 0 after a surviving patch -> breaker-check-test.sh "US-1.AC1: surviving patch"; skills/direct/scripts/breaker-check: the FAIL line drops the patch name -> breaker-check-test.sh "US-1.AC1: surviving patch" |
| US-1.AC2 | 31ceff8 | yes | Tries: skills/direct/scripts/breaker-check: stop after the first AC with no row -> breaker-check-test.sh "US-1.AC2: no result file"; skills/direct/scripts/breaker-check: exit 0 when rows are missing -> breaker-check-test.sh "US-1.AC2: no result file" |
| US-1.AC3 | 47d4e03 | yes | Tries: skills/direct/scripts/breaker-check: read result.md from the index's checkout instead of the worktree -> breaker-check-worktree-test.sh; skills/direct/scripts/breaker-check: grade compared case-sensitively -> breaker-check-test.sh "US-1.AC3: every row yes" |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796183685 end=1796183729
LANE clean: PASS start=1796183685 end=1796183729 unset=<vendor token>,PUBLIC_BASE_URL

## Out of Scope

none

`wf scope`: none. All four `## Changes without a test` wording lines happened: skills/direct/SKILL.md (Breaker section, Fix-line check, Suite, Orchestrated step 3), skills/direct/references/breaker.md (step 1 picks from the six mistake types), skills/final-review/references/grader.md (two tries, six types with one example each), skills/final-review/SKILL.md step 4 (one grading agent per part in one message; alone with one part).

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 13 files in `git diff --name-only origin/main...HEAD` (install.sh, breaker-check, check-red-green.sh, part-acs.sh, the three tests, the spec, the index, and the four skill docs). Spot-checked caller: skills/direct/scripts/check-red-green.sh:161 calls `delivers`, which now calls `part_acs`, as the report says.

Safe because: breaker-check runs a Note's command only from the result.md inside the worktree it is given, and only when that row's patch file exists beside it. Proof: `bash /tmp/brk-proof/proof.sh` -> `exit=2 ... no patch ../../../../../etc/missing.diff beside the review ... SAFE: command did not run; tree clean; case2 exit=0 OK   breaker P1: 1 rows yes; SAFE: index checkout command did not run`.

## Behaviour

none

### Notes

- skills/direct/scripts/breaker-check:32 (through check-mutation's wording rule): a `no` row whose Python patch changes only a string literal (for example a default zone "Europe/Paris" -> "UTC") that the tests do not catch is reported as "changes only wording ... grade the row yes", so the weak test merges. check-mutation is unchanged on this branch and gives the same reply at final review. Common: no (measured: 0 of 26 real Python mutation patches change only strings, 25 under docs/work/*/mutations plus the one breaker patch in afk-mcheck; past graders were told wording is never a `no`, so this count may run low). older
- skills/direct/scripts/breaker-check:17: a result with two rows for one AC, `yes` first and a surviving `no` second, gives `OK breaker P1: 3 rows yes`, exit 0. Common: no (measured: 0 of 1 real breaker results have two rows for one AC; the breaker brief edits a row on regrade). neither
- skills/direct/scripts/breaker-check:37: when a test's failure line for one AC contains `: <other AC id>: `, that message is reported against the other AC. Common: no (measured: 0 of 0 breaker results with two `no` rows; normal path: a test failure line rarely contains another AC id between colons). neither
- skills/direct/scripts/breaker-check:33: a break still applied in the worktree (a second run at the same time, or the breaker skipped putting the code back) passes check-mutation's "has uncommitted changes. Fix: commit or stash them" through with exit 2. Common: no (measured: 0 of 1 real breaker results left a dirty tree; normal path: the brief restores each file before the next AC). older
- skills/direct/scripts/breaker-check:10: a worktree path that does not exist is reported as "no row" for every AC (exit 1) instead of a bad path. Common: no (measured: 0 of 0 runs with a missing worktree; normal path: the lead passes the helper's worktree path it just used). neither
- skills/direct/scripts/breaker-check:21: an empty grade cell makes the Note read as the grade, `grade "<note text>"`; it still exits 1. Common: no (measured: 0 of 1 real breaker results have an empty grade). neither

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

none

## OPEN

none
