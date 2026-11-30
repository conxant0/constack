# Final review writes fix lines, not ticket files: final review

Verdict: PASS
Spec: docs/work/final-review-todo-parts/spec.md
Range: 03c4778b...b641e94a
Mode: full
Date: 2026-11-29

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 159b92e | yes | fix-lines-skills-test us1ac1: row and Parts-line templates, F numbering, `wf parts` with every `Fix:` applied before committing, in step 8; no ticket file, fix ticket template or /build route anywhere in the skill |
| US-1.AC2 | 34b5514 | yes | us1ac2: reword in place with the exact failing Given and no test code; the `F<nn> (final-review)` ruling in the index's Rulings |
| US-1.AC3 | 02317ed | yes | us1ac3: the `/clear`, `/direct`, `/final-review` hand-off; no test-only route; test-only-fix.md deleted and named nowhere in skills, test, README.md or install.sh |
| US-1.AC4 | a946ee2 | yes | fix-lines-wf-test: done P1 before and after the todo F01 prints nothing; P1 todo, P1 doing and two todo F lines each exit 1 with the "listed under" line |
| US-1.AC5 | f23a8c1 | yes | `none (removal)` accepted; only a.sh and b.sh are F02's files (review.md clash absent, b.sh clash present); US-1.AC9 stays with P2; `none (docs)` exits 1 with a Fix naming all three kinds |
| US-1.AC6 | 00f46dd | yes | files after `files:` on a done and a todo part are not printed; a `fixes:`-only file and an unlisted file are printed with the Fix; a ticket file's Files still count |
| US-2.AC1 | 24a29f5 | yes | us2ac1: each instruction phrase of the fix round in skills/direct/SKILL.md |
| US-2.AC2 | e51ecea | yes | us2ac2: the check-red-green call with Base and the start, both start sources, the 2-try own-commit fix and the decision-agent route |
| US-2.AC3 | 7222492 | yes | guard: its Mutation stops ruling_for from reading the index's Rulings, a production change the AC forbids; check-red-green.sh is unchanged in the branch, so the AC held before its part. The test pins the FAIL frozen line with its Fix, and the OK frozen line under the ruling |
| US-2.AC4 | c3e6e1c | yes | guard: its Mutation counts red subjects from Base instead of the start; check-red-green.sh unchanged in the branch. The test pins the FAIL delivers line for the range from the start |
| US-3.AC1 | edad412 | yes | afk-loop-test: Parts index plus tickets folder, F01 todo or doing gives `/direct <spec> AFK`, done gives `/build <index> AFK` |
| US-3.AC2 | 44483dc | yes | gate --final with and without a tickets folder prints the /direct line and never /build; merged-but-doing F01 with a tickets folder is named |
| US-4.AC1 | 23976d6 | yes | us4ac1: every step 9 phrase, the step 11 hand-off, and no ticket file, template or /build route in skills/resolve/SKILL.md |
| US-5.AC1 | d1b884b | yes | afk-loop-test: no index makes /direct the first session, Base comes from the spec (origin/specbase reaches /encode-comments), the review round follows; no index left exits 1 with "/direct wrote no index" |
| US-5.AC2 | e74e917 | yes | us5ac2: both hand-off commands in /spec step 8 |

`wf red`: nothing printed (every AC has a red or guard commit).

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

```
LANE full: PASS start=1795962527 end=1795962603
LANE clean: PASS start=1795962527 end=1795962603 unset=<a vendor token>,PUBLIC_BASE_URL
LANE wording: PASS start=1795962527 end=1795962527
```

## Out of Scope

none

`wf scope`: the installed `wf` (Base's copy, which reads only ticket Files) listed all 13 changed files. The branch's own `wf scope` (which reads `files:` on part lines) listed only `TODOS.md`. Both TODOS.md entries were planned by rulings Q2 and Q5 in the index, and no Out of Scope line excludes them, so neither is a failure. I checked all 7 Out of Scope lines against the diff and none was built: /build, /slice and the ticket-only checks in `wf` are still there; no tickets folder was deleted; `## Fix tickets` and check-review's wording are unchanged; the 6-AC solo limit is unchanged; no script moved; the no-Parts scope line is unchanged; CLAUDE.md and README.md are untouched.

## Structure

`wf size`: none

none

## Security

none

The finder covered all 15 changed files: TODOS.md, the index, the spec, afk-loop, afk-loop-test.sh, fix-lines-red-green-test.sh, fix-lines-skills-test.sh, fix-lines-wf-test.sh, wf, direct/SKILL.md, final-review/SKILL.md, fix-ticket-template.md (deleted), test-only-fix.md (deleted), resolve/SKILL.md and spec/SKILL.md. It reported NO FINDINGS. I spot-checked one caller myself: `skills/build/scripts/afk-loop:76` calls `"$wf" lane "$idx"` and compares its output with the fixed word `direct`, as the report says.

Safe because: no text from an index or spec is ever run as a shell command by the new code (`wf parts`, `scope`, `lane` and `gate --final`). It is only printed, or compared inside awk. Proof: `/tmp/frtp-proof/proof.sh` builds an index whose Spec:, title, none-kind, files: and fixes: fields hold `$(touch marker)` and backtick commands, then runs all four commands on it. Output:

```
wf parts ... -> exit 1 : ...: F01 says none ($(touch .../marker), but a fix line with no AC ids needs one of the kinds remov
wf scope ... -> exit 1 : b: changed, but no part lists it after files: in .../index.md. Fix: add it after files: ...
wf lane ... -> exit 0 : direct
wf gate .../spec.md --final -> exit 1 : .../index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md$(touch to build ...
SAFE: no marker created
```

## Behaviour

none

### Notes

- skills/direct/SKILL.md:35: an orchestrated fix round stops after its last F part is merged but before /direct's step 8 marks it done. On restart, step 2's new "set any F row left doing back to todo" rule sends the merged part back to the frontier, so /direct can dispatch a helper to rebuild it. Measured: the gate names it as merged, the frontier then lists F02, and the fix-line check with the new start prints `FAIL delivers US-1.AC1`. Inferred: the extra helper session, since the probe applied the reset by hand and no /direct ran. Money: no, because it costs extra build tokens and charges no customer; the earlier interrupted-session note was graded the same way. Common: no (measured: 0 of 22 F rows across 8 indexes are todo or doing). `neither`. Probes: /tmp/behaviour-probe/merged-doing-probe.sh and merged-doing-probe2.sh.
- skills/build/scripts/wf:401: when a P row is still todo or blocked, or an F row is blocked, `wf gate --final` still prints "not every ticket is done (run /build)", even where `wf lane` prints `direct`. Common: no (measured: 0 of 49 index rows across 8 indexes are not done). `older`. Probe: /tmp/behaviour-probe/gate-probe.sh.
- skills/build/scripts/wf:359: an index with `## Parts`, a tickets folder and an old-style todo F row (a ticket file but no Parts line) is routed to /direct, which cannot build it. Its fix-line check stops with `ERROR no line for F01`, and only `wf parts` names the missing line. Common: no (measured: 0 of 22 F rows across 8 indexes are not done). `neither`. Probe: /tmp/behaviour-probe/legacy-f-probe.sh.

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix tickets

none

## OPEN

none
