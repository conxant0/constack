# A PR body whose visible part is short and plain: final review

Verdict: PASS
Spec: docs/work/pr-readable/spec.md
Range: origin/main...c81594771ddef4a1fc45ef9e5f642ef6b2406c4f
Mode: full
Date: 2026-12-08

## In short

- It passes: every criterion is built, its tests catch real breaks, both suites are green and the security pass found nothing.
- Next, run the spec's Manual check (three steps, about 5 minutes), then open the PR against origin/main.
- Worth a look: five rare edge cases in the body check are listed under Behaviour notes; none hit a normal /pr body.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e5771da | yes | Tries: skills/pr/scripts/check-affected: drop the table-row case from the outside-the-fold match -> check-affected-fold-test "outside: \| CSV export \| nothing \| ran it \|" failed; skills/pr/scripts/check-affected: stop flagging lines after the fold closes -> check-affected-fold-test "line after the fold" failed |
| US-1.AC2 | 627af3a | yes | Tries: skills/pr/scripts/check-affected: limit 12 read as 13 -> check-affected-block-test "13-line block" failed; skills/pr/scripts/check-affected: `flines > 12` changed to `flines >= 12` -> check-affected-block-test "12-line block" failed |
| US-1.AC3 | cf58431 | yes | Tries: skills/pr/scripts/check-affected: side-effect names read from every visible line, not only What I need from you -> check-affected-ask-section-test "side effect named only under What this does" failed; skills/pr/scripts/check-affected: accept "maybe" as a change -> check-affected-ask-test "unknown change in the fold" failed. Test later fixed in ee67173. |

## Full suite

The full suite passed in both lanes, the full one and the clean checkout with no env file, run with a scratch Python that has pytest (the machine's python3 has none).

## Out of Scope

none. `wf scope` named skills/pr/scripts/test/lib-body.sh, a shared test helper the five check-affected tests source; no Out of Scope line covers it. The three `## Changes without a test` lines all happened in skills/pr/SKILL.md (new draft shape, humanizer step in step 4, old section and visual names gone).

## Structure

`wf size`: none
none

## Security

none. Coverage: all 12 changed files (finder's list matches `git diff --name-only origin/main...HEAD`); caller spot-checked: skills/pr/SKILL.md:91 (step 4 runs check-affected on the drafted body file), confirmed.

Safe because: check-affected only reads the body file and prints; it never runs, evaluates or writes anything taken from the body. Proof: `skills/pr/scripts/check-affected /tmp/fr-scratch/proof-body.md; ls /tmp/fr-scratch/pwned` on a body holding `$(touch /tmp/fr-scratch/pwned)`, a backtick command and `system("touch ...")` in visible lines and table cells -> exit 0, `ls: cannot access 'pwned': No such file or directory`.

## Behaviour

none

### Notes

- skills/pr/scripts/check-affected:18: a `<details>` or `</details>` inside a fenced code diff in the fold shifts where the fold ends, giving a false "outside the Details fold" on the real closing tag, or letting a line after the fold pass. Common: no (measured: 1 of 848 commits on origin/main put `<details` in a code diff). caused by this branch
- skills/pr/scripts/check-affected:22: an unclosed fence, or a four-backtick fence, in the visible part swallows the fold, giving false "no Details fold" and "no table" errors. Common: no (measured: 0 of 50 merged PR bodies have a four-backtick fence before the first fold). caused by this branch
- skills/pr/scripts/check-affected:29: a body with CRLF line endings has every visible line flagged as outside the fold. Common: no (measured: 0 of 50 merged PR bodies contain a carriage return). caused by this branch
- skills/pr/scripts/check-affected:31: a sentence in What this does that mentions `<details>` mid-line is flagged as outside the fold, and the Fix says to move it. Common: no (measured: 0 of 50 merged PR bodies mention `<details` mid-line). caused by this branch
- skills/pr/scripts/check-affected:28: a Details opener with different spacing, or split over two lines, adds a false "no table" error after the correct "no Details fold" one. Common: no (measured: 0 of 50 merged PR bodies use a spaced or split details opener). caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

none

## OPEN

none
