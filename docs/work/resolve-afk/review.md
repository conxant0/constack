# /resolve runs hands-off, and stops only to say no: final review

Verdict: FAIL
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...68b624199348301d62fc90c1d27efe0ce44192ea
Mode: delta since 33f0313015ccf818acb3f7527171b2c9e25afd06
Date: 2026-12-08

## In short

- Not ready: last round's four gaps are closed, but the new re-run wording loses some reviewer comments and can start a second build.
- Next: clear the session, run /direct on the spec to build the two wording fixes, then run /final-review again.
- Worth a look: a reviewer comment added while its item waits for you is never read again under today's wording.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: resolve every thread that is not declined, so answered threads get resolved too -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: number the review comment item by R# instead of item # -> post-sends-test.sh "settled items posted once: gh calls"; carried from 33f0313 |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: the guard's mutation (rows picked whether or not they have a reply url) -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: skip review rows in the reply-url filter, so an already-posted review item is sent again -> post-once-test.sh "posted again sends nothing"; carried from 33f0313 |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: treat `fable` as an approver, like `you` -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; skills/resolve/scripts/pr: refuse only when every item to post is an unapproved no -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; carried from 33f0313 |
| US-1.AC4 | f5da42d | yes | Tries: skills/resolve/scripts/pr: item # check skips an empty value -> post-malformed-test.sh "item # ''"; skills/resolve/scripts/pr: `if bad: refuse(*bad)` moved below the declined-by-fable check -> post-malformed-test.sh "unapproved no above a malformed row" and "unapproved no above a bad item #"; carried from 33f0313 |
| US-1.AC5 | 55cfbf0 | yes | Tries: skills/resolve/scripts/pr: item table header found by a case-insensitive match -> post-input-test.sh "no item table"; skills/resolve/scripts/pr: `item #` dropped from the required header columns -> post-input-test.sh "header has no item # column"; carried from 33f0313 |
| US-1.AC6 | ca42445 | yes | Tries: skills/resolve/scripts/pr: a failed resolve call is swallowed instead of stopping the post -> post-gh-fails-test.sh "resolve call fails"; skills/resolve/scripts/pr: the reply url is saved only after the resolve call -> post-gh-fails-test.sh "resolve call fails"; carried from 33f0313 |
| US-1.AC7 | 6a3585c | yes | Tries: skills/resolve/scripts/pr: duplicate check skips rows that have a reply url or a blocked outcome -> post-item-twice-test.sh "item # 1 already posted" and "item # 1 blocked"; skills/resolve/scripts/pr: duplicate key drops the review url -> post-item-twice-test.sh "item # 1 in two reviews"; carried from 33f0313 |

## Full suite

Both lanes passed: the full suite and the clean-checkout suite.

## Out of Scope

none. No file changed since 33f0313 is outside the parts; `wf scope` again lists the three P1 test files (skills/resolve/scripts/test/post-no-test.sh, post-once-test.sh, post-sends-test.sh) that P1's `files:` names as one `post-test.sh`, unchanged since 33f0313. The four `## Changes without a test` lines F07 and F08 owed are in the diff: the re-run (skills/resolve/SKILL.md step 2), thread follow-ups (step 3), the one next action (step 9) and decide.md's Escalate line (skills/direct/references/decide.md:14).

## Structure

`wf size`: none
none

## Security

none. The finder covered all 5 files changed since 33f0313 (the two skill files and the three docs); spot-checked caller: skills/resolve/scripts/pr:21-24, the fetch filter step 3 now reads further into, drops threads started by us or a bot and lists every comment of each open thread, as reported.

