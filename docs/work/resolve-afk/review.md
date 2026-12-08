# /resolve runs hands-off, and stops only to say no: final review

Verdict: PASS
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...285594930c21a0ea225a464be80953315111610b
Mode: delta since 1cd1aaa6e18e65d37f4de5fddfe8840437f36198
Date: 2026-12-09

## In short

- Ready: every criterion is tested, both suites pass, and security holds.
- Next: do the spec's manual check, then open the PR against origin/main.
- Worth a look: a thread can stay open if GitHub fails twice in a row resolving it; logged in TODOS.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: resolve a thread once every row has a reply url, even answered or declined ones -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: review comment numbered by R# instead of item # -> post-sends-test.sh "settled items posted once: gh calls" |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: the guard's mutation (rows picked whether or not they have a reply url) -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: review comment also holds that review's already-posted items -> post-once-test.sh "new review item posted alone" |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: unapproved no prints its Fix then exits 0 -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; skills/resolve/scripts/pr: only `reviewer` counts as unapproved, so `fable` passes -> post-no-test.sh "unapproved no sends nothing" and "unapproved no Fix text" |
| US-1.AC4 | f5da42d | yes | Tries: skills/resolve/scripts/pr: item # check uses re.match instead of re.fullmatch -> post-malformed-test.sh "item # '2.'"; skills/resolve/scripts/pr: cell-count check `!=` changed to `<` -> post-malformed-test.sh "pipe in a cell" |
| US-1.AC5 | 55cfbf0 | yes | Tries: skills/resolve/scripts/pr: dropped the missing-file check from the bad-arguments guard -> post-input-test.sh "resolve file missing"; skills/resolve/scripts/pr: removed `item #` from the required header columns -> post-input-test.sh "header has no item # column" |
| US-1.AC6 | ca42445 | yes | Tries: skills/resolve/scripts/pr: a failed resolve call no longer stops the post -> post-gh-fails-test.sh "resolve call fails"; skills/resolve/scripts/pr: reply url written only after the resolve call -> post-gh-fails-test.sh "resolve call fails" |
| US-1.AC7 | 6a3585c | yes | Tries: skills/resolve/scripts/pr: duplicate check skips rows with a reply url or a blocked outcome -> post-item-twice-test.sh "item # 1 already posted" and "item # 1 blocked"; skills/resolve/scripts/pr: duplicate key drops the review url -> post-item-twice-test.sh "item # 1 in two reviews" |
| US-1.AC8 | b486a8c | yes | Tries: skills/resolve/scripts/pr: resolve condition `all(...)` changed to `any(...)` -> post-mixed-thread-test.sh "(a) declined by you, not posted", "(b) blocked: no", "(c) declined by you, already posted", "(d) todo"; skills/resolve/scripts/pr: dropped `and t["reply url"]` from the resolve condition -> post-mixed-thread-test.sh "both fixed, neither posted" |

## Full suite

Both lanes passed: the full suite and the clean-checkout suite (run with PYTEST_PYTHON set to the constack venv's python3, as the index's P1 ruling says; with bare python3 both lanes stop at "python3 has no pytest").

## Out of Scope

none. Since 1cd1aaa the product changes are one line in skills/resolve/scripts/pr (post's resolve condition, F11) and skills/resolve/SKILL.md (the read-to table, step 3, the step 1 sentence move, F11 and F12). `wf scope` lists TODOS.md (its new entry is the Out of Scope line on another repo's afk-loop) and the three P1 test files (post-no-test.sh, post-once-test.sh, post-sends-test.sh), which P1's `files:` names as one `post-test.sh`, as in the last review. The reworded `## Changes without a test` line on read to is in the diff (skills/resolve/SKILL.md:18 and step 3 at :32).

## Structure

`wf size`: none
none

## Security

none. The finder covered all 7 files changed since 1cd1aaa (skills/resolve/scripts/pr, skills/resolve/SKILL.md, skills/resolve/scripts/test/post-mixed-thread-test.sh, TODOS.md and the three docs); spot-checked caller: skills/resolve/SKILL.md:26, which pushes with `git push origin HEAD` and then runs `PR post $N $RF`, and whose post line now says a thread holding a no stays open, as reported.

Safe because: `pr post` passes every resolve-file cell it sends (thread id, outcome, reply text, item #) to `gh` as one argument through an argument list and `gh api -f`, never through a shell; this delta changes only which threads get resolved. Proof: re-ran `bash /tmp/claude-1000/fr-sec/proof2.sh` at 2855949 -> `R1: https://x/1`, `R2: https://x/1`, `exit=0`, the fake gh got `[id=T1$(touch PWNED4)]` and `[body=**1.** $(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as single arguments, `PWNED files: 0`.

## Behaviour

- skills/resolve/scripts/pr:115-117 with skills/resolve/SKILL.md:26, a fixed thread whose resolve call fails and whose `pr resolve` retry (the command the Fix line names) also fails, Kind: false reply, the second `pr post` has nothing left to send and exits 0 with no output, so /resolve goes on as if it succeeded and can end `DONE` with that thread still open and no Fix line; money: no, Common: no (measured: 0 of 0 resolve files, ~/.claude/resolve does not exist yet; normal path: needs gh to fail on two calls in a row). Caused by this branch: origin/main has no `post` command; at 1cd1aaa a two-row thread still exited 3 on the second post. Probe `bash /tmp/claude-1000/s/867021582383/scratchpad/behaviour/r1/probe-resolve-fails-twice.sh` -> `post exit 3; stderr: r.md: R2 got its reply but thread T1 was not resolved: gh: HTTP 502 Bad Gateway. Fix: run pr resolve T1, then run pr post again.`, `pr resolve T1 exit 1`, `post exit 0; stderr: ; gh: ` (same for a one-row thread). Decided (owner): Out of Scope line plus TODOS.md entry, no code change.

### Notes

- skills/resolve/SKILL.md:32 (step 3), a thread that has rows but no read-to row, whose first row was written from two reviewer comments c1 and c2, Kind: bad data left, the fallback reads after the row's comment url (c1), reaches c2, which nothing skips any more, and makes it a second `todo` row repeating part of the first row's ask, then a second `Fixed in` reply (walk-through of the step 3 wording, not a run), Common: no (measured: 0 of 0 resolve files without a read-to row; normal path: every run writes read to for every thread it fetches), caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

none

## OPEN

none
