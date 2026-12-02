# A passing review goes stale when a skill or prompt file changes: build index

Spec: docs/work/review-md-filter/spec.md
Branch: feature/review-md-filter
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | check-review counts instruction .md files as product code | none | done ba619392 |
| P2 | TODOS entry keeps only what is still open | P1 | done 2bb69f30 |
| P3 | final review names the same documents as the check | P2 | done bc7799ef |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: skills/direct/scripts/wf, skills/direct/scripts/test/review-md-filter-test.sh
- P2: none (removal); files: TODOS.md
- P3: none (wording); files: skills/final-review/SKILL.md

## Rulings
