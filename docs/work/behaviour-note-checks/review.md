# Behaviour note checks: final review

Verdict: PASS
Spec: docs/work/behaviour-note-checks/spec.md
Range: origin/main...abe9c30f5fff5663b17f17b63f61ca7a5d1bd142
Mode: delta since 4c0b6267d3c7324abc2e103dca922c9a3ea2fd94
Date: 2026-11-29

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 2c37488, 1e9f65f | yes | Re-judged (its test file changed since 4c0b626). Its assertions are unchanged: bare `Common: no.` fails as a finding and as a note, with the line number and the exact `Fix:`; the counted form, words before `<n> of <m>`, and `none` pass; `(measured: 10 rows)` fails. Commit 2d9de20 records that cutting the Behaviour regex to `Common: (yes\|no)` fails `US-1.AC1 [finding]`. |
| US-1.AC2 | 22d11a4, 495343f (guard) | yes | The guard adds a case where the file differs at the Range end but matches again at HEAD. Its Mutation patch (diff against HEAD instead of the Range end) was applied at abe9c30 and the test failed with `US-1.AC2 [Range end behind HEAD] line`. abe9c30 adds the reverse case: unchanged up to the Range end, changed after it, must not be flagged. AC2 already held before F02, because wf compared against `$end` at 4c0b626. |
| US-1.AC3 | efaf093, 0e1efef | yes | Re-judged. With the `cat-file -e "$sha:$path"` check removed from wf, the test fails at `US-1.AC3 [- wf:367: ...]`. |
| US-1.AC4 | 44f48b2 | yes | Asserts the full line, which keeps AC2's `Fix:` word for word and adds `After a re-run, drop "carried from <sha>" from the line.` It also asserts that the note rewritten with the probe output and no marker exits 0. Removing the added sentence from wf fails `US-1.AC4 [fix text] line`. |

Copy: `LANE wording: PASS`. It mutated nothing because the branch changes no Python file. `wf` is a bash script; each AC's test asserts its full `Fix:` text.

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

```
LANE full: PASS start=1795881437 end=1795881519
LANE clean: PASS start=1795881437 end=1795881519 unset=<vendor token>,PUBLIC_BASE_URL
LANE wording: PASS start=1795881437 end=1795881437
```

## Out of Scope

none

`wf scope` lists `TODOS.md` and `skills/final-review/assets/review-template.md` as files no ticket lists. `TODOS.md` gets the `wf check-plan` entry that the last round's Fable decision added. `review-template.md` is in part P1's `files:` list. Every Out of Scope line was checked against the 4c0b626..HEAD diff. Probes are not re-run automatically. Money and `older`/`neither` are not checked. The comparison is still the whole file. The awk still reads only `## Behaviour`. No old review file was rewritten. `wf check-plan` was not changed.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered every file in `git diff --stat 4c0b626...HEAD`, including the one changed block in `skills/build/scripts/wf` (the carried-note message at wf:559). It named these callers: `wf:706`, `afk-loop:78`, `final-review/SKILL.md:48,60` and `pr/SKILL.md:66`. I spot-checked `afk-loop:78,16-22`. It puts the first printed line, with `"` removed by `tr`, into `notify`. The new sentence adds only a hex sha and double quotes, and `tr` removes the quotes.

Safe because: every string the checker takes from review.md reaches git only as a hex sha verified with `rev-parse --verify <sha>^{commit}`, or as a path after `<sha>:` or after `--`, and never through a shell. The fix diff does not change this fact, so last round's proof was re-run at HEAD. Proof: `bash /tmp/tmp.Lz0l1FC9YX/proof.sh /home/lumbab/Developer/behaviour-note-checks/skills/build/scripts/wf` -> the five injected notes (lines 6-10) each print `note says "carried from" but names no <file>:<line> or no commit sha that exists`, then `exit=1`, then `PROOF OK: no file created by any injected note`.

## Behaviour

none

### Notes

- skills/build/scripts/wf:559: a note holding two copied-from markers (the reviewer appended the new one instead of replacing the old one), whose file changed. Pass 1 names only the first sha. After the reviewer drops that one, pass 2 prints the same line for the second sha. Common: no (measured: 0 of 24 real copied Behaviour bullets across 70 reviews hold two markers). Probe: `bash /tmp/bnc-probe.wbp0/probe.sh <wf>` case A. neither
- skills/build/scripts/wf:564: a new note whose own words say it was copied over from the old review, with no sha, is failed as a copied note with no sha. Common: no (measured: 0 of 24 real copied-note bullets lack a sha). Probe: `bash /tmp/tmp.4L37sXW3g2/old-notes.sh <wf>` N1 -> rc=1. neither
- skills/build/scripts/wf:568: a copied note citing a path with a space (`my dir/a.sh:1`), unchanged since its sha, is told it names no file. Common: no (measured: 0 of 24 real copied-note bullets cite a path with a space). Probe: same script, N2 -> rc=1. neither
- skills/build/scripts/wf:503: a `- ` line of probe output inside a fenced block under Behaviour is told to add a measured count. A reviewer who follows the carried-note Fix and pastes a diff can hit it. Common: no (measured: 0 of 70 real reviews have such a line). Probe: same script, N3 -> rc=1 at line 17. neither
- skills/build/scripts/wf:559: the US-1.AC4 drop sentence quotes the copied-from marker in lowercase (the awk at wf:569 reads `tolower($0)`), so a note written with a capital C holds no exact match for the quoted text. An exact-string edit changes nothing (rc=1); deleting the marker as written gives rc=0. Money: no. Common: yes (measured: 4 of 9 real changed-file copied notes across 70 reviews use a capital C). Probe: `bash /tmp/tmp.4L37sXW3g2/b2.sh <wf>`. neither. Decided (fable): Out of Scope line plus a TODOS.md entry, no code change; the check fails closed and both clauses of US-1.AC4 hold

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix tickets

none

## OPEN

none
