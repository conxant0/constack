# Shared build scripts live in an installed skill: build index

Spec: docs/work/shared-scripts/spec.md
Branch: feature/shared-scripts
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | shared-scripts | none | done 6312f87f |
| F01 | merge origin/main and repoint its build/ paths | none | done c764760e |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: test/lint-skill-paths.sh, test/lint-skill-paths-test.sh, test/one-lane-files-test.sh, TODOS.md, skills/build/, skills/direct/, skills/pr/SKILL.md, skills/unblock/SKILL.md, skills/resolve/SKILL.md, skills/spec/SKILL.md, skills/encode-comments/SKILL.md, skills/final-review/SKILL.md, CLAUDE.md, README.md, hooks/prune-merged-worktrees.sh, install.sh, test/run-all-test.sh, test/lint-portable.sh, test/lint-portable-test.sh, test/run-all.sh
- F01: US-1.AC1; files: skills/direct/scripts/dup-test-helpers, skills/direct/scripts/test/dup-test-helpers-test.sh, skills/direct/scripts/test/model-acs-test.sh, skills/final-review/SKILL.md, skills/direct/scripts/test/removed-acs-test.sh, test/lint-skill-paths-test.sh; fixes: review.md Fix lines F01 (OPEN item: origin/main moved ahead)

## Rulings
- 2026-12-01, 2026-12-01, P1 (direct): every test under skills/build/scripts/test moves to skills/direct/scripts/test unchanged except paths; test/run-all-test.sh, test/lint-portable-test.sh, questions-test.sh, fix-lines-skills-test.sh and lint-helper-git-test.sh may change: the skills/build/ paths and Fix text they pin become skills/direct/, because US-1 moves those files
- 2026-12-01, 2026-12-01, P1 (direct): test/one-lane-files-test.sh may change: its folder becomes skills/direct (drop-build US-1.AC2 kept the shared files in build/; this spec's US-1 moves them), every file it lists still must exist
- Q1 (fable): the lint scanned untracked files (helper worktrees, venvs); reproduced: a nested worktree copy under .claude/worktrees gave 8 lines, exit 1; decided: in a git repo list files with git ls-files, else find, new red case, no existing test line changed; why: the story's promise holds in an orchestrated run.
- Q2 (fable): WARN guard-patch US-1.AC2 says the Mutation changes a test file; reproduced: test-re.sh counts test/lint-skill-paths.sh as a test, and the patch applied by hand fails both no-SKILL.md cases; decided: false positive, no code change, TODOS line for test-re.sh; why: the smaller change.
- 2026-12-02, final-review (fable): origin/main is 22 commits ahead and merging it gives 4 conflicts plus 15 ${CLAUDE_SKILL_DIR}/../build/ lines in final-review/SKILL.md; decided: fix line F01 merges origin/main with a merge commit, moves main's new skills/build/ files to skills/direct/, repoints final-review's ../build/ to ../direct/, fixes model-acs-test.sh:54's Fix path; Out of Scope line for repo-relative paths in the check; why: preference 2, the story's promise holds (paths into build/ would not install)
- 2026-12-02, final-review (fable): test/run-all.sh changed but no part listed it; decided: add it to P1's files:, no code change; why: preference 3, existing behaviour stays (the spec's Problem asks the check to fail the suite and run-all-test.sh:26 pins it)
- 2026-12-02, F01 (final-review): skills/direct/scripts/test/model-acs-test.sh may change: its Fix text at :54 names skills/build/references/decide.md and becomes skills/direct/references/decide.md
- 2026-12-02, F01 (fable): spec US-1.AC1 failed check-spec rule 4 (file paths) and was stale (main 27 ahead, adds removed-acs-test.sh); reproduced: wf gate --direct printed spec.md:18 file path; decided: reword the Given's parenthetical with no paths, counts or date, Then word for word; why: preference 4, /spec rule 4 bans file paths
- 2026-12-02, F01 (fable): F01 files: lacked removed-acs-test.sh and the test the red commit touches; reproduced: trial merge places removed-acs-test.sh under skills/direct/scripts/test; decided: add skills/direct/scripts/test/removed-acs-test.sh and test/lint-skill-paths-test.sh to F01's files:; why: preference 2, the smaller change
- 2026-12-02, F01 (fable): commit shape for F01; reproduced: both guard and red shapes pass delivers and green, check-red-green exits 1 on 6 pre-existing frozen lines (825906f4, 6c1a0264) not about F01; decided: merge origin/main taking main's side of final-review's 2 conflict hunks, then test(US-1.AC1): red adding a sibling-path case to test/lint-skill-paths-test.sh (no existing line changed), then feat(US-1.AC1): green repointing final-review ../build/ to ../direct/ and model-acs-test.sh:54; why: preference 4, a guard needs the AC true before its part
- 2026-12-02, F01 (direct): skills/direct/scripts/test/modes-test.sh may change: the checks.conf-one-folder-above case uses guard-patch instead of the wording mode main's d145d0f removed; same assertion, still fails with the file missing
- 2026-12-02, P1 (fable): test/lint-skill-paths-test.sh may change: 825906f4 stripped two trailing comments and 6c1a0264 added the docs/ and DECISIONS.md history cases, no assertion removed or loosened
- 2026-12-02, F01 (fable): modes-test.sh edited in 05f1866 after main removed the wording mode; reproduced: old case fails with usage: wf mode delivers|guard-patch, new case passes and still fails with the checks.conf write removed and with 1d843c3's wf:502 mutation; decided: keep 05f1866, no escalation; why: preference 3, keeps the only check of wf's default config path
- 2026-12-02, final-review (fable): spec Out of Scope line and TODOS.md:7 name model-acs-test.sh:54's skills/build path; reproduced: main's 6b1798c removed that line, file at HEAD equals origin/main's blob, grep finds no skills/ path; decided: drop the :54 clause from the Out of Scope line and the example from TODOS.md:7, earlier rulings stay as history, no code change; why: preference 2, the smaller change
