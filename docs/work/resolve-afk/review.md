# /resolve runs hands-off, and stops only to say no: final review

Verdict: FAIL
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...1cd1aaa6e18e65d37f4de5fddfe8840437f36198
Mode: delta since 68b624199348301d62fc90c1d27efe0ce44192ea
Date: 2026-12-08

## In short

- Not ready: last round's two wording fixes landed, but they opened three new gaps in how /resolve reads threads and checks for a running build.
- Next: clear the session, run /direct on the spec to build the new fix lines, then run /final-review again.
- Worth a look: fixing a second ask in a thread where we said no closes the whole thread, our no included.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: resolve every thread that is not declined, so answered threads get resolved too -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: number the review comment item by R# instead of item # -> post-sends-test.sh "settled items posted once: gh calls"; carried from 68b6241 |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: the guard's mutation (rows picked whether or not they have a reply url) -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: skip review rows in the reply-url filter, so an already-posted review item is sent again -> post-once-test.sh "posted again sends nothing"; carried from 68b6241 |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: treat `fable` as an approver, like `you` -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; skills/resolve/scripts/pr: refuse only when every item to post is an unapproved no -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; carried from 68b6241 |
| US-1.AC4 | f5da42d | yes | Tries: skills/resolve/scripts/pr: item # check skips an empty value -> post-malformed-test.sh "item # ''"; skills/resolve/scripts/pr: `if bad: refuse(*bad)` moved below the declined-by-fable check -> post-malformed-test.sh "unapproved no above a malformed row" and "unapproved no above a bad item #"; carried from 68b6241 |
| US-1.AC5 | 55cfbf0 | yes | Tries: skills/resolve/scripts/pr: item table header found by a case-insensitive match -> post-input-test.sh "no item table"; skills/resolve/scripts/pr: `item #` dropped from the required header columns -> post-input-test.sh "header has no item # column"; carried from 68b6241 |
| US-1.AC6 | ca42445 | yes | Tries: skills/resolve/scripts/pr: a failed resolve call is swallowed instead of stopping the post -> post-gh-fails-test.sh "resolve call fails"; skills/resolve/scripts/pr: the reply url is saved only after the resolve call -> post-gh-fails-test.sh "resolve call fails"; carried from 68b6241 |
| US-1.AC7 | 6a3585c | yes | Tries: skills/resolve/scripts/pr: duplicate check skips rows that have a reply url or a blocked outcome -> post-item-twice-test.sh "item # 1 already posted" and "item # 1 blocked"; skills/resolve/scripts/pr: duplicate key drops the review url -> post-item-twice-test.sh "item # 1 in two reviews"; carried from 68b6241 |

## Full suite

Both lanes passed: the full suite and the clean-checkout suite (run with PYTEST_PYTHON set to the constack venv's python3, as the index's P1 ruling says; with bare python3 both lanes stop at "python3 has no pytest").

## Out of Scope

none. Since 68b6241 the only product change is skills/resolve/SKILL.md steps 1 and 3 (F09, F10); afk-loop and `pr` are unchanged, so no Out of Scope line is built. `wf scope` also lists TODOS.md, written by the last review's step 8 (c433f41) with its two Out of Scope lines, and the three P1 test files (post-no-test.sh, post-once-test.sh, post-sends-test.sh) that P1's `files:` names as one `post-test.sh`, unchanged since 33f0313. The two new `## Changes without a test` lines are in the diff: step 3 reads every open thread that already has a row (skills/resolve/SKILL.md:32) and step 1 stops while afk-loop runs (skills/resolve/SKILL.md:30).

## Structure

`wf size`: none
none

## Security

none. The finder covered all 5 files changed since 68b6241 (skills/resolve/SKILL.md, TODOS.md and the three docs); spot-checked caller: skills/resolve/scripts/pr:13-31, `pr fetch`, which returns only unresolved threads not started by us or a bot and gives who, body and url per comment, as reported.

