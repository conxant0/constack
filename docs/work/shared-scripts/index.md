# Shared build scripts live in an installed skill: build index

Spec: docs/work/shared-scripts/spec.md
Branch: feature/shared-scripts
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | shared-scripts | none | done 6312f87f |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: test/lint-skill-paths.sh, test/lint-skill-paths-test.sh, test/one-lane-files-test.sh, skills/build/, skills/direct/, skills/pr/SKILL.md, skills/unblock/SKILL.md, skills/resolve/SKILL.md, skills/spec/SKILL.md, skills/encode-comments/SKILL.md, skills/final-review/SKILL.md, CLAUDE.md, README.md, hooks/prune-merged-worktrees.sh, install.sh, test/run-all-test.sh, test/lint-portable.sh, test/lint-portable-test.sh

## Rulings
- 2026-12-01, 2026-12-01, P1 (direct): every test under skills/build/scripts/test moves to skills/direct/scripts/test unchanged except paths; test/run-all-test.sh, test/lint-portable-test.sh, questions-test.sh, fix-lines-skills-test.sh and lint-helper-git-test.sh may change: the skills/build/ paths and Fix text they pin become skills/direct/, because US-1 moves those files
- 2026-12-01, 2026-12-01, P1 (direct): test/one-lane-files-test.sh may change: its folder becomes skills/direct (drop-build US-1.AC2 kept the shared files in build/; this spec's US-1 moves them), every file it lists still must exist
