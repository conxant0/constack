# Four fixes for a slow build day: build index

Spec: docs/work/build-speed-fixes/spec.md
Branch: feature/build-speed-fixes
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | lanes and quality reviewer wording | none | done e707239a |
| P2 | narrowed frontend runs and lane output | P1 | done 16d67be6 |
| F01 | mixed frontend and backend commit under a grouped PY= Test command | none | done 0f99022b |
| F02 | narrowed frontend run gets only the commit's frontend file, tested beside an older one | none | done ba73cab8 |

## Open questions

none

## Parts

- P1: none (wording); files: skills/final-review/SKILL.md, skills/direct/references/quality-reviewer.md
- P2: US-1.AC1, US-1.AC2, US-1.AC3, US-2.AC1, US-2.AC2; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/review-lanes, skills/direct/scripts/test/lib-frontend-fixture.sh, skills/direct/scripts/test/check-red-green-frontend-red-test.sh, skills/direct/scripts/test/check-red-green-frontend-guard-test.sh, skills/direct/scripts/test/check-red-green-frontend-fallback-test.sh, skills/direct/scripts/test/review-lanes-tail-test.sh, skills/direct/scripts/test/review-lanes-frontend-fail-test.sh, skills/direct/scripts/test/check-red-green-frontend-ext-test.sh, skills/direct/scripts/test/check-red-green-frontend-snapshot-test.sh
- F01: US-1.AC4; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-frontend-mixed-group-test.sh; fixes: review.md Behaviour, check-red-green.sh:96 (under a Test command with PY=<python> set in an earlier step and the backend step inside { $PY -m pytest ...; }, pytest_cmd at :54-56 takes PY=<path> as the interpreter and keeps the open "{", so the narrowed mixed command is not valid shell; build a runnable narrowed backend command for this shape so both narrowed runs happen and the full Test command runs once)
- F02: US-1.AC4; files: skills/direct/scripts/test/check-red-green-frontend-mixed-group-test.sh, skills/direct/scripts/check-red-green.sh; fixes: review.md Acceptance criteria, US-1.AC4 row (mutations/US-1.AC4.diff: narrowed() fed every frontend test file from `git ls-files` instead of the commit's own still passes the mixed-group test, whose fixture holds only the commit's frontend file; add a passing old.test.ts in the same package before the commit and assert the runner never gets it)

## Rulings
- 2026-12-04, P2 (afk): resumed after an interrupted breaker run; its uncommitted mutation of review-lanes and its partial result folder were discarded, and a fresh breaker runs from start 0ba3e28
- 2026-12-04, P2 (afk): the interrupted first breaker run had left two surviving patches: US-1.AC1 (.tsx/.jsx no longer frontend tests), which the fresh breaker found again and 4e1c14c now catches, and US-1.AC3 (frontend file pattern without its end anchor), which the fresh breaker did not retry; e65d421 adds a snapshot-file test that fails on it
- 2026-12-04, US-1.AC4 (fable): final-review behaviour finding at check-red-green.sh:96, mixed frontend+backend commit under a PY= grouped Test command gives a syntax error; reproduced: p1 head OK red with syntax error, base FAIL red; p3 head FAIL guard, base OK guard; decided: new US-1.AC4 pinning the printed verdicts and one full run for HEAD only, mechanism left to the builder; why: a fallback or Out of Scope line would leave US-1's so-that false under the product Test command (preference 2), and a new AC keeps AC1 and its tests as they are (preference 3)
- 2026-12-04, final-review (fable): behaviour finding check-red-green.sh:96; decided: new US-1.AC4 and fix line F01; why: preference 2, the story's promise holds
- 2026-12-04, P2 (direct): skills/direct/scripts/test/check-red-green-frontend-red-test.sh may change: comments stripped by /encode-comments in 9fe453b, no assertion changed
- 2026-12-04, P2 (direct): skills/direct/scripts/test/lib-frontend-fixture.sh may change: comments stripped by /encode-comments in 9fe453b, no assertion changed
- 2026-12-04, P2 (direct): skills/direct/scripts/test/check-red-green-frontend-guard-test.sh may change: comments stripped by /encode-comments in 9fe453b, no assertion changed
- 2026-12-04, P2 (direct): skills/direct/scripts/test/check-red-green-frontend-fallback-test.sh may change: comments stripped by /encode-comments in 9fe453b, no assertion changed
- 2026-12-04, F01 (fable): fix-line check printed FAIL frozen for 4 test files changed by 9fe453b before the F01 start; reproduced: same 4 FAIL frozen lines, each file only lost trailing usage comments; decided: no code change, one P2 (direct) may-change ruling per file; why: preference 3, tests and the /encode-comments result stay as they are
- 2026-12-04, F02 (final-review): skills/direct/scripts/test/check-red-green-frontend-mixed-group-test.sh may change: its fixture gains a passing old.test.ts in the frontend package before the commit, and the runner-calls assertion checks old.test.ts is never passed

