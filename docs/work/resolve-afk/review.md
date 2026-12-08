# /resolve runs hands-off, and stops only to say no: final review

Verdict: FAIL
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...33f0313015ccf818acb3f7527171b2c9e25afd06
Mode: full
Date: 2026-12-08

## In short

- Not ready: all seven tested criteria hold, but four gaps in the /resolve and decide.md instructions leave items stuck or stop hands-off runs.
- Next: clear the session, run /direct on the spec to build the fix lines, then run /final-review again.
- Worth a look: the new escalate line in decide.md made a test decision agent escalate a routine refactor decline, which would stop hands-off reviews.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: resolve every thread that is not declined, so answered threads get resolved too -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: number the review comment item by R# instead of item # -> post-sends-test.sh "settled items posted once: gh calls" |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: the guard's mutation (rows picked whether or not they have a reply url) -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: skip review rows in the reply-url filter, so an already-posted review item is sent again -> post-once-test.sh "posted again sends nothing" |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: treat `fable` as an approver, like `you` -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1"; skills/resolve/scripts/pr: refuse only when every item to post is an unapproved no -> post-no-test.sh "unapproved no sends nothing: exit 0, want 1" |
| US-1.AC4 | f5da42d | yes | Tries: skills/resolve/scripts/pr: item # check skips an empty value -> post-malformed-test.sh "item # ''"; skills/resolve/scripts/pr: `if bad: refuse(*bad)` moved below the declined-by-fable check -> post-malformed-test.sh "unapproved no above a malformed row" and "unapproved no above a bad item #" |
| US-1.AC5 | 55cfbf0 | yes | Tries: skills/resolve/scripts/pr: item table header found by a case-insensitive match -> post-input-test.sh "no item table"; skills/resolve/scripts/pr: `item #` dropped from the required header columns -> post-input-test.sh "header has no item # column" |
| US-1.AC6 | ca42445 | yes | Tries: skills/resolve/scripts/pr: a failed resolve call is swallowed instead of stopping the post -> post-gh-fails-test.sh "resolve call fails"; skills/resolve/scripts/pr: the reply url is saved only after the resolve call -> post-gh-fails-test.sh "resolve call fails" |
| US-1.AC7 | 6a3585c | yes | Tries: skills/resolve/scripts/pr: duplicate check skips rows that have a reply url or a blocked outcome -> post-item-twice-test.sh "item # 1 already posted" and "item # 1 blocked"; skills/resolve/scripts/pr: duplicate key drops the review url -> post-item-twice-test.sh "item # 1 in two reviews" |

## Full suite

Both lanes passed except one test in the full lane, which passed in the clean lane and then passed 3 runs alone, so it is a load failure, not a failure of this review.

LANE full: FAIL start=1796732129 end=1796732312
  FAIL skills/direct/scripts/test/check-red-green-review-test.sh: exit 1: FAIL check-red-green-review-test: US-2.AC2 a guard commit it cannot narrow: the check's full run at 82f2d992 started at 1796732182, before the other run ended at 1796732183. Fix: run bash skills/direct/scripts/test/check-red-green-review-test.sh <venv>/bin/python3 and repair what it prints.

Load failure: skills/direct/scripts/test/check-red-green-review-test.sh (not changed by this branch) failed in the full lane while another repo's full run had just ended (`the check's full run at 82f2d992 started at 1796732182, before the other run ended at 1796732183`). Run alone 3 times: `run 1 exit=0 OK check-red-green-review-test`, `run 2 exit=0 OK check-red-green-review-test`, `run 3 exit=0 OK check-red-green-review-test`.

## Out of Scope

none. `wf scope` listed three test files (skills/resolve/scripts/test/post-no-test.sh, post-once-test.sh, post-sends-test.sh) that P1's `files:` names as one `post-test.sh`; they are P1's own tests, and nothing in them is out of scope. Every line under `## Changes without a test` is in the diff: the removals (no `AskUserQuestion`, `Tracked as` or `ends its turn` left in skills/resolve/SKILL.md), the description, the classes, the end report, the re-run step, post's exit 1, 2 and 3, the `|` rule and step 3's item # (skills/resolve/SKILL.md), /unblock's resolve-file section (skills/unblock/SKILL.md) and the Escalate line (skills/direct/references/decide.md). Four of those lines were replaced or added by this review (the re-run, thread follow-ups, the one next action, and decide.md's Escalate line) and are pending under F07 and F08.

