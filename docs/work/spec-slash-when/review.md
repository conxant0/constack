# The spec checker flags a criterion whose When is a slash command running: final review

Verdict: PASS
Spec: docs/work/spec-slash-when/spec.md
Range: origin/main...73b500ae62473438f872deea73f0f2f42be3d1eb
Mode: delta since 54c768e1150f9691c728dcd6b6b25678e34286df
Date: 2026-12-08

## In short

- Done: all five criteria are built and tested, the suite passes, and the security and behaviour checks found nothing to fix.
- Next: try the spec's Manual check on a scratch spec, then open the pull request against origin/main.
- Worth a look: three rare wordings still slip past the new check, the same as before this branch; backticks or plainer wording avoid them.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e0da4b5 | yes | Tries: skills/direct/scripts/wf: drop "reruns" from the slash-command verb list on line 158 -> FAIL US-1.AC1 a slash command as the When's actor, one line per AC; skills/direct/scripts/wf: drop the `runs /cmd` alternative (so "the owner runs /unblock" goes unflagged) -> FAIL US-1.AC1 a slash command as the When's actor, one line per AC |
| US-1.AC2 | ef81a5d | yes | Tries: skills/direct/scripts/wf: the guard's patch (flag a slash command anywhere in the criterion) -> FAIL US-1.AC2 a slash command only in the Given or Then prints nothing; skills/direct/scripts/wf: read the first alternative from the whole criterion instead of `sw`, and match any verb after the slash command -> FAIL US-1.AC2 a slash command only in the Given or Then prints nothing |
| US-1.AC3 | d568f85 | yes | Tries: skills/direct/scripts/wf: slash check on line 158 reads `wn` (first "when") instead of `sw` -> FAIL US-1.AC3 a slash command inside the Given is not the When; skills/direct/scripts/wf: removed the last-", when" re-split on line 156 so `sw` stays the first-when text -> FAIL US-1.AC3 a slash command inside the Given is not the When |
| US-1.AC4 | fef39d9 | yes | Tries: skills/direct/scripts/wf: drop `~` from the leading class in the `/cmd runs` pattern -> FAIL US-1.AC4 a path in the When is not a slash command; skills/direct/scripts/wf: drop `=` from the same class -> FAIL US-1.AC4 a path in the When is not a slash command |
| US-1.AC5 | 95e73a3 | yes | Tries: skills/direct/scripts/wf: removed `wn=w0` from the restore after the second split_when call -> FAIL US-1.AC5 the wording and removal lines read the When from the first when; skills/direct/scripts/wf: removed `th=t0` from the same restore -> FAIL US-1.AC5 the wording and removal lines read the When from the first when |

## Full suite

The full suite passed in both lanes, run with `PYTEST_PYTHON` set to a Python that has pytest (the default python3 on this machine has none).

## Out of Scope

none

`wf scope` lists TODOS.md, which no part plans: its added lines are the TODOS.md entries the previous reviews' Out of Scope rulings (index Rulings) required.

## Structure

`wf size`: none
none

## Security

none

Files covered: TODOS.md, docs/work/spec-slash-when/breaker/F03/result.md, docs/work/spec-slash-when/index.md, docs/work/spec-slash-when/review.md, docs/work/spec-slash-when/spec.md, skills/direct/scripts/test/slash-when-test.sh, skills/direct/scripts/wf. Caller spot-checked: skills/direct/scripts/wf:192 (`gate()` runs `have=$(check_spec "$f")` and only prints it with `printf '%s\n'`) and skills/direct/scripts/wf:549 (the `check-spec` subcommand).

Safe because: the checker only matches spec text with awk patterns and prints fixed messages; spec text is never run or passed to a shell. Proof: re-run of the previous review's command at HEAD, `wf check-spec` on a scratch spec whose When is ``when /resolve runs $(touch <marker>) `touch <marker>`, then %s%n it is done`` -> exit 1, one fixed-text line for US-1.AC1, "no marker file".

## Behaviour

none

### Notes

- skills/direct/scripts/wf:156: a slash-command When followed by a second ", when" clause (`Given a resolve file, when /resolve runs, when the owner is away, then it posts nothing.`) is not flagged. Kind: false reply. Common: no (measured: 0 of 77 specs on this machine with two ", when" clauses outside backticks in one criterion). Older than this branch.
- skills/direct/scripts/wf:159: the same shape with a "reads" clause second (`Given a doc, when /resolve runs, when the builder reads it, then it splits.`) gets the "only says what a text says" line, not the slash-command line. Kind: false reply. Common: no (measured: 0 of 77 specs on this machine with two ", when" clauses outside backticks in one criterion). Older than this branch.
- skills/direct/scripts/wf:156: a slash-command When with no comma before its Then, where the Then holds ", when" (`Given a resolve file, when /resolve runs then it posts, when the owner agrees, the reply.`), is not flagged. Kind: false reply. Common: no (measured: 0 of 1263 criteria in 77 specs on this machine with no ", then" and a ", when" after the bare "then"). Older than this branch.

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

none

## OPEN

none
