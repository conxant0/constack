# A short plain summary at the top of the final review: build index

Spec: docs/work/in-short/spec.md
Branch: feature/in-short
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | in-short | none | done eb43be43 |
| P2 | plain wording in the review and CLAUDE.md | P1 | done 891242e8 |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: skills/direct/scripts/wf, skills/direct/scripts/test/in-short-limits-test.sh, skills/direct/scripts/test/in-short-optional-test.sh, skills/direct/scripts/test/in-short-plain-lines-test.sh
- P2: none (wording); files: skills/final-review/assets/review-template.md, skills/final-review/references/behaviour.md, skills/final-review/SKILL.md, CLAUDE.md

## Rulings
- 2026-12-04, P1 (direct): Test command kept as test/run-all.sh ${PYTEST_PYTHON:-python3} per the 2026-11-28 fable ruling; this session runs it with PYTEST_PYTHON=~/.local/share/constack/venv/bin/python3 (bare python3 here has no pytest)
- 2026-12-04, final-review (fable): structure, in-short-plain-lines-test.sh copies the limits test's setup and review helper; decided: decline, no change; why: a refactor no criterion needs is declined (preference 2), and each test file in that folder builds its own review
