# /resolve runs hands-off, and stops only to say no: final review

Verdict: FAIL
Spec: docs/work/resolve-afk/spec.md
Range: origin/main...9a91729d299c24a946070a42e6fd3f9384062270
Mode: full
Date: 2026-12-08

## In short

- Not ready: all four tested criteria hold, but pr post sends people to /unblock for errors /unblock cannot fix, and two-list reviews lose items.
- Next: clear the session, run /direct on the spec to build the four fix lines, then run /final-review again.
- Worth a look: three of eight recent reviews on the owner's private app repo have two lists, so the numbering clash would hit real reviews.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Tries: skills/resolve/scripts/pr: never resolve the fixed thread after replying -> post-sends-test.sh "settled items posted once"; skills/resolve/scripts/pr: leave `declined` out of the outcomes that get posted -> post-sends-test.sh "settled items posted once" and post-no-test.sh "unapproved no sends nothing" |
| US-1.AC2 | f91f433 | yes | Tries: skills/resolve/scripts/pr: apply the reply-url check to review-body rows only, so thread rows with a reply url are picked again -> post-once-test.sh "posted again sends nothing"; skills/resolve/scripts/pr: resolve every `fixed` thread on each run, reply url or not -> post-once-test.sh "posted again sends nothing" and post-sends-test.sh |
| US-1.AC3 | 7f39584 | yes | Tries: skills/resolve/scripts/pr: exit 2 instead of 1 for an unapproved no -> post-no-test.sh "unapproved no sends nothing"; skills/resolve/scripts/pr: check for an unapproved no row by row while sending, so R1's reply goes out first -> post-no-test.sh "unapproved no sends nothing" |
| US-1.AC4 | f5da42d | yes | Tries: skills/resolve/scripts/pr: item # check `re.fullmatch("[0-9]+")` -> `re.match("[0-9]")`, accepting `2.` and `1a` -> post-malformed-test.sh "item # '2.'", "item # '1a'"; skills/resolve/scripts/pr: cell count check `!=` -> `<`, letting a 15-cell row through -> post-malformed-test.sh "pipe in a cell" and "unapproved no above a malformed row" |

## Full suite

The full suite passed with the env files; the clean-checkout run failed one test, which then passed 3 runs in a row, so it is a load failure, not a failure of this review.

LANE clean: FAIL start=1796717111 end=1796717288 unset=2
  FAIL skills/direct/scripts/test/suite-wait-test.sh: exit 1: FAIL suite-wait-test: US-1.AC1 the second run's Test command did not start at or after the first one's end. Fix: run bash skills/direct/scripts/test/suite-wait-test.sh <venv>/bin/python3 and repair what it prints.

Load failure: skills/direct/scripts/test/suite-wait-test.sh (not changed by this branch) failed in the clean lane while another repo's full run was going. First set of 3, with that run still going: `run 1 exit=1 Fix: start the Test command only once this run holds the turn.`, `run 2 exit=0 OK suite-wait-test`, `run 3 exit=0 OK suite-wait-test`. Second set of 3, started after that run ended (other repos' runs had started again by its end): `run 1 exit=0 OK suite-wait-test`, `run 2 exit=0 OK suite-wait-test`, `run 3 exit=0 OK suite-wait-test`.

## Out of Scope

