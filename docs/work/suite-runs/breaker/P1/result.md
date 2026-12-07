# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ff89f39 | yes | Regraded: US-1.AC1.diff (suite-lock.sh: the holder stores the main checkout's folder, dirname of the git common dir, not its own worktree's top) -> FAIL suite-edge-test: US-1.AC1 the run in the main checkout waits for the run in <w1>, but its WAIT line names another folder |
| US-1.AC2 | a8e48db | yes | Regraded: US-1.AC2.diff (suite-lock.sh: the lock lives in TMPDIR keyed by the repo folder's name) -> FAIL suite-edge-test: US-1.AC2 a full run of <b/same> did not start its Test command within 3 s while a run of <a/same>, another repo whose folder has the same name, was going |
| US-1.AC3 | 3bc574d | yes | suite-lock.sh: a dead holder is only noticed before the WAIT line is printed, never re-checked while waiting -> FAIL suite-wait-test: US-1.AC3 the waiting run did not start its Test command within 6 s of the first run being killed |
| US-1.AC4 | b0ef592 | yes | Regraded: US-1.AC4.diff (suite-lock.sh: default limit SUITE_LOCK_LIMIT_SECONDS:-60 instead of 3600) -> FAIL suite-edge-test: US-1.AC4 with SUITE_LOCK_LIMIT_SECONDS unset the waiting run stopped waiting before 50 minutes |
| US-1.AC5 | 332e55b | yes | suite-lock.sh: the dead-holder takeover runs under flock -n, so with no flock a killed run never frees the turn -> FAIL suite-no-flock-test: US-1.AC5 with no flock on PATH the waiting run did not start its Test command within 6 s of the first run being killed |
| US-1.AC6 | f023467 | yes | Regraded: US-1.AC6.diff (suite: the Test command regex needs text after the colon, so an empty first line is skipped for a later one) -> FAIL suite-edge-test: US-1.AC6 an empty first "Test command:" line followed by a second one: exit 7, want 2 |
