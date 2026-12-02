# Clean lane prints how many variables it removed: build index

Spec: docs/work/unset-count/spec.md
Branch: feature/unset-count
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | unset-count | none | done 18e08982 |
| P2 | final-review wording | P1 | done c2e7bd1c |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: skills/direct/scripts/review-lanes, skills/direct/scripts/test/review-lanes-test.sh
- P2: none (wording); files: skills/final-review/SKILL.md

## Rulings
- 2026-12-02, P1 (direct): skills/direct/scripts/test/review-lanes-test.sh may change: the two unset=NEEDED header checks become unset=1 (US-1 changes the header from names to a count; approved with the spec)

