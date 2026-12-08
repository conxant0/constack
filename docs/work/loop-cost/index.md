# Fewer full test runs in the commit check: build index

Spec: docs/work/loop-cost/spec.md
Branch: feature/loop-cost
Base: origin/main
Test command: `test/run-all.sh python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | commit check narrows on helpers and skips full runs after a FAIL | none | done ae49f5cb |
| P2 | fix round wording in /direct | P1 | done e0fabc60 |
| F01 | narrowed run keeps a test file with a non-ASCII path | none | todo |
| F02 | narrowed run keeps a test file with setup in its name | none | todo |

## Open questions

- Q1: What exact shape is the SKIP line for a red or guard commit (spec US-1.AC3 says "the same line with red/guard and the commit")? Answer: `SKIP red <US-n.ACm> <sha8>: an earlier check failed. Fix: fix the FAIL lines above and run the check again.`, the same with `guard`; sha8 is the 8-character sha the other lines print; the frozen check of a skipped commit still runs (fable)
- Q2: Does the helper handling (US-1.AC1/AC2) apply to a red or guard commit's own run whether or not --part-tests is passed? Answer: yes, the option decides only HEAD; a changed test-folder file is a helper only when it is a code file (.py, .ts, .tsx, .js, .jsx), any other extension is a data file and the full Test command runs (fable)
- Q3: When a guard commit's arrival run is skipped after a FAIL, is its mutation run skipped too? Answer: yes, one `SKIP guard` line, no Mutation check, exit 1; a guard whose command is narrowed still runs both (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-helper-narrow-test.sh, skills/direct/scripts/test/check-red-green-helper-full-test.sh, skills/direct/scripts/test/check-red-green-skip-test.sh, skills/direct/scripts/test/lib-helper-fixture.sh
- P2: none (wording); files: skills/direct/SKILL.md
- F01: US-1.AC4; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-nonascii-test.sh; fixes: review.md Behaviour, check-red-green.sh:110
- F02: US-1.AC5; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-setup-name-test.sh; fixes: review.md Behaviour, check-red-green.sh:121

## Rulings
- 2026-12-08, Q1 (fable): red/guard SKIP line shape; reproduced: read check-red-green.sh OK/FAIL lines; decided: SKIP red|guard <US-n.ACm> <sha8>; why: existing behaviour stays
- 2026-12-08, Q2 (fable): helper handling without --part-tests; reproduced: red loop never reads the option; decided: applies to red/guard always, code files only, data files go full; why: smaller change
- 2026-12-08, Q3 (fable): guard mutation run after a FAIL; reproduced: mutation run follows arrival run; decided: one SKIP guard line, no Mutation check; why: smaller change
- 2026-12-08, P1 (direct): skills/direct/scripts/test/check-red-green-frontend-mixed-group-test.sh may change: the 'both tests pass at the red commit' case expects SKIP green HEAD and 0 full runs, because US-1.AC3 stops full runs after a FAIL line
- 2026-12-08, P1 (direct): skills/direct/scripts/test/fix-lines-red-green-test.sh may change: the 'no start' run passes the index with its ruling so no frozen FAIL stops the 3 full runs it counts, because US-1.AC3 stops full runs after a FAIL line
- 2026-12-08, P1 (direct): skills/direct/scripts/test/delivers-test.sh may change: the order check accepts SKIP green HEAD as well as OK green, because US-1.AC3 skips HEAD's full run after a FAIL delivers line
- 2026-12-09, final-review (fable): non-ASCII test path dropped from the narrowed run; decided: new AC US-1.AC4 and fix line F01; why: smaller change, AC of a behaviour finding is required
- 2026-12-09, final-review (fable): test file with setup in its name forces a full run; decided: new AC US-1.AC5 covering the whole class and fix line F02; why: smaller change, one AC covers the class
- 2026-12-09, final-review (fable): FAIL about a commit before the start skips the fix line's own full runs; decided: Out of Scope line plus TODOS.md entry, no AC; why: smaller change, rare and exit stays 1

