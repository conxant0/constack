# The spec checker flags a criterion whose When is a slash command running: final review

Verdict: FAIL
Spec: docs/work/spec-slash-when/spec.md
Range: origin/main...54c768e1150f9691c728dcd6b6b25678e34286df
Mode: full
Date: 2026-12-08

## In short

- Not done yet: all four criteria are built and tested, but the new check answers wrongly in three rare wordings the old checker handled.
- Next: run /clear, then /direct on the spec to build the one fix line, then /final-review again.
- Worth a look: two of the three rare wordings now sit in Out of Scope and TODOS; backticks around the name clear them.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e0da4b5 | yes | Tries: skills/direct/scripts/wf: dropped `reruns` from the `(runs\|reruns\|has)` verb list on line 156 -> "US-1.AC1 a slash command as the When's actor, one line per AC" failed; skills/direct/scripts/wf: removed the `runs \/[a-z]` alternative (the "owner runs /unblock" case) -> "US-1.AC1 a slash command as the When's actor, one line per AC" failed |
| US-1.AC2 | ef81a5d | yes | Tries: skills/direct/scripts/wf: the guard's patch, which flags a slash command anywhere in the criterion -> "US-1.AC2 a slash command only in the Given or Then prints nothing" failed; skills/direct/scripts/wf: also flag a slash command in the Then -> "US-1.AC2 a slash command only in the Given or Then prints nothing" failed |
| US-1.AC3 | d568f85 | yes | Tries: skills/direct/scripts/wf: line 146 forced `s=0`, so the When comes from the first bare "when" -> "US-1.AC3 a slash command inside the Given is not the When" failed; skills/direct/scripts/wf: line 156 ran the slash-command pattern on the whole criterion, not the When -> "US-1.AC3 a slash command inside the Given is not the When" failed |
| US-1.AC4 | fef39d9 | yes | Tries: skills/direct/scripts/wf: dropped `~` from the first pattern's leading character class on line 156 -> "US-1.AC4 a path in the When is not a slash command" failed; skills/direct/scripts/wf: dropped `=` from the same class -> "US-1.AC4 a path in the When is not a slash command" failed |

## Full suite

The full suite passed in both lanes, run with `PYTEST_PYTHON` set to a Python that has pytest (the default python3 on this machine has none).

## Out of Scope

none

`wf scope` lists TODOS.md, which no part plans: its one added line is the TODOS.md entry the previous review's Out of Scope ruling (index Rulings, wf:153) required, committed in a441700.

## Structure

`wf size`: none
none

## Security

none

Files covered: TODOS.md, docs/work/spec-slash-when/breaker/F01/result.md, docs/work/spec-slash-when/breaker/F02/result.md, docs/work/spec-slash-when/breaker/P1/result.md, docs/work/spec-slash-when/index.md, docs/work/spec-slash-when/review.md, docs/work/spec-slash-when/spec.md, skills/direct/scripts/test/slash-when-test.sh, skills/direct/scripts/wf. Caller spot-checked: skills/direct/scripts/wf:190 (`gate()` runs `have=$(check_spec "$f")` and only prints it) and skills/direct/scripts/wf:547 (the `check-spec` subcommand).

Safe because: the checker only matches spec text with awk patterns and prints fixed messages; spec text is never run or passed to a shell. Proof: `wf check-spec` on a scratch spec whose When is ``when /resolve runs $(touch <marker>) `touch <marker>`, then %s%n it is done`` -> exit 1, one fixed-text line for US-1.AC1, "no marker file".

## Behaviour

- skills/direct/scripts/wf:156: a When that holds a slash command that is not the When's actor (`when the post command runs on the replies /resolve has written`, `when the owner runs the post command after /resolve runs`). Kind: false reply. The user gets exit 1 and the skill-text Fix telling them to write the AC on a command, which the AC already does. Money: no. Common: no (measured: 0 of 9 specs on this machine with a slash command outside backticks in a criterion). Probe: `probe.sh "<criterion>"` (a scratch spec through new and Base `wf check-spec`) -> new rc=1 `18: US-1.AC1 is judged by what the model does when it follows a skill's text, ...`; Base rc=0, no output, for both. Decided (fable): Out of Scope line plus TODOS.md entry; backticks clear it.
- skills/direct/scripts/wf:146: a slash command in the Given is still read as the When when the real When does not start with ", when" (`Given a part that blocks when /resolve runs, and when the post command runs on it, then it exits 0`; `Given a part that, when /resolve runs, blocks when the post command runs on it, then it exits 0`). Kind: false reply. The user gets exit 1 and the skill-text Fix, though US-1.AC3 says a slash command in the Given is not the When. Money: no. Common: no (measured: 0 of 9 specs on this machine with a slash command outside backticks in a criterion). Probe: `probe.sh "<criterion>"` -> new rc=1 with the skill line; Base rc=0, no output, for both. Decided (fable): Out of Scope line plus TODOS.md entry; backticks clear it.
- skills/direct/scripts/wf:146: the new When extraction also feeds the existing wording line, so a criterion whose When is "when the builder reads it, when it is long" is no longer flagged, and "Given a doc that, when opened, logs, when read, then it says hi" now is. Kind: false reply. The user gets exit 0 and no line for a criterion Base rejected, and the reverse for the second. Money: no. Common: no (measured: 0 of 87 distinct specs on this machine print anything different under the new and Base checker). Probe: `probe.sh "- US-1.AC1: Given a doc, when the builder reads it, when it is long, then it splits it."` -> new rc=0, no output; Base rc=1 `18: US-1.AC1 only says what a text says, ...`. `probe.sh "- US-1.AC1: Given a doc that, when opened, logs, when read, then it says hi."` -> new rc=1 with the wording line; Base rc=0. The removal line changed too: `Given a link that when opened then stays removed, when the installer runs then it exits 0` -> new rc=0, Base rc=1 with the removed-thing line. Decided (fable): new US-1.AC5; the wording and removal lines read the When and Then from the first "when" again, the slash-command check keeps the new reading (F03).

### Notes

- skills/direct/scripts/wf:146: a slash-command When with no comma before its Then, where the Then holds ", when" (`when /resolve runs then it posts, when asked, the replies`), is not flagged. Kind: false reply. Common: no (measured: 0 of 9 specs on this machine with a slash command outside backticks in a criterion). Older than this branch.

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

- F03 The wording and removal lines read the When as before this change: fixes US-1.AC5 (Behaviour, wf:146)

## OPEN

none
