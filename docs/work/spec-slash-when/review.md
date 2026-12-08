# The spec checker flags a criterion whose When is a slash command running: final review

Verdict: FAIL
Spec: docs/work/spec-slash-when/spec.md
Range: fbe6abea95cedf2db9d699e5a93341ade42ae055...e2e27939a4be159c37ba878083425e8eea4da844
Mode: full
Date: 2026-12-08

## In short

- Not done yet: both criteria are built and tested, but the new check flags criteria it should not.
- Next: run /clear, then /direct on the spec to build the fix lines, then /final-review again.
- Worth a look: this branch's own spec fails the new check, because a slash command quoted inside a Given was read as the When.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e0da4b5 | yes | Tries: skills/direct/scripts/wf: dropped `reruns` from the `(runs\|reruns\|has)` pattern -> "US-1.AC1 a slash command as the When's actor, one line per AC" failed; skills/direct/scripts/wf: removed the `runs \/[a-z]` alternative -> "US-1.AC1 a slash command as the When's actor, one line per AC" failed |
| US-1.AC2 | ef81a5d | yes | Tries: skills/direct/scripts/wf: made the slash optional in `\/[a-z][a-z0-9:-]* (runs...` -> "US-1.AC2 a slash command only in the Given or Then prints nothing" failed; skills/direct/scripts/wf: matched `runs ` with no slash -> "US-1.AC2 a slash command only in the Given or Then prints nothing" failed |

## Full suite

The full suite passed in both lanes, run with `PYTEST_PYTHON` set to a Python that has pytest (the default python3 on this machine has none).

## Out of Scope

none

## Structure

`wf size`: none
none

## Security

none

Files covered: docs/work/spec-slash-when/breaker/P1/result.md, docs/work/spec-slash-when/index.md, docs/work/spec-slash-when/spec.md, skills/direct/scripts/test/slash-when-test.sh, skills/direct/scripts/wf. Caller spot-checked: skills/direct/scripts/wf:187 (`gate()` calls `check_spec "$f"`) and skills/direct/scripts/wf:544 (`check-spec` subcommand).

Safe because: the checker only matches spec text with awk patterns and prints fixed messages; spec text is never run or passed to a shell. Proof: `wf check-spec` on a scratch spec whose When is ``when /resolve runs $(touch <marker>) `touch <marker>`, then %s%n it is done`` -> exit 1, one fixed-text line for US-1.AC1, "no marker file".

## Behaviour

- skills/direct/scripts/wf:146: a criterion whose Given quotes or describes a When holding a slash command (for example `Given a spec whose AC says "when /resolve runs", when the spec checker runs on it, ...`); the checker takes the first "when" anywhere in the criterion as the When, so it flags the criterion. Kind: false reply. The user gets exit 1 and a Fix telling them to move a testable criterion to a wording line; the branch's `wf gate --direct` refuses this branch's own spec (the installed copy /direct runs today does not have this change yet, and passes it). Money: no. Common: yes (measured: 1 of 78 distinct specs on this machine, this branch's own spec, its first real use). Probe: `skills/direct/scripts/wf gate docs/work/spec-slash-when/spec.md --direct` -> `spec.md:18: US-1.AC1 is judged by what the model does when it follows a skill's text ...` and `spec.md:1: wf check-spec failed`. Base prints nothing and exits 0 for the same spec. Decided (fable): new US-1.AC3 (a quoted and an unquoted Given), and US-1.AC1's quoted Whens put in backticks.
- skills/direct/scripts/wf:153: a When naming a path, not a slash command, as the spec's Decisions define one (`when ~/bin runs`, `when the installer runs /usr/bin/env`). Kind: false reply. The user gets exit 1 and the skill-text Fix for a testable criterion. Money: no. Common: no (measured: 0 of 78 distinct specs on this machine with a path in a When). Probe: a scratch spec with those two Whens through `wf check-spec` -> both flagged, rc=1. Base prints nothing and exits 0. Decided (fable): new US-1.AC4 (`~/bin`, `--dir=/tmp`, `runs /usr/bin/env`); a lone `/name` such as `/login` goes to Out of Scope and TODOS.md.

### Notes

none

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

- F01 A slash command inside the Given is not read as the When: fixes US-1.AC3 (Behaviour, wf:146)
- F02 A path in the When is not read as a slash command: fixes US-1.AC4 (Behaviour, wf:153)

## OPEN

none
