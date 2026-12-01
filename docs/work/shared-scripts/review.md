# Shared build scripts live in an installed skill: final review

Verdict: FAIL
Spec: docs/work/shared-scripts/spec.md
Range: origin/main...1d843c3
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 68499eb, ec14c0b | yes | `test/lint-skill-paths-test.sh` runs the check on the real repo (exit 0, no output) and runs `wf base` through `$h/.claude/skills/direct/scripts/wf` in a home that links only folders holding a SKILL.md, comparing it with the repo's own `wf base`. With the scripts still in build/ that path does not exist, so the test fails. |
| US-1.AC2 | 6312f87 (guard) | yes | Mutation in the commit body (`if (!-f "skills/$x/SKILL.md")` -> `if (0)`) is a change to the check itself, which AC2 forbids. Re-applied in a scratch copy: both no-SKILL.md cases fail. A second mutation (`elsif (!-e ...)` -> `elsif (0)`) fails the missing-file case. The check does not exist at Base; AC2 became true in c6cd34d (US-1.AC1 green, same part P1), so a guard is right. |

Copy: `LANE wording: PASS` (no Python files changed).

## Full suite

First run: both lanes failed at start, `FAIL run-all: python3 has no pytest` (plain `python3` on this PC has no pytest). Re-run with `PYTEST_PYTHON=/home/lumbab/.local/share/constack/venv/bin/python3`:

```
LANE full: PASS start=1796138691 end=1796138771
LANE clean: PASS start=1796138691 end=1796138772 unset=<vendor token>,PUBLIC_BASE_URL
LANE wording: PASS start=1796138691 end=1796138691
```

## Out of Scope

none

- `wf scope`: `test/run-all.sh` changed but no part lists it. The change adds `test/lint-skill-paths.sh` to the suite, which the spec's Problem asks for ("fails the test suite"); no Out of Scope line excludes it. Decided (fable): add test/run-all.sh to P1's files: in the index, no code change.
- `wf` and the other moved scripts changed path text only (`wf`: one usage line and two Fix strings). No skillshare config changed. `install.sh` changed only its chmod list; its pruning of a dangling `skills/build` link was already on Base.

## Structure

`wf size`: none

none

`state-machine`: no lines. `dup-test-helpers`: no lines.

## Security

none

Coverage: the finder's report covered all 73 changed files (each changed source file with its callers; renames at 100% similarity skipped). Caller spot-checked: `skills/direct/scripts/check-red-green.sh:108` calls `"$here/wf" mode guard-patch`, as the report says.

Safe because: `test/lint-skill-paths.sh` treats file names and file contents as data only: it opens files read-only with a 3-argument open and only stats regex-limited captures, so no name or line it reads runs as a command. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-shared-scripts/af341f7f-fb94-411a-af5a-032e9b2a204e/scratchpad/sec-proof.sh` (files named `|touch PWNED_open` and `;touch PWNED_name;.md`, lines with `$(touch ...)`, backticks and `;touch ...`, in plain and git mode) -> `plain: exit=1`, `git: exit=1`, each printing only the `zz has no SKILL.md` line, then `SAFE: no PWNED file created`.

## Behaviour

none

### Notes

- test/lint-skill-paths.sh:7: in a git checkout, a tracked file with a non-ASCII name is listed quoted by `git ls-files` and skipped without a word (same tree as a plain folder exits 1). Common: no (measured: 0 of 198 tracked files have a quoted name). neither
- test/lint-skill-paths.sh:17: a sentence ending in a skill folder (`~/.claude/skills/direct.`) is flagged as `direct. has no SKILL.md`. Common: no (measured: 0 of 198 tracked files have a skill path ending in a full stop). neither
- test/lint-skill-paths.sh:7: during an unresolved merge, `git ls-files` lists a conflicted file once per stage, so each line prints 3 times. Common: no (measured: 0 of 1 checkouts of this branch are mid-merge). neither

## Verify

not run: no verify skill

0 minutes.

## Check warnings

- guard-patch P1 US-1.AC2 6312f87f: Mutation patch changes a test file (test/lint-skill-paths.sh) false alarm: `test/lint-skill-paths.sh` is the check itself, not a test; test-re.sh counts `test/lint-*.sh` as tests (index ruling Q2; TODOS.md line).

## Fix lines

- F01 merge origin/main and repoint its build/ paths: fixes US-1.AC1. origin/main moved ahead of the branch: 22 commits the branch lacks touch 8 files under `skills/build/` (decide.md, quality-reviewer.md, afk-loop, wf, and new files dup-test-helpers, dup-test-helpers-test.sh, model-acs-test.sh). Probe: a scratch worktree of HEAD, `git merge origin/main` -> 3 `CONFLICT (file location)` lines (dup-test-helpers, dup-test-helpers-test.sh, model-acs-test.sh) and `CONFLICT (content): Merge conflict in skills/final-review/SKILL.md`; with main's final-review taken, the check prints 15 `${CLAUDE_SKILL_DIR}/../build/...: build has no SKILL.md` lines; `model-acs-test.sh:54` still names `skills/build/references/decide.md` in a Fix text. Decided (fable): merge origin/main with a merge commit, move main's new skills/build/ files to the same paths under skills/direct/, take main's final-review content with ../build/ repointed to ../direct/, change model-acs-test.sh:54 to skills/direct/references/decide.md; done when skills/build is absent, the check prints nothing and exits 0, and the full suite passes; repo-relative paths in the check go to Out of Scope plus TODOS.md.

## OPEN

none
