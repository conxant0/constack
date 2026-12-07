# One full test run at a time, and fewer full runs per build: final review

Verdict: FAIL
Spec: docs/work/suite-runs/spec.md
Range: origin/main...2f7fefd73164c7c5764929b302272e1a0bba2df9
Mode: full
Date: 2026-12-07

## In short

- Fail, with one wording fix to build: background full runs get no time limit, so one that waits is stopped after 10 minutes.
- Next: clear the session, run the build command on the spec, then run this review again.
- All ten criteria, both suites and the security pass are clean; three rare edge cases are written down as notes.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ff89f39 | yes | Tries: skills/direct/scripts/suite: exit code read after suite_lock_release instead of right after the Test command -> suite-wait-test.sh (US-1.AC1 the first run exited '0', want 1; second exited '0', want 5); skills/direct/scripts/suite-lock.sh: start time stored with `date -u` (UTC, not local) -> suite-wait-test.sh (US-1.AC1 the WAIT line's time is not the first run's start) |
| US-1.AC2 | a8e48db | yes | Guard: true on arrival because US-1.AC1's green already put the lock folder under the repo's own git folder; its Mutation patch (one lock folder for all repos) is a production change the AC forbids. Tries: skills/direct/scripts/suite-lock.sh: lock folder moved to the parent of the repo folder (shared by sibling repos) -> suite-wait-test.sh (US-1.AC2 a full run of another repo did not start within 3 s; printed a WAIT line); skills/direct/scripts/suite-lock.sh: lock keyed by repo folder name, ${TMPDIR:-/tmp}/suite-lock-<basename> -> suite-edge-test.sh (US-1.AC2 run of b/same-N waited for the run of a/same-N) |
| US-1.AC3 | 3bc574d | yes | Tries: skills/direct/scripts/suite-lock.sh: a dead holder pid only drops the pid file instead of freeing the lock folder -> suite-wait-test.sh (US-1.AC3 the waiting run did not start within 6 s of the first run being killed); skills/direct/scripts/suite-lock.sh: poll `sleep 1` -> `sleep 6` -> suite-wait-test.sh (US-1.AC3 started its Test command 6 s after the first run was killed, want at most 5) |
| US-1.AC4 | b0ef592 | yes | Tries: skills/direct/scripts/suite-lock.sh: default limit 3600 -> 3660 (61 minutes) -> suite-edge-test.sh (US-1.AC4 still slept at 60 simulated minutes; no 'waited 60 minutes' ERROR line); skills/direct/scripts/suite-lock.sh: on the limit `break` instead of `return 2` -> suite-wait-test.sh (US-1.AC4 the waiting run exited '' want 2; the run that gave up started its Test command) |
| US-1.AC5 | 332e55b | yes | Guard: true on arrival because the lock was built with a folder and no flock (index Q4); its Mutation patch (a flock call before taking the turn) is a production change the AC forbids. Tries: skills/direct/scripts/suite-lock.sh: `flock -n "$common" true \|\| return 2` before taking the turn -> suite-no-flock-test.sh (US-1.AC5 with no flock on PATH the first full run did not start: flock: command not found); skills/direct/scripts/suite-lock.sh: dead-holder check (kill -0, rm lock) runs only when `command -v flock` succeeds -> suite-no-flock-test.sh (US-1.AC5 the waiting run did not start within 6 s of the first run being killed) |
| US-1.AC6 | f023467 | yes | Tries: skills/direct/scripts/suite: cd to the main checkout (first `git worktree list` entry) instead of $root -> suite-index-test.sh (US-1.AC6 in backticks / with no backticks: the command ran in .../r, want .../w); skills/direct/scripts/suite-lock.sh: first `Test command:` line read with `tail -1` instead of `head -1` -> suite-index-test.sh (US-1.AC6 in backticks: exit 9, want 3) |
| US-2.AC1 | 1daa863 | yes | Tries: skills/direct/scripts/review-lanes: lanes run side by side (`lane_full & lane_clean & wait`) -> review-lanes-turn-test.sh (the clean suite started while the full suite was going); skills/direct/scripts/review-lanes: turn given back between the lanes (suite_lock_release moved after lane_full) -> review-lanes-turn-test.sh (a full run started through the suite script while the clean suite was going printed no WAIT line) |
| US-2.AC2 | 8625a31 | yes | Tries: skills/direct/scripts/check-red-green.sh: run_tests takes the repo's turn for every run, including a red commit's narrowed test files -> check-red-green-turn-test.sh (the red commit whose test file the check can narrow was not judged while the other full run was going); skills/direct/scripts/check-red-green.sh: run_tests releases the turn before running the whole verify command, not after -> check-red-green-turn-test.sh (a full run started through the suite script while the check's full run was going printed no WAIT line) |
| US-3.AC1 | e81cdf9 | yes | Tries: skills/direct/scripts/check-red-green.sh: narrowed() runs only the backend command when the part has backend and frontend test files -> check-red-green-part-tests-test.sh (one backend and one frontend test file, a part test failing: exit 0, want 1 and a FAIL green HEAD line); skills/direct/scripts/check-red-green.sh: part test files taken with --diff-filter=A (added only) -> check-red-green-review-test.sh (US-3.AC1 a part that only changes an existing backend test file) |
| US-3.AC2 | 47e7038 | yes | Tries: skills/direct/scripts/check-red-green.sh: the part-tests filter also treats .sh files as narrowable -> check-red-green-part-tests-test.sh (one backend and one shell test file: the check printed no WAIT line); skills/direct/scripts/check-red-green.sh: pytest_cmd keeps only the first test root (head -n 1), so two roots pass the one-root check -> check-red-green-part-tests-test.sh (backend test files under two test roots: the check printed no WAIT line) |

## Full suite

The full suite passed in both lanes (the branch's own tree and a clean checkout with no env file).

## Out of Scope

none

`wf scope` listed two changed files no part line planned: skills/direct/scripts/test/check-red-green-review-test.sh and skills/direct/scripts/test/suite-lock-release-test.sh. Both are test files added after the parts were planned (review fixes and the comment cleanup); neither builds anything an Out of Scope line excludes. All eight lines under the spec's Changes without a test happened.

## Structure

`wf size`: none
none

## Security

none

Files covered: all 35 files of `git diff --name-only origin/main...HEAD` (5 non-test source files with their changed blocks and callers, 12 test files, 18 doc files). Caller spot-checked: skills/direct/scripts/check-red-green.sh:41, the EXIT trap, calls suite_lock_release as the report says.

Safe because: the lock code runs nothing it reads from the lock folder and removes only the folder named suite-lock inside the repo's own git folder; the only command run is the index's Test command, as at Base. Proof: `bash /tmp/final-review-suite-runs/proof/proof.sh` -> with shell code written into the lock's pid, top and since files: "ok: test command did not run while held", "exit after dead holder: 0 ran=RAN", "ok: no lock file content was executed", "ok: only suite-lock was removed".

## Behaviour

none

### Notes

- skills/direct/scripts/suite-lock.sh:45, a third run still waiting when the limit is reached after the run it first waited for ended and a second run took the turn: the ERROR line names the second run, started moments ago, as the one it waited the whole limit for. Common: no (measured: 0 of 0 full runs through the suite script outside tests; normal path: it needs about six 10-minute runs queued in one repo), caused by this branch
- skills/direct/scripts/suite:8, the suite script (or review-lanes) alone is stopped with a TERM signal while it holds the turn: its Test command keeps running, the waiting run starts 2 seconds later, and the two full runs overlap with no line saying so. Common: no (measured: 0 of 0 full runs through the suite script outside tests; normal path: nobody signals the script alone, and the Bash tool's stop at its time limit ends the Test command too), caused by this branch
- skills/direct/scripts/suite-lock.sh:31, the lock folder cannot be made (a git folder that cannot be written) or its holder died before writing its pid: the run waits the whole limit with no WAIT line, then prints an ERROR line with an empty folder and start time. Common: no (measured: 0 of 0 full runs through the suite script outside tests; normal path: the git folder is writable and the pid is written right after the folder is made), caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

- F01 background full runs pass the 2-hour time limit: fixes this finding, which no acceptance criterion covered: skills/direct/SKILL.md:19 (and :44, :58, :60, :64, skills/encode-comments/SKILL.md:28, skills/direct/references/breaker.md:10, skills/final-review/references/grader.md:13, skills/final-review/SKILL.md:28): the new wording tells agents to run the suite script "with `run_in_background`" and gives no time limit. A background command with no time limit is stopped after 10 minutes: probe `bash -c 'trap "echo TERM \$(date +%s) >> log; exit 143" TERM; echo start $(date +%s) >> log; for i in $(seq 1 780); do sleep 1; done'` run in the background with no timeout -> `start 1796628780`, `TERM 1796629389` (609 seconds), and the tool reported "stopped after reaching its background time limit". A product-repo full run takes about 10 minutes, so a run that waits for another one first is stopped before it ends, and the agent's step has no result. The stop ends the Test command too, so no overlap follows: the suite script run in the background with a 5-second limit on a Test command that logs start, sleeps 20 seconds and logs end left only `start` in the log after 30 seconds. Decided (fable): a wording fix, no test: each of those lines also passes the Bash tool's longest time limit (`timeout: 7200000`), /direct's Hard rule 6 says to run the commit check the same way, and a script stopped alone by a TERM signal (the second note) goes to Out of Scope with a TODOS.md entry.

## OPEN

none
