# The global git hook refuses a commit that adds a personal home folder path: build index

Spec: docs/work/personal-path-hook/spec.md
Branch: feature/personal-path-hook
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | personal-path-hook | none | done d9990995 |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: git-hooks/dispatch, test/git-hooks-test.sh

## Rulings

