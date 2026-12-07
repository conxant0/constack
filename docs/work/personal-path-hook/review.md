# The global git hook refuses a commit that adds a personal home folder path: final review

Verdict: PASS
Spec: docs/work/personal-path-hook/spec.md
Range: origin/main...13aa7e4b6ede7e814b2fcd5e1c0eb32d8b5a1d40
Mode: full
Date: 2026-12-07

## In short

- Passes: every criterion's test caught two deliberate breaks, both test runs passed, and no security or blocking behaviour problem was found.
- Next: do the two manual check steps in the spec, then open the pull request against main.
- Worth a look: half your checkouts, the product repo included, set their own hooks folder, so this check never runs there (older than this branch).

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | c7fc37e | yes | Tries: git-hooks/dispatch: hunk start line read one too high -> "home path: no line '  n.md:3' / '  a.txt:1'"; git-hooks/dispatch: pattern narrowed to /Users only -> "home path: no line '  a.txt:1'" |
| US-1.AC2 | 7a700c8 | yes | Tries: git-hooks/dispatch: user-name class widened to match an angle-bracket placeholder -> "no personal path: blocked (ok.md:1)"; git-hooks/dispatch: guard on the character before /home removed -> "no personal path: blocked (ok.md:2)"; also removed lines scanned -> "no personal path: blocked". The guard commit's Mutation block holds a diffstat, not the patch, so the guard was judged by these tries. |
| US-1.AC3 | bdc02e5 | yes | Tries: git-hooks/dispatch: exit 0 after a passing check -> "own pre-commit did not run after the path check"; git-hooks/dispatch: the repo hook skipped for pre-commit -> "own pre-commit did not run after the path check" |
| US-1.AC4 | 05050ca | yes | Tries: git-hooks/dispatch: merge filter result left unused -> "conflicted merge: blocked for the other branch's line"; git-hooks/dispatch: exit 0 after a passing merge commit, before the repo hook -> "conflicted merge: own pre-commit did not run" |

## Full suite

The full suite and the clean-checkout suite (no env file, 2 variables removed) both passed.

## Out of Scope

none

`wf scope` named install.sh (line 6, a header comment now saying the hooks also block staged home folder paths) and TODOS.md (four backlog entries); neither builds anything an Out of Scope line excludes. The spec has no Changes without a test section.

## Structure

`wf size`: none
none

## Security

none

Files covered by the security finder: TODOS.md, install.sh, git-hooks/dispatch, test/git-hooks-test.sh, docs/work/personal-path-hook/spec.md, docs/work/personal-path-hook/index.md, docs/work/personal-path-hook/review.md, docs/work/personal-path-hook/breaker/F01/result.md, docs/work/personal-path-hook/breaker/P1/result.md. Caller spot-checked: install.sh:37-43 sets the global core.hooksPath to this repo's git-hooks folder, and git-hooks/pre-commit is a symlink to dispatch, as the finder said.

Safe because: the check only reads staged file names, staged lines and the merge parents' ids as text and prints them; nothing from a staged file name or line is ever run, also while a merge is in progress. Proof: `bash /private/tmp/claude-501/s/406176456264/scratchpad/security/proof.sh` and `bash /private/tmp/claude-501/s/406176456264/scratchpad/security/proof_merge.sh` -> both print `rc=1`, the blocked message naming the file at line 1, and `nothing executed`.

## Behaviour

none

### Notes

- install.sh:37: a repo that sets its own core.hooksPath (the product repo's .githooks) never runs dispatch, so a staged home folder path is committed, exit 0. Common: yes (measured: 12 of 24 checkouts in the Developer folder set a local core.hooksPath). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug0-local-hookspath.sh` -> `rc=0`, `committed n.md`; origin/main gives the same reply, so older than this branch
- git-hooks/dispatch:14: a byte that is not valid UTF-8 earlier in the staged diff makes macOS awk stop, so a later file's home folder path is committed, exit 0, with an awk error printed. Common: no (measured: 1 of 4143 tracked text files in the product repo and 0 of 296 here are not UTF-8). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug1-nonutf8.sh` -> awk error, `rc=0`; origin/main prints nothing, so caused by this branch
- git-hooks/dispatch:17: with diff.interHunkContext set, the hook names the wrong line (`a.txt:3` for a path on line 5); the commit is still refused. Common: no (measured: 0 of 24 checkouts set diff.interHunkContext). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug2-interhunk.sh` -> `a.txt:3`, `rc=1`; caused by this branch
- git-hooks/dispatch:14: a textconv diff driver that changes the text hides the path, exit 0. Common: no (measured: 0 of 24 checkouts set a diff textconv). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug4-textconv.sh` -> `rc=0`; origin/main gives the same reply, so older than this branch
- git-hooks/dispatch:22: finishing a conflicted merge where the other branch's copy of the file is binary lets a new home folder path in that file through, exit 0, nothing printed. Common: no (measured: 0 of 0 conflicted merges finished through this new hook; normal path: needs a file binary on one side and text on the other). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug5-merge-binary-parent.sh` -> `rc=0`; origin/main gives the same reply, so older than this branch
- git-hooks/dispatch:22: finishing a conflicted merge is refused when the resolution keeps the other branch's home folder path line word for word but moves it below a line both sides share (`c.md:4`, exit 1); the way through is --no-verify or keeping the line order. Common: no (measured: 0 of 0 conflicted merges finished through this new hook; normal path: needs a moved line that holds a home folder path). Probe: `bash /private/tmp/claude-501/s/406176456264/scratchpad/behaviour/bug6-merge-moved-line.sh` -> `c.md:4`, `rc=1`; caused by this branch

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
