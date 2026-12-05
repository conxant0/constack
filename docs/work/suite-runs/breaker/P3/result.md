# P3 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-2.AC2 | 8625a31 | yes | Regraded: US-2.AC2.diff (check-red-green.sh: a guard commit's own run goes through bare bash, not run_tests, so it never waits for the turn) -> FAIL check-red-green-review-test: US-2.AC2 a guard commit it cannot narrow: the check ran the whole verify command while the other full run was going |
| US-3.AC1 | e81cdf9 | yes | Regraded: US-3.AC1.diff (check-red-green.sh: with --part-tests, HEAD's part test files come from --diff-filter=A, added files only) -> FAIL check-red-green-review-test: US-3.AC1 a part that only changes an existing backend test file: exit 1, want 0 and the line OK   green HEAD <sha>: part tests only |
| US-3.AC2 | 47e7038 | yes | check-red-green.sh: with --part-tests, HEAD's test files are always narrowed (no shell-test check), so a backend plus a shell test file runs pytest on the backend file only -> FAIL check-red-green-part-tests-test: US-3.AC2 one backend and one shell test file: the check printed no WAIT line while a full run of the repo was going |
