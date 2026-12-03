# A lint script kept in a test folder counts as code, not as a test: build index

Spec: docs/work/lint-not-test/spec.md
Branch: feature/lint-not-test
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | remove the TODOS entry | none | done c567ea02 |
| P2 | lint-not-test | P1 | done f797dbb1 |

## Open questions

- Q1: US-1.AC1 says check-red-green "reports the guard patch as passing", but today a guard patch that passes prints no line of its own, and Out of Scope says "Any other change to check-red-green". What does the test assert for "reports the guard patch as passing"? Answer: no new output line; with guard-patch=block the test asserts the exact `OK   guard` line, no line containing `guard-patch`, and exit 0 (fable)

## Parts

- P1: none (removal); files: TODOS.md
- P2: US-1.AC1, US-1.AC2; files: skills/direct/scripts/test-re.sh, skills/direct/scripts/test/guard-patch-lint-test.sh

## Rulings
- 2026-12-03, Q1 (fable): what 'reports the guard patch as passing' means; reproduced: a guard patch that applies and makes the test fail prints no line of its own (check-red-green.sh:110-129), and guard-patch-test.sh:13-16 already pins that; decided: no new output line, the test asserts the OK guard line, no guard-patch line and exit 0 in block mode; why: the smaller change, the spec's seam is printed lines and exit code

