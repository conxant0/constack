# The global git hook refuses a commit that adds a personal home folder path: final review

Verdict: PASS
Spec: docs/work/personal-path-hook/spec.md
Range: origin/main...09487ff985759426892d11ae589912dc58ee6482
Mode: delta since 91d3f5c04b307098e6256562b84520035ba91614
Date: 2026-12-07

## In short

- Passes: the conflicted merge fix is built, all four criteria have tests that caught two deliberate breaks each, and both test runs passed.
- Next: do the two manual check steps in the spec, then open the pull request against main.
- Worth a look: five rare edge cases are listed as notes under Behaviour; none blocks, and none showed up in this repo's 80 past merges.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | c7fc37e | yes | Tries: git-hooks/dispatch: hunk start line read one too high -> "home path: no line '  n.md:3'"; git-hooks/dispatch: pattern matches only /home/, not /Users/ -> "home path: no line '  n.md:3'" |
| US-1.AC2 | 7a700c8 | yes | Tries: git-hooks/dispatch: dropped the check on the character before /home -> "no personal path: blocked"; git-hooks/dispatch: removed lines scanned too -> "no personal path: blocked". The guard commit's Mutation block holds only a diffstat, not a full diff, so it was graded on these two breaks. |
| US-1.AC3 | bdc02e5 | yes | Tries: git-hooks/dispatch: exit 0 after a passing check -> "own pre-commit did not run after the path check"; git-hooks/dispatch: the repo hook's output thrown away after the check -> "own pre-commit did not run after the path check" |
| US-1.AC4 | c78ee47 | yes | Tries: git-hooks/dispatch: the merge filter line removed -> "conflicted merge adding a home path: names the other branch's line"; git-hooks/dispatch: the merge filter keeps the lines the other branch brought instead of dropping them -> "conflicted merge adding a home path: commit went through" |

## Full suite

The full suite and the clean-checkout suite (no env file, 2 variables removed) both passed.

## Out of Scope

none

## Structure

`wf size`: none
none

## Security

none

Files covered by the security finder: git-hooks/dispatch, test/git-hooks-test.sh, docs/work/personal-path-hook/spec.md, docs/work/personal-path-hook/index.md, docs/work/personal-path-hook/review.md, docs/work/personal-path-hook/breaker/F01/result.md. Caller spot-checked: install.sh:37-43 sets the global core.hooksPath to this repo's git-hooks folder, and every hook name in git-hooks links to dispatch, as the finder said.

Safe because: the check only reads staged file names, staged lines and the merge parents' ids as text and prints them; nothing from a staged file name or line is ever run, also while a merge is in progress. Proof: `bash /tmp/pph-proof/proof.sh` (the previous review's proof, run again at this head) and `bash /tmp/pph-review2/security/proof_merge.sh` (the same hostile file name and line, staged while finishing a conflicted merge) -> both print `rc=1`, the blocked message naming that file at line 1, and `nothing executed`.

## Behaviour

none

### Notes

- git-hooks/dispatch:16: a file name with a space is printed with a tab before the colon (`my notes.md<TAB>:1`). Common: no (measured: 0 of 296 tracked files have a space in their name). Caused by this branch.
- git-hooks/dispatch:16: a file name with non-ASCII characters or a quote is printed mangled (`/caf\303\251.md":2`). Common: no (measured: 0 of 296 tracked files have a name git quotes). Caused by this branch.
- git-hooks/dispatch:16: with diff.noprefix or diff.dstPrefix set, the wrong file name is printed (`tes.md:1`, `w/notes.md:1`). Common: no (measured: 0 of 2 diff prefix settings set in the global git config). Caused by this branch.
- git-hooks/dispatch:22: finishing a conflicted merge where the other branch's copy of the file is binary lets a new home folder path in that file through, exit 0, nothing printed; the previous reviewed commit refused it. Common: no (measured: 0 of 80 merge commits in this repo's history had a home folder path line dropped by the merge filter next to a binary file). Probe: `bash /tmp/pph-review2/behaviour/probes/binary-parent.sh`. origin/main lets the same commit through, so by this review's rule it is older than this branch.
- git-hooks/dispatch:22: finishing a conflicted merge is refused when the resolution keeps the other branch's home folder path line word for word but moves it below a line both sides share (`c.md:5` named, exit 1); the way through is --no-verify or keeping the line order. Common: no (measured: 0 of 80 merge commits in this repo's history add a home folder path line against every parent). Probe: `bash /tmp/pph-review2/behaviour/probes/moved-line.sh`. Caused by this branch.

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
