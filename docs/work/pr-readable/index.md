# A PR body whose visible part is short and plain: build index

Spec: docs/work/pr-readable/spec.md
Branch: feature/pr-readable
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | pr-readable | none | done 13484ec4 |
| P2 | /pr skill wording | none | done 4aeb99c3 |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/pr/scripts/check-affected, skills/pr/scripts/test/check-affected-test.sh, skills/pr/scripts/test/check-affected-fold-test.sh, skills/pr/scripts/test/check-affected-block-test.sh, skills/pr/scripts/test/check-affected-ask-test.sh, skills/pr/scripts/test/check-affected-ask-section-test.sh
- P2: none (wording); files: skills/pr/SKILL.md

## Rulings
- 2026-12-07, P1 (direct): skills/pr/scripts/test/check-affected-test.sh may change: sample bodies move into the new shape (three visible sections, one Details fold), expected line numbers follow, and the Fix texts saying 'under Merge danger' / 'in the Review ask' become 'inside the Details fold' / 'under What I need from you', per the approved spec's Decisions