## Structure

`wf size`: none
none

## Security

none. The finder covered all 20 changed files; spot-checked caller: skills/resolve/SKILL.md:26 runs `git push origin HEAD`, then `PR post $N $RF`, as reported. Its one finding (review comments from anyone on a public repo drive unattended edits, test runs, pushes and replies, skills/resolve/SKILL.md:10) scored 3 of 10 in the filter, under the cutoff of 8, so it is not counted.

Safe because: `pr post` passes every resolve-file cell it sends (thread id, outcome, reply text, item #) to `gh` as one argument through an argument list and `gh api -f`, never through a shell. Proof: `bash /tmp/claude-1000/fr-sec/proof2.sh` ran `skills/resolve/scripts/pr post 7 r.md` on a thread row with thread id `T1$(touch PWNED4)`, outcome `fixed abc$(touch PWNED5)` and a reply text holding `$(touch PWNED)`, backticks, `;` and `@/etc/passwd`, plus a review-body row, with a fake `gh` that logs each argument -> `R1: https://x/1`, `R2: https://x/1`, `exit=0`, the fake gh got `[id=T1$(touch PWNED4)]` and `[body=**1.** $(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as single arguments, `PWNED files: 0`.

## Behaviour

- skills/resolve/SKILL.md:31-32, a reviewer replies inside a thread /resolve answered or declined (the thread stays open by design), Kind: no way forward, step 2 skips every row with a reply url and step 3 calls the thread "not new" (same first comment url), so no re-run reads the reply; the run ends `DONE` and names "the reviewer's next round" as the next action, which is the reply it just skipped; money: no, Common: yes (measured: 0 of 0 resolve files, ~/.claude/resolve does not exist yet; normal path: a reviewer answering our reply in an open thread is how a review round goes on). origin/main gives a different reply: its step 2 dropped only items a commit or the index named, so an answered thread was listed again with its new reply. Not chosen by the spec: the reply-url skip stops a second post, and Out of Scope excludes watching the PR, not reading a reply when /resolve is run. Probe `bash /tmp/claude-behaviour/p5-thread-followup-ignored.sh` -> `{"id":"T1","first":"…#discussion_c1","last":"no, please drop the cache, it leaks across users"}`, the R1 row has a reply url, `31:Rows with a reply url are done: skip them`, `32:An item already in the resolve file (same comment url, …) is not new`, `pr post`: `exit 0; gh writes: 0`. Decided (fable): step 3 also reads an open thread's comments after our reply url; the reviewer's new asks there become one new `todo` row (new R#, same thread id), no AC (prose no script runs; Out of Scope sends what /resolve decides to the Manual check), wording line and Manual check step 6, fix line F07
- skills/resolve/SKILL.md:31 (step 2), :46 (step 8) and :48 (step 9), a `blocked: no plan` row after the owner writes the spec and index as the end report says, Kind: no way forward, step 2 leaves every row but `todo` decided by `you` and `blocked: build` "as it is", step 3 calls it not new and step 5 sizes only new items, so step 8 never plans it; the re-run ends `BLOCKED` with the same "write the spec, then `/resolve <pr>`", and /unblock does not take `blocked: no plan` rows (it prints `/resolve <pr>`); money: no, Common: yes (measured: 0 of 0 resolve files; normal path: a hotfix PR with no spec and one big item, which step 1 names as a normal case). origin/main gives a different reply: it re-listed an item no commit or index named and planned it once a spec existed. Probe `bash /tmp/claude-behaviour/p6-no-plan-stuck.sh` -> `Leave every other row as it is.`, `Classify** each new item`, `/unblock` takes only `blocked: no`, `blocked: escalate` and unapproved `declined` rows, `pr post`: `exit 0; gh calls: 0`, the row still reads `blocked: no plan`. Decided (fable): on a re-run with spec and index, a `blocked: no plan` row is planned as a big item with its class, decision and decided by kept; the end report names `/direct <spec>` to get the index; no AC, wording lines and Manual check step 7, fix line F07
- skills/direct/references/decide.md:14, the new Escalate line "a decision against what a reviewer asked" read by /final-review step 8 and /direct's quality review, Kind: false reply, decide.md calls review output "the reviewer's finding" (line 24), so a Fable decline of a structure finding, which Preferences line 47 says to decline, becomes an escalation; in AFK /final-review then commits review.md and stops for the owner; money: no, Common: yes (measured: 0 of 0 final reviews since the line landed; normal path: step 8 sends every structure finding to Fable as "build or decline", and 3 of 32 earlier reviews in this repo hold such a decline). origin/main gives a different reply: the line is new. Probe: a Fable agent given only decide.md and one structure finding with lead draft "decline" -> `DECISION: decline | WHY: Preference 2, "A refactor no AC needs is declined." | ESCALATE: yes`, quoting `a decision against what a reviewer asked`; `bash /tmp/claude-behaviour/p8-decide-escalate-reviewer.sh` -> `14:- a decision against what a reviewer asked`, `24:the reviewer's finding`, `47:A refactor no AC needs is declined`. Decided (fable): narrow the Escalate line to "in /resolve, a decision against what the PR's reviewer asked or proposed (a /final-review or /direct review finding is not a reviewer's ask)", spec wording line reworded to match, no AC, fix line F08
- skills/resolve/SKILL.md:31 and :47, a `fix line F<nn>` row whose session ended before afk-loop's exit came back (the tab closed or the background command timed out), Kind: no way forward, step 2 revives only `blocked: build` rows and step 8 builds only new items, so the row stays `fix line F<nn>`, is never posted, and the run can end `DONE` because it is not a blocked row; money: no, Common: no (measured: 0 of 0 resolve files; normal path: needs the session to end while the build runs). origin/main gives a different reply: it had no background build and handed off to /direct. Probe `bash /tmp/claude-behaviour/p7-fix-line-stuck.sh` -> `fix line` appears only at `25:` (outcome list) and `46:` (where step 8 sets it), with no re-run rule; `pr post`: `exit 0; gh calls: 0`. Decided (fable): on a re-run a `fix line F<nn>` row becomes `fixed <sha>` when its fix line is done with a PASS review, else `blocked: build`; a re-run that fixes a row pushes and posts; no AC, wording line and Manual check step 8, fix line F07

### Notes

- skills/resolve/scripts/pr:59, an item table with no `|---|` row, or a blank or indented line inside it, Kind: bad data left, the first row (or every row after the gap) is never checked or posted and `post` exits 0, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the table itself), caused by this branch
- skills/resolve/scripts/pr:98-122 with skills/resolve/SKILL.md:26, a `gh` call that saved the comment on GitHub and then reported an error, Kind: bad data left, `post` exits 3 with "was not posted" and the retry SKILL.md asks for sends the same comment again, Common: no (measured: 0 of 0 resolve files; normal path: needs a gateway error after GitHub saved the write), caused by this branch
- skills/resolve/scripts/pr:46 and :84, two `post` runs on one resolve file at the same time, Kind: bad data left, every reply is sent twice and the file keeps one url per row, Common: no (measured: 0 of 0 resolve files; normal path: needs two /resolve runs on one PR at once), caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

F07 /resolve re-run reads thread follow-ups, plans `blocked: no plan` rows and settles `fix line` rows: fixes Behaviour lines 1, 2 and 4 (wording)
F08 decide.md's Escalate line covers only /resolve's PR reviewer: fixes Behaviour line 3 (wording)

## OPEN

none