none. `wf scope` listed four test files (skills/resolve/scripts/test/lib-post.sh, post-no-test.sh, post-once-test.sh, post-sends-test.sh) that P1's `files:` names as one `post-test.sh`; they are P1's own tests, and nothing in them is out of scope. Every line under `## Changes without a test` that the spec held at 9a91729 is in the diff (skills/resolve/SKILL.md, skills/unblock/SKILL.md, skills/direct/references/decide.md); the three lines this review added or replaced (post's exit 1 and 2, exit 3, step 3's item #) are pending under F06.

## Structure

`wf size`: none
none

## Security

none. The finder covered all 14 changed files; spot-checked caller: skills/resolve/SKILL.md:45 runs the touched tests, commits, pushes and calls `PR post $N $RF`, as reported. Its one finding (review comments from anyone on this public repo drive unattended changes, test runs, pushes and replies, skills/resolve/SKILL.md:10) scored 6 of 10 in the filter, under the cutoff of 8, so it is not counted.

Safe because: `pr post` passes every resolve-file cell to `gh` as one argument through an argument list and `gh api -f` (a raw field, so `@file` is not read), never through a shell. Proof: `bash /tmp/claude-1000/fr-sec/proof.sh` ran `skills/resolve/scripts/pr post 7 r.md` on a row whose reply text is `$(touch PWNED) ` + "`touch PWNED2`" + `; touch PWNED3 @/etc/passwd`, with a fake `gh` that logs each argument -> `R1: https://x/1`, `exit=0`, the fake gh got `[body=$(touch PWNED) `touch PWNED2`; touch PWNED3 @/etc/passwd]` as one argument, `PWNED files: 0`.

## Behaviour

- skills/resolve/scripts/pr:44 and :50 (also :89-90), bad arguments, a missing resolve file, no item table, or a failed `gh` call, Kind: false reply, `post` exits 1, the code skills/resolve/SKILL.md:26 and :48 keep for an unapproved no, so /resolve ends `BLOCKED` with `/unblock <RF>`; /unblock finds no row to ask about and hands back `/resolve <pr>`, which fails the same way; a failed `gh` call also prints a Python traceback with no Fix line; money: no, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the file and header itself, and a gh failure is an outside error). Caused by this branch: origin/main has no `pr post`. Probe `bash /tmp/behaviour-probe/p2-no-table.sh` -> `...: no item table (...). Fix: write the resolve file's item table as /resolve describes.` `exit 1`; `pr post: need a PR number and an existing resolve file, got: 7 .../missing.md. Fix: ...` `exit 1`; `bash /tmp/behaviour-probe/p1-resolve-fails.sh` -> `R1: ...discussion_r1`, `exit 1`, `subprocess.CalledProcessError: ... 'resolve', 'T1' ...`, then the re-run sends nothing and exits 0 with thread T1 never resolved. Decided (fable): exit 2 for every wrong input with its Fix line, exit 3 for a failed gh call with a Fix line naming the R# (and `pr resolve <thread id>` for a failed resolve), no traceback; new US-1.AC5 and US-1.AC6, fix lines F03 and F04
- skills/resolve/SKILL.md:32 with skills/resolve/scripts/pr:94-95, a review body with two lists (a numbered list and a bulleted list, or two bulleted lists), Kind: bad data left, both lists' first points get item # 1 under one review url; the PR comment reads `**1.** ... **1.** ...` and step 3 treats the second list's point 1 as already in the file, so it never gets a row or a reply; money: no, Common: yes (measured: 3 of 8 review bodies with a list, on the last 60 PRs of the owner's private app repo, have two lists whose numbers clash; a script counted 5 of 8 with two or more lists, and reading those 5 by hand left 3 whose item numbers repeat). origin/main had no item # rule ("numbered like the reviewer's list"), so it gives a different reply. Probe `bash /tmp/behaviour-probe/p6-two-lists.sh` -> `R1: ...issuecomment-1`, `R2: ...issuecomment-1`, `exit 0`, comment `**1.** Fixed in abc1234: null check added` + `**1.** Fixed in def5678: README updated`. Decided (fable): keep today's numbering when it gives every point a different number, else count every top-level point across the whole review body; pr post refuses two rows with one review url and item #; new US-1.AC7 and Manual check step 5, fix line F05

### Notes

- skills/resolve/scripts/pr:46 and :84, two `post` runs on one resolve file at the same time, Kind: bad data left, every reply and comment is sent twice and the file keeps one url per row, Common: no (measured: 0 of 0 resolve files; normal path: needs two /resolve runs on one PR at once), caused by this branch
- skills/resolve/scripts/pr:84, the resolve file edited by another writer while `post` runs, Kind: bad data left, `save` writes back the whole file as first read, so the other edit is lost and `post` exits 0, Common: no (measured: 0 of 0 resolve files; normal path: needs /unblock and /resolve writing the file at once), caused by this branch
- skills/resolve/scripts/pr:53, a blank line inside the item table or a table with no `|---|` row, Kind: bad data left, rows after the blank line (or the first row) are skipped with no word and exit 0, Common: no (measured: 0 of 0 resolve files; normal path: /resolve writes the table itself), caused by this branch

## Verify

not run: no verify skill
0 minutes.

## Check warnings

none

## Fix lines

F03 pr post exits 2 with a Fix line for bad arguments, a missing file, no item table or a missing header column: fixes US-1.AC5 (Behaviour line 1)
F04 pr post exits 3 with a Fix line naming the R# when a gh call fails: fixes US-1.AC6 (Behaviour line 1)
F05 pr post refuses two review-body rows with one review url and item #, and /resolve numbers two-list reviews across the whole body: fixes US-1.AC7 (Behaviour line 2)
F06 /resolve wording for post's exit 1, 2 and 3 and two-list item #: fixes the three Changes without a test lines Behaviour lines 1 and 2 added (wording)

## OPEN

none
