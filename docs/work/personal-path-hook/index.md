# The global git hook refuses a commit that adds a personal home folder path: build index

Spec: docs/work/personal-path-hook/spec.md
Branch: feature/personal-path-hook
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | personal-path-hook | none | done d9990995 |
| F01 | conflicted merge flags only lines the commit itself adds | none | done baf595b5 |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: git-hooks/dispatch, test/git-hooks-test.sh
- F01: US-1.AC4; files: git-hooks/dispatch, test/git-hooks-test.sh; fixes: review.md Out of Scope line 1 and Behaviour line 1

## Rulings
- 2026-12-07, final-review (fable): conflicted merge refused for a home path the other branch already committed (git-hooks/dispatch:14); decided: Out of Scope breach of 'Scanning lines already committed', new AC US-1.AC4 and fix line F01; why: Preference 3, origin/main lets this merge through and no AC asks for the refusal; an Out of Scope line would contradict the existing one
- 2026-12-07, F01 (final-review): test/git-hooks-test.sh may change: add a conflicted-merge block for US-1.AC4, building home folder paths from users_dir and home_dir

