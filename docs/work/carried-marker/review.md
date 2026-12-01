# Quote the carried marker as written: final review

Verdict: PASS
Spec: docs/work/carried-marker/spec.md
Range: origin/main...f77b619b1588d0122c15cf46c1817ea2703d517c
Mode: full
Date: 2026-11-30

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 4a76bd9 | yes | Exact-string grep for `drop "Carried from $S"`: a lowercased quote fails it. |
| US-1.AC2 | 5272db6 (guard) | yes | Mutation in the commit body (marker cut from the lowercased line) fails `US-1.AC2 [uppercase sha]`. AC2 was made true by AC1's green in the same part. |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796049465 end=1796049744
LANE clean: PASS start=1796049465 end=1796049738 unset=<vendor token>,PUBLIC_BASE_URL
LANE wording: PASS start=1796049465 end=1796049465

## Out of Scope

none. `wf scope` lists `TODOS.md` (no part names it): the diff only deletes the todo entry this feature closes, which no Out of Scope line excludes. Both Out of Scope lines hold: the flag's opening still prints `note carried from <lowercase sha>`, and the flag condition is unchanged (only a fourth output field was added).

## Structure

`wf size`: none
none

## Security

none. Finder coverage: `skills/build/scripts/wf` (`check_review`, carried-note loop and awk block), test file, spec, index and TODOS.md read. Spot-checked caller: `skills/build/scripts/afk-loop:90` runs `"$wf" check-review "$dir/review.md"` and pipes the first line through `tr -d '"'` into `notify`, as the finder said.

Safe because: the quoted marker is only the text the `carried from [0-9a-f]{4,}` match covers on the note's line, printed to stdout and never run, used as a path or passed to git. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-carried-marker/af566b9a-709d-40d2-b935-086f3c89b60a/scratchpad/proof/marker-only-printed.sh` (a note holding `$(touch ...)`, backticks and `"; touch ...` around `CaRRied FROM <UPPER SHA>`) -> `After a re-run, drop "CaRRied FROM C64ED1AB33A77F6D4C5B20352616ED83215261D9" from the line.` / `files created by note text: 0` / `PROOF OK: marker is exactly the matched text`.

## Behaviour

none

### Notes

- skills/build/scripts/wf:590: a note holds the marker twice and the first one is followed by a hex-looking word (face), so that word is read as the sha and the flag says the note names no sha that exists. Common: no (measured: 0 of 78 real carried notes hold the marker twice). older
- skills/build/scripts/wf:590: a note holds the marker twice; after the first quoted marker is removed, the next run asks to drop the second. Common: no (measured: 0 of 78 real carried notes hold the marker twice). neither

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix tickets

none

## OPEN

none