Safe because: `pr post` passes every resolve-file cell it sends (thread id, outcome, reply text, item #) to `gh` as one argument through an argument list and `gh api -f`, never through a shell; this delta does not change `pr`. Proof: re-ran `bash /tmp/claude-1000/fr-sec/proof2.sh` at 1cd1aaa -> `R1: https://x/1`, `R2: https://x/1`, `exit=0`, the fake gh got `[id=T1$(touch PWNED4)]` and `[body=**1.** $(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as single arguments, `PWNED files: 0`.

## Behaviour

- skills/resolve/SKILL.md:32 (step 3) with skills/resolve/scripts/pr:115-117, a thread whose first row is a no (`blocked: no` or `declined`) and whose second row, the reviewer's later ask in that thread, gets fixed, Kind: bad data left, `pr post` replies `Fixed in <sha>` to the second row and resolves the whole thread, so the no sits in a resolved thread (the spec's Decisions: "Only fixed threads are resolved"; US-1.AC1: declined threads "stay open") and a reviewer's pushback on that no is never fetched again; money: no, Common: yes (measured: 0 of 0 resolve files, ~/.claude/resolve does not exist yet; normal path: Manual check step 9 is this exact flow). origin/main gives a different reply: it posted nothing without the owner's confirmation. Probe `bash /tmp/resolve-afk-probe.117B/probe4b.sh` -> `R1: .../discussion_r901`, `R2: .../discussion_r902`, `exit=0`, gh calls `reply T1 ran pytest -k x: passes on X`, `reply T1 Fixed in abc1234: added test_y`, `resolveReviewThread T1`; `bash /tmp/resolve-afk-probe.117B/probe4.sh` -> the first post resolves T1 while R1 is still `blocked: no`, and the next `pr fetch` returns `{"threads":[],"reviews":[]}`. Decided (fable): new US-1.AC8, `pr post` resolves a thread only when every row with its thread id is `fixed <sha>` and has a reply url, after the last fixed reply; US-1.AC6's Given says its two rows are in two different threads, the Posting decision and step 2's post line say the same, Manual check step 9 adds "the thread is still open on GitHub"; fix line F11
- skills/resolve/SKILL.md:32 (step 3), a reviewer pushes back on our `declined` or `answered` reply by repeating the same ask ("I don't buy that, the API is internal. Please rename foo to bar."), Kind: no way forward, step 3 skips any comment "whose ask a row of that thread already holds in its ask cell", so the pushback gets no row and no reply, the run ends `DONE`, and every re-run skips it again; money: no, Common: yes (measured: 0 of 0 resolve files; normal path: pushing back on a no is a normal review exchange). origin/main gives a different reply: the owner saw every thread comment. Probe `bash /tmp/resolve-afk-probe.117B/probe3.sh` -> `pr fetch` returns r1 (ask), r2 (ours: "Keeping foo"), r3 (pushback); step 3's rule applied as written: `skip (ask held by ['R1']): ...discussion_r3`; the rule at 68b6241 made r3 one new todo row. Caused by this branch. Decided (fable): the resolve file keeps a read-to table (thread id, url of the last comment a run has read); step 3 reads only the comments after it, skips only ours and bots', never a comment for repeating an ask, and sets read to after every fetch; spec wording line and Data line replaced, Manual check step 11, no AC (prose no script runs; Out of Scope sends what /resolve decides to the Manual check); fix line F12
- skills/resolve/SKILL.md:30 (step 1), an afk-loop running in another repo or worktree on a feature with the same name, Kind: false reply, the pattern `^[^ ]*bash [^ ]*afk-loop [^ ]*docs/work/<feature>/index.md` matches any process on the machine and never checks its working folder, so /resolve stops with `BLOCKED: afk-loop is still running on docs/work/<feature>/index.md`, false for this repo, and "wait" lasts until that other build ends; money: no, Common: no (measured: 0 of 2 afk-loops running on this machine now share a feature name with another repo: grader-batch-tries, resolve-afk). origin/main gives a different reply: it has no such check. Probe `bash /tmp/resolve-afk-probe.117B/probe5.sh` -> `found pid 214686: bash .../afk-loop docs/work/zzprobe/index.md cwd=/tmp/resolve-afk-probe.117B/repoB`, `step 1 says: BLOCKED: afk-loop is still running on docs/work/zzprobe/index.md (checked from /tmp/resolve-afk-probe.117B/repoA)`. Caused by this branch. Decided (fable): Out of Scope line plus `TODOS.md` entry (check the process's working folder when first seen); no change to step 1

### Notes

- skills/resolve/SKILL.md:31, a `fix line F<nn>` or `blocked: build` row whose fix line is done while review.md still holds a PASS from before that fix line (afk-loop stopped before /final-review), Kind: bad data left, the row becomes `fixed <sha>`, step 2 posts `Fixed in <sha>` and resolves the thread on a review that never covered the fix (re-probed: `bash /tmp/tmp.M0L1TapE5Z/post-probe.sh` -> `R1: .../discussion_r1`, `exit=0`, `reply T1 Fixed in 4a8bc0f: dict lookup`, `resolve T1`; in /tmp/tmp.M0L1TapE5Z/repo `git merge-base --is-ancestor 4a8bc0f f0e76d1` exits 1 against `Range: origin/main...f0e76d1`, `Verdict: PASS`), Common: no (measured: 0 of 0 resolve files; normal path: needs afk-loop to stop before its final review and a re-run before the next one), caused by this branch
- skills/direct/references/decide.md:18 with skills/resolve/SKILL.md:41, an open item whose Fable decision goes against the PR's reviewer, Kind: parts disagree, decide.md says to escalate by AskUserQuestion outside AFK while /resolve step 5 makes the row `blocked: no` or `blocked: escalate` and asks nothing (read at 1cd1aaa: decide.md:18 and SKILL.md:41 unchanged in wording), Common: no (measured: 0 of 0 resolve files; normal path: needs an open item Fable decides not to change), caused by this branch
- skills/resolve/SKILL.md:32 with skills/resolve/scripts/pr:24, a bot replies inside a reviewer's thread, Kind: bad data left, `pr fetch` keeps only `who`, `body` and `url` per comment, so step 3 cannot tell the bot's comment from a person's and makes it a `todo` row (re-probed: `PATH=/tmp/tmp.M0L1TapE5Z/bin2:$PATH FAKE_THREADS=/tmp/tmp.M0L1TapE5Z/threads.json skills/resolve/scripts/pr fetch 7` -> comments carry only `who`, `body`, `url`, e.g. `{"who":"rev","body":"Please switch this to a dict lookup","url":"...#discussion_r1"}`), Common: no (measured: 0 of 0 resolve files; normal path: needs a review bot that replies inside threads), caused by this branch
- skills/resolve/scripts/pr:21, a reviewer replies inside a thread `PR post` already resolved without reopening it, Kind: bad data left, fetch reads only open threads so the reply gets no row, Common: no (measured: 0 of 0 resolve files; normal path: reviewers usually reopen the thread or leave a new review), older than this branch, carried from 68b6241
- skills/resolve/scripts/pr:59, an item table with no `|---|` row, or a blank or indented line inside it, Kind: bad data left, the first row (or every row after the gap) is never checked or posted and `post` exits 0, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the table itself), caused by this branch, carried from 68b6241
- skills/resolve/scripts/pr:98-122 with skills/resolve/SKILL.md:26, a `gh` call that saved the comment on GitHub and then reported an error, Kind: bad data left, `post` exits 3 with "was not posted" and the retry SKILL.md asks for sends the same comment again (re-probed at 1cd1aaa with a fake gh that records the comment then fails the first comment call, /tmp/fr-note6.dGfE: `exit=3`, then `R1: https://x/c1`, `exit=0`, `comment sends: 2`), Common: no (measured: 0 of 0 resolve files; normal path: needs a gateway error after GitHub saved the write), caused by this branch
- skills/resolve/scripts/pr:46 and :84, two `post` runs on one resolve file at the same time, Kind: bad data left, every reply is sent twice and the file keeps one url per row, Common: no (measured: 0 of 0 resolve files; normal path: needs two /resolve runs on one PR at once), caused by this branch, carried from 68b6241

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

F11 pr post resolves a thread only when every row of it is fixed: fixes Behaviour line 1 (US-1.AC8)
F12 /resolve step 3 reads each thread from a recorded read-to url; step 1's hotfix sentence back beside the spec and index: fixes Behaviour line 2 (wording), and this step 1 item from the behaviour finder's coverage: skills/resolve/SKILL.md:30 (step 1), F10 moved the git-status check after the new afk-loop check, so "Either may be missing (a hotfix PR): note it and carry on." now follows the git-status sentence and its Fix line instead of the spec and index it is about; a reader can take it as "the git-status check may be skipped". No probe shows a wrong run (the finder read it as a wording slip); a wording fix: put that sentence right after "the index `index.md` beside it". Decided (fable): move the sentence back after "the index `index.md` beside it", built in fix line F12; no spec line

## OPEN

none
