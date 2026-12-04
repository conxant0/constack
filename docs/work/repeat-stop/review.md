# A criterion that fails the final review again gets a decision, not another fix line: final review

Verdict: PASS
Spec: docs/work/repeat-stop/spec.md
Range: 02c0bc9cf363f38a93abae67dbc0f2ce21ae17ad...4f4abd0921854639be7f06fe03f9fbc43a8682dc
Mode: full
Date: 2026-12-04

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ae04909 | yes | Tries: skills/direct/scripts/repeat-check: count a fix line only when fixes holds "Acceptance criteria row" -> US-1.AC1: fixes cites the row after the section; skills/direct/scripts/repeat-check: print the no rows in reverse review order (sort -r) -> US-1.AC1: two criteria back, in the review's order |
| US-1.AC2 | cf18f7b | yes | Tries: skills/direct/scripts/repeat-check: match ids by substring (index) instead of whole id -> US-1.AC2: the only fix line is for US-1.AC21; skills/direct/scripts/repeat-check: drop the check that the fix line lists the AC -> US-1.AC2: a fix line cites the criterion's row but lists only another criterion |
| US-1.AC3 | 15563dc | yes | Tries: skills/direct/scripts/repeat-check: "used" from one counted fix line (-gt 0) -> US-1.AC3: a tighten decision and one fix line; skills/direct/scripts/repeat-check: ruling match needs a ";" after the choice -> US-1.AC3: the ruling line exactly as the criterion writes it |
| US-1.AC4 | 0cfa505 | yes | Tries: skills/direct/scripts/repeat-check: name the first counted fix line, not the lowest -> US-1.AC4: a tighten decision and a second fix line; skills/direct/scripts/repeat-check: "used" only from three counted fix lines (-gt 2) -> US-1.AC4: a tighten decision and a second fix line |
| US-1.AC5 | 275505b | yes | Tries: skills/direct/scripts/repeat-check: tighten wins over manual check -> US-1.AC5: a manual check decision after a tighten decision; skills/direct/scripts/repeat-check: manual check state prints the "used" Fix -> US-1.AC5: graded no after a manual check decision |
| US-1.AC6 | 5c8f10b | yes | Tries: skills/direct/scripts/repeat-check: drop the readable (-r) check -> US-1.AC6: an index that exists but cannot be read; skills/direct/scripts/repeat-check: drop the ## Parts check -> US-1.AC6: an index with no Parts section |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796373552 end=1796373711
LANE clean: PASS start=1796373552 end=1796373711 unset=2

`wf red`: no missing red commits.

## Out of Scope

none. `wf scope` listed no unplanned file. No Out of Scope line was built: grader.md and the breaker prompts are unchanged, no ai-agent-a3-look file changed, and no spec look check or breaker fresh try was added.

Changes without a test: all four wording lines happened (skills/final-review/SKILL.md:60-65 Repeats; skills/direct/references/decide.md:13-15 escalation item and repeat pick rule).

## Structure

`wf size`: none
none. `state-machine` and `dup-test-helpers` printed nothing.

## Security

none. The finder's Coverage named all 11 files in `git diff --name-only 02c0bc9...HEAD`: skills/direct/scripts/repeat-check (every block; callers skills/final-review/SKILL.md:60, skills/direct/scripts/test/repeat-check-test.sh:3, skills/direct/scripts/test/repeat-check-breaker-test.sh:3, test/run-all.sh:10), both test files read, and every doc file read. Spot-checked caller: skills/final-review/SKILL.md:60 runs `repeat-check <index> docs/work/<feature>/review.md` before any fix line, as the report says. NO FINDINGS.

Safe because: repeat-check only reads the two files it is given; text inside them (`$(...)`, backticks, `*`) runs nothing and writes nothing. Proof: `bash /tmp/rs-sec.qPB2/proof.sh` (writes an index and review holding `$(touch pwned1)`, `` `touch pwned2` ``, `*`, `$(touch pwned3)` to `$(touch pwned5)`, hashes every file before and after the run) -> `exit=1`, `files unchanged: yes`, `no pwned files`, `FAIL repeat US-1.AC2: graded no again after fix line F03. Fix: write no fix line ...`.

## Behaviour

none

### Notes

- skills/direct/scripts/repeat-check:20 and :33: a second run of the check before the round's fix lines are built (an AFK stop with an OPEN item, then a resume) turns a fresh `tighten` ruling on an AC that already has 2+ counted fix lines into "the one extra tightening is used"; a `todo` fix line written this round also counts. Common: no (measured: 3 of 10 ACs with 2+ counted fix lines sit on an unfinished feature, all 3 on ai-agent-a3-look, which the spec's Out of Scope leaves to the owner by hand; normal path: `wf gate --final` refuses a `todo` part, and step 8 runs the check once, before any Parts line is written). The "ask the owner" line staying until the row is re-graded is US-1.AC5 as written. Probe: `bash /tmp/rc-probe.N2Gn/a3/probe.sh` and `bash /tmp/rc-probe.N2Gn/fresh/probe.sh`. neither
- skills/direct/scripts/repeat-check:20: a fix line written for a missing red commit (its `fixes:` cites the AC row while the row said yes) counts as a weak-test round, so the AC's first `no` goes straight to "choose". Common: no (measured: 1 of 50 ACs with counted fix lines, US-7.AC13 in ai-agent-pr1 F25). Probe: `bash /tmp/rc-probe.N2Gn/missing/probe.sh`. neither
- skills/direct/scripts/repeat-check:25: a ruling written `chose: \`tighten\`` or `chose: Tighten` is not read, so the check asks Fable to choose again. Common: no (measured: 0 of 0 rulings with a repeat decision; normal path: step 8's log format writes the bare word). Probe: `bash /tmp/rc-probe.N2Gn/variant/probe.sh`. neither
- skills/direct/scripts/repeat-check:16: a `## Parts ` heading with a trailing space passes the input check but hides every fix line, so the check exits 0. Common: no (measured: 0 of 32 real indexes with a Parts section). Probe: `bash /tmp/rc-probe.N2Gn/edge/probe.sh`. neither
- skills/direct/scripts/repeat-check:12: a grouped `no` row (`| US-1.AC2, US-1.AC5 | a | no | |`) is never read, so the check exits 0. Common: no (measured: 0 of 204 `no` rows in 420 real review.md files are grouped). Probe: `bash /tmp/rc-probe.N2Gn/edge/probe.sh`. neither

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix lines

none

## OPEN

none
