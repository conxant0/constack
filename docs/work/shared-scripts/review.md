# Shared build scripts live in an installed skill: final review

Verdict: PASS
Spec: docs/work/shared-scripts/spec.md
Range: origin/main...4671596
Mode: delta since 1d843c3
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 68499eb, ec14c0b, 6f86ea2 | yes | Re-judged (red 6f86ea2 in range). `test/lint-skill-paths-test.sh:12` runs the check on the merged repo (exit 0, no output), `:14-18` runs `wf base` through `$h/.claude/skills/direct/scripts/wf` in a home linking only folders with a SKILL.md, and `:20-26` (6f86ea2) resolves every `${CLAUDE_SKILL_DIR}/../` path in the installed skills. Mutation in a scratch worktree: `skills/final-review/SKILL.md:19` `../direct/` -> `../build/` makes both the real-repo case and the sibling-path case fail. The branch contains origin/main (merge-base = origin/main = d145d0f). |
| US-1.AC2 | 6312f87 (guard) | yes | Re-judged (its test file changed in range). The change in range only adds AC1's sibling-path case; the AC2 cases (`:34-40`) and `test/lint-skill-paths.sh` are unchanged since 1d843c3, so the previous mutations (`if (!-f ...)` -> `if (0)`, `elsif (!-e ...)` -> `elsif (0)`) still apply. |

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}` with `PYTEST_PYTHON=/home/lumbab/.local/share/constack/venv/bin/python3`:

```
LANE full: PASS start=1796146208 end=1796146248
LANE clean: PASS start=1796146208 end=1796146248 unset=<vendor token>,PUBLIC_BASE_URL
```

## Out of Scope

none

- `wf scope`: no lines. `skills/build` is gone at HEAD. Moved files differ from main only in `build` -> `direct` path text (`decide.md`, `wf` usage line and two Fix strings, `lint-helper-git-test.sh`, `modes-test.sh` case per ruling). No skillshare config changed; no `wf` command renamed.
- The Out of Scope line about `model-acs-test.sh:54` and `TODOS.md:7` describe a path main's own 6b1798c already removed: the file at HEAD matches main byte for byte and names no `skills/` path. Stale wording, nothing built against the spec. Decided (fable): drop the `:54` clause from the spec's Out of Scope line and the example from `TODOS.md:7`; earlier index rulings stay as history; no code change.

## Structure

`wf size`: none

none

`state-machine`: no lines. `dup-test-helpers`: no lines.

## Security

none

Coverage: the finder's report covered all 64 files in `git diff --name-only 1d843c3...HEAD`, each changed source file with its callers. Caller spot-checked: `skills/direct/scripts/check-red-green.sh:86` calls `"$here/wf" mode guard-patch`, and `wf:541` accepts only `delivers|guard-patch`, as the report says.

Safe because: `test/lint-skill-paths.sh` (unchanged since 1d843c3) treats file names and file contents as data only: it opens files read-only with a 3-argument open and only stats regex-limited captures, so no name or line it reads runs as a command. Proof (previous command re-run at HEAD): `bash /tmp/claude-1000/-home-lumbab-Developer-shared-scripts/af341f7f-fb94-411a-af5a-032e9b2a204e/scratchpad/sec-proof.sh` -> `plain: exit=1`, `git: exit=1`, each printing only the `zz has no SKILL.md` line, then `SAFE: no PWNED file created`.

## Behaviour

none

### Notes

- test/lint-skill-paths.sh:7: in a git checkout, a tracked file with a non-ASCII name is listed quoted by `git ls-files` and skipped without a word (same tree as a plain folder exits 1). Common: no (measured: 0 of 198 tracked files have a quoted name). neither carried from 1d843c3
- test/lint-skill-paths.sh:17: a sentence ending in a skill folder (`~/.claude/skills/direct.`) is flagged as `direct. has no SKILL.md`. Common: no (measured: 0 of 198 tracked files have a skill path ending in a full stop). neither carried from 1d843c3
- test/lint-skill-paths.sh:7: during an unresolved merge, `git ls-files` lists a conflicted file once per stage, so each line prints 3 times. Common: no (measured: 0 of 1 checkouts of this branch are mid-merge). neither carried from 1d843c3

## Verify

not run: no verify skill

0 minutes.

## Check warnings

- guard-patch P1 US-1.AC2 6312f87f: Mutation patch changes a test file (test/lint-skill-paths.sh) false alarm: `test/lint-skill-paths.sh` is the check itself, not a test; test-re.sh counts `test/lint-*.sh` as tests (index ruling Q2; TODOS.md line).
- guard-patch F01 US-1.AC2 6312f87f: Mutation patch changes a test file (test/lint-skill-paths.sh) false alarm: same guard commit and patch as the line above, logged again when F01 ran (index ruling Q2).

## Fix lines

none

## OPEN

none