Safe because: `pr post` passes every resolve-file cell it sends (thread id, outcome, reply text, item #) to `gh` as one argument through an argument list and `gh api -f`, never through a shell; this delta does not change `pr`. Proof: re-ran `bash /tmp/claude-1000/fr-sec/proof2.sh` at 68b6241 -> `R1: https://x/1`, `R2: https://x/1`, `exit=0`, the fake gh got `[id=T1$(touch PWNED4)]` and `[body=**1.** $(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as single arguments, `PWNED files: 0`.

## Behaviour

- skills/resolve/SKILL.md:32 (step 3) with :31 (step 2), a reviewer comments inside a thread whose newest row has no reply url yet (`blocked: no` waiting for /unblock, `todo`, or `fix line` while a build runs), Kind: no way forward, step 3 reads follow-ups only after the newest row's reply url, so that comment is skipped on this run and, once our reply is posted after it, on every later run: no row, no reply, and the run can end `DONE`; money: no, Common: yes (measured: 0 of 0 resolve files, ~/.claude/resolve does not exist yet; normal path: a reviewer adds to a thread while its item waits days for the owner or hours for a build). origin/main gives a different reply: it re-listed every open thread with all its comments. Probe `PATH=/tmp/tmp.M0L1TapE5Z/bin2:$PATH FAKE_THREADS=/tmp/tmp.M0L1TapE5Z/threads.json skills/resolve/scripts/pr fetch 7` -> T1 comments `rev: Please switch this to a dict lookup` (R1), `rev: Also: add a test for the empty case`, `owner: Keeping the if-chain: ...` (R1's reply url), `coderabbitai: Please add a docstring`; step 3's rule reads only after the owner's reply, so the second ask never gets a row. Decided (fable): step 3 reads each open thread that already has a row, from its newest row's comment url, on both sides of our reply, and comments whose ask no row of that thread holds become one new `todo` row; a thread row's ask cell states every ask it was written from; spec wording line replaced, Manual check step 9, Out of Scope line plus `TODOS.md` entry for a comment added before the `Fixed in` reply resolves the thread; no AC, fix line F09
- skills/resolve/SKILL.md:31 (step 2) with :48 (step 9) and skills/direct/SKILL.md:36, /resolve run again on the PR while the first run's afk-loop is still building fix line F<nn>, Kind: false reply, step 2 turns the `fix line F<nn>` row into `blocked: build` ("its build's result never came back") and step 9's next action starts a second afk-loop, whose /direct sets the `doing` row back to `todo` and builds it again beside the first; money: no, Common: no (measured: 0 of 0 resolve files; normal path: needs a second /resolve on one PR while the first one's build runs). origin/main gives a different reply: it never ran afk-loop. Probe `~/.claude/skills/direct/scripts/wf frontier /tmp/tmp.M0L1TapE5Z/idx-running.md` -> `F09 doing`, exit 1, no blocked row; `grep -nE 'lock|flock|already running|pid' skills/direct/scripts/afk-loop` -> no run lock. Decided (fable): /resolve step 1 stops with one `BLOCKED` line and `Fix: wait for it to end, then run /resolve <pr> again` while an afk-loop runs on the feature's index, changing nothing; new spec wording line, Manual check step 10, Out of Scope line plus `TODOS.md` entry for a lock in afk-loop itself; no AC, fix line F10

### Notes

- skills/resolve/SKILL.md:31, a `fix line F<nn>` or `blocked: build` row whose fix line is done while review.md still holds a PASS from before that fix line (afk-loop stopped before /final-review), Kind: bad data left, the row becomes `fixed <sha>`, step 2 posts `Fixed in <sha>` and resolves the thread on a review that never covered the fix (probe: in /tmp/tmp.M0L1TapE5Z/repo, `git merge-base --is-ancestor 4a8bc0f f0e76d1` exits 1 against `Range: origin/main...f0e76d1`, `Verdict: PASS`), Common: no (measured: 0 of 0 resolve files; normal path: needs afk-loop to stop before its final review and a re-run before the next one), caused by this branch
- skills/direct/references/decide.md:18 with skills/resolve/SKILL.md:41, an open item whose Fable decision goes against the PR's reviewer, Kind: parts disagree, decide.md says to escalate by AskUserQuestion outside AFK while /resolve step 5 makes the row `blocked: no` or `blocked: escalate` and asks nothing, Common: no (measured: 0 of 0 resolve files; normal path: needs an open item Fable decides not to change), caused by this branch
- skills/resolve/SKILL.md:32 with skills/resolve/scripts/pr:24, a bot replies inside a reviewer's thread, Kind: bad data left, `pr fetch` keeps only `who`, `body` and `url` per comment, so step 3 cannot skip the bot's comment and makes it a `todo` row, Common: no (measured: 0 of 0 resolve files; normal path: needs a review bot that replies inside threads), caused by this branch
- skills/resolve/scripts/pr:21, a reviewer replies inside a thread `PR post` already resolved without reopening it, Kind: bad data left, fetch reads only open threads so the reply gets no row, Common: no (measured: 0 of 0 resolve files; normal path: reviewers usually reopen the thread or leave a new review), older than this branch
- skills/resolve/scripts/pr:59, an item table with no `|---|` row, or a blank or indented line inside it, Kind: bad data left, the first row (or every row after the gap) is never checked or posted and `post` exits 0, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the table itself), caused by this branch, carried from 33f0313
- skills/resolve/scripts/pr:98-122 with skills/resolve/SKILL.md:26, a `gh` call that saved the comment on GitHub and then reported an error, Kind: bad data left, `post` exits 3 with "was not posted" and the retry SKILL.md asks for sends the same comment again (re-probed at 68b6241 with a fake gh failing the first comment call: `exit=3`, then `R1: https://x/c1`, `exit=0`, `comment sends: 2`), Common: no (measured: 0 of 0 resolve files; normal path: needs a gateway error after GitHub saved the write), caused by this branch
- skills/resolve/scripts/pr:46 and :84, two `post` runs on one resolve file at the same time, Kind: bad data left, every reply is sent twice and the file keeps one url per row, Common: no (measured: 0 of 0 resolve files; normal path: needs two /resolve runs on one PR at once), caused by this branch, carried from 33f0313

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

F09 /resolve step 3 reads every new comment in a thread that already has a row: fixes Behaviour line 1 (wording)
F10 /resolve stops at setup while afk-loop runs on the feature's index: fixes Behaviour line 2 (wording)

## OPEN

none
