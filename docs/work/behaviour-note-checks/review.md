# Behaviour note checks: final review

Verdict: FAIL
Spec: docs/work/behaviour-note-checks/spec.md
Range: origin/main...4c0b6267d3c7324abc2e103dca922c9a3ea2fd94
Mode: full
Date: 2026-11-28

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 2c37488, 1e9f65f | yes | Bare `Common: no.` fails as a finding and as a note, with the line number and the exact `Fix:` text; the counted form, words before `<n> of <m>`, and `none` pass; `(measured: 10 rows)` and two other forms with no `<n> of <m>` inside the brackets fail. |
| US-1.AC2 | 22d11a4 | no | Mutation: mutations/US-1.AC2.diff; bash skills/build/scripts/test/check-review-warnings-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC3 | efaf093, 0e1efef | yes | No `<file>:<line>`, a sha that is not a commit, no sha at all, and `wf:367` missing at that sha each give exit 1 and the exact line and `Fix:`. |

US-1.AC2 (F02): comparing the cited file against HEAD instead of the Range end still passes the test, because in every AC2 case the Range end is the throwaway repo's HEAD.

Copy: `LANE wording: PASS`. It mutated nothing, because the branch changes no Python file. `wf` is a bash script, so no wording check covered it. By hand: each AC's test asserts its full `Fix:` text.

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3` (any python3 with pytest works): fail (the command line could not run)

As run from the committed index:

```
LANE full: FAIL start=1795880142 end=1795880142
  bash: -c: line 1: syntax error near unexpected token `('
  bash: -c: line 1: `test/run-all.sh ~/.local/share/constack/venv/bin/python3 (any python3 with pytest works)'
LANE clean: FAIL start=1795880142 end=1795880143 unset=<vendor token>,PUBLIC_BASE_URL
  bash: -c: line 1: syntax error near unexpected token `('
  bash: -c: line 1: `test/run-all.sh ~/.local/share/constack/venv/bin/python3 (any python3 with pytest works)'
LANE wording: PASS start=1795880142 end=1795880142
```

Re-run from a scratch checkout of 4c0b626 whose index line had the trailing `(any python3 with pytest works)` removed. This is not the result for the committed index:

```
LANE full: PASS start=1795880223 end=1795880295
LANE clean: PASS start=1795880223 end=1795880295 unset=<vendor token>,PUBLIC_BASE_URL
LANE wording: PASS start=1795880223 end=1795880223
```

The failure is the index's `Test command:` line (index.md:6, set in 3418eec): review-lanes strips the backticks and runs the whole line, so the note after the command reaches bash. Decided (fable): remove the note from index.md:6 by hand (done in ruling commit a9168c9), plus an Out of Scope line and a TODOS.md entry for making `wf check-plan` reject text after the command.

## Out of Scope

none

`wf scope` listed all four changed non-doc files as "no ticket lists it under Files". They are exactly the `files:` list of part P1 in the index; /direct writes parts, not ticket files. Each Out of Scope line was checked against the diff: no probe re-run, no Money or `older`/`neither` check, a whole-file diff, the awk reads only `## Behaviour` (not the AC table or Verify), and no existing review file was rewritten.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered `skills/build/scripts/wf` (the usage text, the new Behaviour rule in `check_review`'s awk, the new carried-note block) and read the test file, spec, index, `review-template.md` and `behaviour.md`. Callers it named: `wf:706`, `afk-loop:78`, `final-review/SKILL.md:48,60`, `pr/SKILL.md:66`. Spot-checked `afk-loop:78`: it runs `wf check-review` on a PASS review and only puts the first printed line into a notify string.

Safe because: every string the checker takes from review.md reaches git only as a hex sha verified with `rev-parse --verify <sha>^{commit}`, or as a path after `<sha>:` or after `--`, and never through a shell. Proof: `/tmp/tmp.Lz0l1FC9YX/proof.sh skills/build/scripts/wf` (scratchpad; it writes five carried notes whose paths or shas are `$(touch M/pwn1)`, `` `touch M/pwn2` ``, `--output=M/pwn3`, `a.sh;touch$IFS M/pwn4` and `carried from --output=M/pwn5`, then runs `wf check-review` in a throwaway repo) -> each of the five lines prints `note says "carried from" but names no <file>:<line> or no commit sha that exists`, `exit=1`, `PROOF OK: no file created by any injected note`.

## Behaviour

- skills/build/scripts/wf:559: a delta-run note copied from commit S, whose file changed between S and the reviewed commit. The reviewer gets `Fix: re-run the note's probe and paste its output, or drop the note.` Following the first half (re-run, paste the output) leaves the copied-from marker on the line, so the next pass prints the same line word for word; only removing that marker, which neither the `Fix:` nor `references/behaviour.md` says, clears it. After 2 passes step 7 moves it to OPEN and sets FAIL, which stops an AFK run on a note that was re-measured. Money: no. Common: yes (measured: 9 of 24 carried Behaviour notes across 70 real reviews in constack and two product repos get this message). Probe: `bash /tmp/tmp.bI1EGLPxLn/p1-carried-fix-loops.sh` -> pass 2 (output pasted): the same "cites a.sh, which changed between 59b5207 and the reviewed commit 7a206c44a" line exit 1; pass 3 (marker removed): exit 0. Base gives exit 0 at every pass. Decided (fable): new US-1.AC4; the Fix keeps its current sentence word for word and appends one sentence telling the reviewer to drop the copied-from marker after a re-run (F01)

### Notes

- skills/build/scripts/wf:564: a new note whose own words say it was copied over from the previous review is failed as a copied note with no sha. Common: no (measured: 0 of 24 real copied-note bullets lack a sha). This review's own first draft hit it three times, by quoting the marker while describing the finding above. neither
- skills/build/scripts/wf:568: a carried note citing a path with a space (`my dir/a.sh:1`), unchanged since its sha, is told it names no file. Common: no (measured: 0 of 24 real carried-from bullets lack a path token). neither
- skills/build/scripts/wf:503: a `- ` line of probe output inside a fenced block under Behaviour is told to add a measured count. Common: no (measured: 0 of 70 real reviews have such a line). neither

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix tickets

F01 Carried-note Fix says to drop the marker after a re-run: fixes the Behaviour finding at wf:559 (US-1.AC4).
F02 AC2 test with a Range end behind HEAD: fixes US-1.AC2 (test checks the AC: no).

## OPEN

none
