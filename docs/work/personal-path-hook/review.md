# The global git hook refuses a commit that adds a personal home folder path: final review

Verdict: PASS
Spec: docs/work/personal-path-hook/spec.md
Range: origin/main...29c7891f36de60c3de9160114458bde2802dbb68
Mode: delta since 4330ba791840b3f0e18953a01e3a668e26091676
Date: 2026-12-07

## In short

- Passes: since the last review only a comment in the install script and the spec's limits changed, and both test runs passed.
- Next: do the two manual check steps in the spec, then open the pull request against main.
- Worth a look: two rare merge edge cases stay listed as notes under Behaviour; neither blocks.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | c7fc37e | yes | Tries: git-hooks/dispatch: hunk start line read one too high -> "home path: no line '  n.md:3'"; git-hooks/dispatch: pattern matches only /home/, not /Users/ -> "home path: no line '  n.md:3'". carried from 4330ba7 |
| US-1.AC2 | 7a700c8 | yes | Tries: git-hooks/dispatch: dropped the check on the character before /home -> "no personal path: blocked"; git-hooks/dispatch: removed lines scanned too -> "no personal path: blocked". carried from 4330ba7 |
| US-1.AC3 | bdc02e5 | yes | Tries: git-hooks/dispatch: exit 0 after a passing check -> "own pre-commit did not run after the path check"; git-hooks/dispatch: the repo hook's output thrown away after the check -> "own pre-commit did not run after the path check". carried from 4330ba7 |
| US-1.AC4 | 05050ca | yes | Tries: git-hooks/dispatch: the merge filter line removed -> "conflicted merge adding a home path: names the other branch's line"; git-hooks/dispatch: the merge filter keeps the lines the other branch brought instead of dropping them -> "conflicted merge adding a home path: commit went through". carried from 4330ba7 |

## Full suite

The full suite and the clean-checkout suite (no env file, 2 variables removed) both passed.

## Out of Scope

none

`wf scope` named install.sh (line 6, a header comment now saying the hooks also block staged home folder paths) and TODOS.md (four backlog entries); neither builds anything an Out of Scope line excludes.

## Structure

`wf size`: none
none

## Security

none

Files covered by the security finder: TODOS.md, install.sh, docs/work/personal-path-hook/spec.md, docs/work/personal-path-hook/index.md, docs/work/personal-path-hook/review.md, docs/work/personal-path-hook/breaker/F01/result.md. Caller spot-checked: install.sh:6 is a comment only; install.sh:37-43 still sets the global core.hooksPath to this repo's git-hooks folder, unchanged.

Safe because: the check only reads staged file names, staged lines and the merge parents' ids as text and prints them; nothing from a staged file name or line is ever run, also while a merge is in progress. Proof: `bash /tmp/pph-proof/proof.sh` and `bash /tmp/pph-review2/security/proof_merge.sh` (the previous review's proofs, run again at this head) -> both print `rc=1`, the blocked message naming that file at line 1, and `nothing executed`.

## Behaviour

none

### Notes

- git-hooks/dispatch:22: finishing a conflicted merge where the other branch's copy of the file is binary lets a new home folder path in that file through, exit 0, nothing printed; the previous reviewed commit refused it. Common: no (measured: 0 of 80 merge commits in this repo's history had a home folder path line dropped by the merge filter next to a binary file). Probe: `bash /tmp/pph-review2/behaviour/probes/binary-parent.sh`. origin/main lets the same commit through, so by this review's rule it is older than this branch, carried from 4330ba7
- git-hooks/dispatch:22: finishing a conflicted merge is refused when the resolution keeps the other branch's home folder path line word for word but moves it below a line both sides share (`c.md:5` named, exit 1); the way through is --no-verify or keeping the line order. Common: no (measured: 0 of 80 merge commits in this repo's history add a home folder path line against every parent). Probe: `bash /tmp/pph-review2/behaviour/probes/moved-line.sh`. Caused by this branch, carried from 4330ba7

The previous review's three notes on printed file names (a space, non-ASCII characters, diff.noprefix) are dropped: the spec's Out of Scope now chooses that behaviour.

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
