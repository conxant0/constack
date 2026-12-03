# review-lanes refuses a Test command line with extra text: build index

Spec: docs/work/test-command-line/spec.md
Branch: feature/test-command-line
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | review-lanes refuses text after the command | none | done 9d922e7c |
| P2 | drop the TODOS entry | P1 | done bc1cb621 |

## Open questions

none

## Parts

- P1: US-1.AC1; files: skills/direct/scripts/review-lanes, skills/direct/scripts/test/review-lanes-trailing-text-test.sh, skills/direct/scripts/test/review-lanes-trailing-backtick-test.sh
- P2: none (removal); files: TODOS.md

## Rulings
- 2026-12-03, P1 (afk): the refusal fires only when the Test command value starts with a backtick and has non-blank text after the second backtick; trailing blanks pass, and a value that does not start with a backtick runs as today (spec Decisions, Out of Scope line 3)
- 2026-12-03, P1 (afk): Test command kept as test/run-all.sh ${PYTEST_PYTHON:-python3} per the 2026-11-28 fable ruling; this session runs it with PYTEST_PYTHON=~/.local/share/constack/venv/bin/python3 (bare python3 here has no pytest)
