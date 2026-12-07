# The global git hook refuses a commit that adds a personal home folder path: final review

Verdict: PASS
Spec: docs/work/personal-path-hook/spec.md
Range: origin/main...91d3f5c04b307098e6256562b84520035ba91614
Mode: full
Date: 2026-12-07

## In short

- Passes: all three criteria are built, each test catches two deliberate breaks, and both test runs pass.
- Next: do the spec's two-step manual check in a scratch repo, then open the PR against origin/main.
- Worth a look: finishing a conflicted merge is refused for a home path the other branch already committed. Listed under Notes, not fixed.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | c7fc37e | yes | Tries: git-hooks/dispatch: pattern matches only /Users/ -> "home path: no line '  a.txt:1'"; git-hooks/dispatch: hunk start line read one too high -> "home path: no line '  n.md:3'" |
| US-1.AC2 | 7a700c8 | yes | Tries: git-hooks/dispatch: dropped the check on the character before /home -> "no personal path: blocked"; git-hooks/dispatch: removed lines scanned too -> "no personal path: blocked". The guard commit's Mutation block holds only a diffstat, not a full diff, so it was graded on these two breaks. |
| US-1.AC3 | bdc02e5 | yes | Tries: git-hooks/dispatch: exit 0 after a passing check -> "own pre-commit did not run after the path check"; git-hooks/dispatch: repo hook skipped for pre-commit -> "own pre-commit did not run after the path check" |

## Full suite

The full suite and the clean-checkout suite (no env file, 2 variables removed) both passed.

## Out of Scope

none

## Structure

`wf size`: none
none

## Security

none

Files covered by the security finder: git-hooks/dispatch, test/git-hooks-test.sh, docs/work/personal-path-hook/spec.md, docs/work/personal-path-hook/index.md, docs/work/personal-path-hook/breaker/P1/result.md. Caller spot-checked: install.sh:37-43 sets the global core.hooksPath to this repo's git-hooks folder, as the finder said.

Safe because: the new check only reads staged file names and lines as text inside awk and prints them; nothing from a staged file name or line is ever run. Proof: `/tmp/pph-proof/proof.sh` (stages a file named `$(touch PWNED1);`touch PWNED2`.md` whose line holds `$(touch PWNED3)` and a home path, then commits) -> `rc=1`, the blocked message naming that file at line 1, and `nothing executed`.

## Behaviour

none

### Notes

- git-hooks/dispatch:14: a merge with conflicts finished with git commit is refused for a home path the other branch already committed, because the staged diff against HEAD counts every merged-in line as added; the only way through is --no-verify, which also skips the repo's own hook. Common: no (measured: 20 of 1231 commits in this repo add a home folder path, and the merge must also hit a conflict). Caused by this branch.
- git-hooks/dispatch:16: a file name with a space is printed with a tab before the colon (`my notes.md<TAB>:1`). Common: no (measured: 0 of 294 tracked files have a space in their name). Caused by this branch.
- git-hooks/dispatch:16: a file name with non-ASCII characters or a quote is printed mangled (`/caf\303\251.md":2`). Common: no (measured: 0 of 294 tracked files have a name git quotes). Caused by this branch.
- git-hooks/dispatch:16: with diff.noprefix or diff.dstPrefix set, the wrong file name is printed (`tes.md:1`, `w/notes.md:1`). Common: no (measured: 0 of 2 diff prefix settings set in the global git config). Caused by this branch.

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
