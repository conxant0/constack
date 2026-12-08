# /resolve runs hands-off, and stops only to say no: build index

Spec: docs/work/resolve-afk/spec.md
Branch: feature/resolve-afk
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | resolve-afk | none | done 3e9d4119 |
| P2 | removals | P1 | done 4d188cc7 |
| P3 | wording | P2 | done 77a5b9c1 |
| F01 | pr post refuses a malformed row before sending | none | done a6d1d672 |
| F02 | /unblock takes a declined row not decided by you; /resolve wording for post's exit 2, pipes and item # | none | done 73eb5710 |
| F03 | pr post exits 2 with a Fix line for bad arguments, a missing file, no item table or a missing header column | none | done e0226948 |
| F04 | pr post exits 3 with a Fix line naming the R# when a gh call fails | F03 | done e87cb5c3 |
| F05 | pr post refuses two review-body rows with one review url and item # | F04 | done 6ba681e7 |
| F06 | /resolve wording for post's exit 1, 2 and 3 and two-list item # | F05 | done 13aedd26 |
| F07 | /resolve re-run reads thread follow-ups, plans no-plan rows and settles fix-line rows | none | done 85bcccc5 |
| F08 | decide.md's Escalate line covers only /resolve's PR reviewer | none | done 48be14dd |
| F09 | /resolve step 3 reads every new comment in a thread that already has a row | none | done f662ad8e |
| F10 | /resolve stops at setup while afk-loop runs on the feature's index | F09 | done 8c1d012a |
| F11 | pr post resolves a thread only when every row of it is fixed | none | done 0df70acb |
| F12 | /resolve step 3 reads each thread from a recorded read-to url; step 1 hotfix sentence moved back | F11 | done f97bce0d |

## Open questions

- Q1: How does the post command learn the PR number it needs for a review's PR comment (spec Decisions, Testing seams: "the PR helper's post command, run on a resolve file")? Answer: `pr post <pr#> <resolve file>`; a non-numeric PR number or a missing file is refused with a `Fix:` line on stderr and exit 2, before anything is sent; usage line lists `post`. (fable)
- Q2: Where does a review-body item's number in the reviewer's list live? Decisions, Row identity keys it by "review url plus its number in the reviewer's list", but the Data line's columns have no such column. Answer: a new `item #` column right after review url, empty for a thread item; post finds the item table by its header row and reads cells by column name; a thread item has a thread id, a review-body item has none and has an `item #`. (fable)
- Q3: What exactly does the review's PR comment hold (US-1.AC1: "holding only its fixed item under that item's number in the reviewer's list"), and which reply url goes into each review-body row? Answer: one PR comment per review url per run, holding only that review's rows posted in this run, in ascending `item #` order, as paragraphs split by a blank line: `**<n>.** Fixed in <sha>: <reply text>` or `**<n>.** <reply text>`; no header line; each of those rows gets the comment's url as its reply url; a review with nothing to post gets no comment. (fable)
- Q4: Does the post command push the branch itself (Decisions, Push: "before each posting of replies, never to the base or `main`"), or does /resolve push before calling it? Answer: /resolve runs `git push origin HEAD` right before every `PR post`; the post command runs no git. (fable)
- Q5: What does the post command print when it succeeds, and does it check every row before sending anything (US-1.AC3: "nothing is sent for either item")? Answer: check every row first: each `declined` row with no reply url and decided by other than `you` prints the Fix text on stderr, and any such line means exit 1 with no `gh` call and the file unchanged. Then send threads in file order, then one comment per review, writing each reply url into the file as soon as its send returns; fixed threads are resolved after their reply. Success prints `R<n>: <reply url>` per posted row and exits 0; nothing to post prints nothing and exits 0. (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-test.sh
- P2: none (removal); files: skills/resolve/SKILL.md
- P3: none (wording); files: skills/resolve/SKILL.md, skills/unblock/SKILL.md, skills/direct/references/decide.md
- F01: US-1.AC4; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-malformed-test.sh; fixes: review.md Behaviour lines 1 and 2
- F02: none (wording); files: skills/unblock/SKILL.md, skills/resolve/SKILL.md; fixes: review.md Behaviour line 3, and the spec's Changes without a test lines on post's exit 2, writing a | as or, and the whole-number item #
- F03: US-1.AC5; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-input-test.sh; fixes: review.md Behaviour line 1
- F04: US-1.AC6; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-gh-fails-test.sh, skills/resolve/scripts/test/lib-post.sh; fixes: review.md Behaviour line 1
- F05: US-1.AC7; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-item-twice-test.sh; fixes: review.md Behaviour line 2
- F06: none (wording); files: skills/resolve/SKILL.md; fixes: review.md Fix lines F06, and the spec's Changes without a test lines on post's exit 1 and 2, exit 3, and step 3's item #
- F07: none (wording); files: skills/resolve/SKILL.md; fixes: review.md Behaviour lines 1, 2 and 4, and the spec's Changes without a test lines on the re-run, thread follow-ups and the one next action
- F08: none (wording); files: skills/direct/references/decide.md; fixes: review.md Behaviour line 3, and the spec's Changes without a test line on decide.md's Escalate section
- F09: none (wording); files: skills/resolve/SKILL.md; fixes: review.md Behaviour line 1, and the spec's Changes without a test line on thread follow-ups
- F10: none (wording); files: skills/resolve/SKILL.md; fixes: review.md Behaviour line 2, and the spec's Changes without a test line on stopping while afk-loop runs
- F11: US-1.AC8; files: skills/resolve/scripts/pr, skills/resolve/scripts/test/post-mixed-thread-test.sh, skills/resolve/SKILL.md; fixes: review.md Behaviour line 1
- F12: none (wording); files: skills/resolve/SKILL.md; fixes: review.md Behaviour line 2 and the step 1 sentence in Fix lines F12, and the spec's Changes without a test line on read to

## Rulings
- 2026-12-08, Q1 (fable): how post learns the PR number; reproduced: pr comment with an empty number calls issues//comments and exits 0; decided: pr post <pr#> <resolve file>, bad number or missing file exits 2 with Fix:; why: fetch and comment already take the number as an argument (pref 3)
- 2026-12-08, Q2 (fable): where a review-body item's list number lives; reproduced: the Data line has no such column; decided: new item # column after review url, cells read by header name; why: overloading another cell would be an implicit state (pref 4)
- 2026-12-08, Q3 (fable): what the review's PR comment holds; reproduced: gh markdown renders '2.' then '5.' as an ordered list showing 2 and 3; decided: one headerless comment per review, '**<n>.** ...' paragraphs in item # order, its url on every row it holds; why: step 10 already posts a headerless numbered comment (pref 3)
- 2026-12-08, Q4 (fable): who pushes before posting; reproduced: the helper runs no git beyond find, SKILL.md step 10 pushes; decided: /resolve pushes before every PR post, post runs no git; why: existing behaviour stays (pref 3)
- 2026-12-08, Q5 (fable): print and check order of post; reproduced: n/a, read US-1.AC3; decided: check all rows first, Fix lines on stderr and exit 1 with nothing sent; write each reply url as soon as it returns; success prints R<n>: <url>; why: only option meeting AC3 (pref 3)
- 2026-12-08, P1 (afk): Test command kept as test/run-all.sh ${PYTEST_PYTHON:-python3}; this session runs it with PYTEST_PYTHON=~/.local/share/constack/venv/bin/python3 (bare python3 here has no pytest)
- 2026-12-08, P1 (afk): check-red-green green FAIL in skills/direct/scripts/test/suite-edge-test.sh (US-1.AC4 timing of the ERROR line) while another repo's full run was waiting; the test passes alone at 29c86c5b; not this branch's code
- 2026-12-08, final-review (fable): Behaviour 1 and 2, a | in a cell skips the row silently and a bad item # crashes every run; decided: one row check before any send, US-1.AC4, exit 2 with Fix lines, plus /resolve wording for exit 2, pipes and item #; why: smaller change keeping the spec's no-| decision (pref 2)
- 2026-12-08, final-review (fable): Behaviour 3, post's Fix sends a declined-by-fable row to /unblock, which ignores it; decided: /unblock also takes a declined row not decided by you, wording line plus Manual check step 3; why: post's Fix text and the AC3 test stay (pref 3)
- 2026-12-08, final-review (security filter): security finder's finding that reviewer text from anyone on the public repo is acted on with no owner approval scored 6 of 10; decided: not counted; why: under the filter cutoff of 8
- 2026-12-08, F01 (fable): fix-line check printed FAIL frozen for 4 P1 test files changed by 6ecfb797 (chore(comments): strip comments); reproduced: git show 6ecfb797 deletes only 7 # comment lines, no assertion or code line, the 3 tests exit 0 at c0b634a; decided: log one may-change ruling per file, no code change; why: existing behaviour stays (pref 3)
- 2026-12-08, F01 (direct): skills/resolve/scripts/test/lib-post.sh may change: 4 comment lines removed by /encode-comments in 6ecfb797, no assertion or code line touched
- 2026-12-08, F01 (direct): skills/resolve/scripts/test/post-sends-test.sh may change: 1 header comment line removed by /encode-comments in 6ecfb797, no assertion or code line touched
- 2026-12-08, F01 (direct): skills/resolve/scripts/test/post-once-test.sh may change: 1 header comment line removed by /encode-comments in 6ecfb797, no assertion or code line touched
- 2026-12-08, F01 (direct): skills/resolve/scripts/test/post-no-test.sh may change: 1 header comment line removed by /encode-comments in 6ecfb797, no assertion or code line touched
- 2026-12-08, final-review (fable): Behaviour 1, pr post exits 1 for bad input and a failed gh call, so /resolve sends the owner to /unblock, which cannot help; decided: exit 2 for every wrong input, exit 3 for a failed gh call, Fix lines naming the R#, no traceback, US-1.AC5 and US-1.AC6; why: existing messages, reply-then-resolve order and tests stay (pref 3)
- 2026-12-08, final-review (fable): Behaviour 2, a two-list review gives two items item # 1, one comment shows 1 twice and step 3 drops the second; decided: keep today's numbering when unique, else count every point across the whole body, pr post refuses a repeated item # in one review, US-1.AC7 and Manual check step 5; why: one-list reviews and the asserted item # Fix text stay (pref 3)
- 2026-12-08, F04 (final-review): skills/resolve/scripts/test/lib-post.sh may change: the fake gh learns to fail a chosen call, no existing assertion touched
- 2026-12-08, F03 (fable): fix-line check FAIL frozen for post-malformed-test.sh changed by 9a91729d (chore(comments): strip comments); reproduced: the diff since its red commit f5da42d is one trailing comment cut from the refused() line, the test exits 0 at HEAD; decided: log one may-change ruling, no code change; why: existing behaviour stays (pref 3)
- 2026-12-08, F03 (direct): skills/resolve/scripts/test/post-malformed-test.sh may change: 1 trailing comment removed from the refused() line by /encode-comments in 9a91729d, no assertion or code line touched
- 2026-12-08, final-review (fable): Behaviour 1, a reviewer's reply in an answered or declined thread is never read by a re-run; decided: step 3 turns the reviewer's asks after our reply url into one new todo row, wording line plus Manual check step 6, no AC (prose no script runs; Out of Scope sends what /resolve decides to the Manual check); why: origin/main re-listed such a thread (pref 3)
- 2026-12-08, final-review (fable): Behaviour 2, a blocked: no plan row stays blocked after the spec and index exist; decided: the re-run plans it as a big item with its class, decision and decided by kept, end report names /direct <spec>, wording lines plus Manual check step 7, no AC; why: origin/main planned it once a spec existed (pref 3)
- 2026-12-08, final-review (fable): Behaviour 3, decide.md's new Escalate line makes /final-review and /direct declines escalate; decided: narrow it to /resolve and the PR's reviewer, spec wording line reworded, no AC; why: those declines did not escalate on origin/main and Out of Scope excludes changing /final-review (pref 3)
- 2026-12-08, final-review (fable): Behaviour 4, a fix line F<nn> row whose build result never came back stays stuck and unposted; decided: re-run makes it fixed <sha> when the fix line is done with a PASS review, else blocked: build, wording line plus Manual check step 8, no AC; why: smaller change that keeps US-1's answer-once promise (pref 2)
- 2026-12-08, F08 (afk): fix-line check green FAIL in skills/direct/scripts/test/check-red-green-turn-test.sh (US-2.AC2 overlap within one second) while constack's check-red-green full runs were going; run alone 3 times: exit 0, 0, 1 (same overlap line); this branch never changed the suite or check-red-green scripts or that test; re-ran the check
- 2026-12-08, final-review (fable): Behaviour 1, a reviewer comment in a thread whose newest row has no reply url is never read; decided: step 3 reads each open thread that already has a row from its newest row's comment url on both sides of our reply, asks no row holds become one todo row, wording line plus Manual check step 9, Out of Scope line and TODOS entry for a comment lost when the Fixed reply resolves the thread, no AC; why: origin/main read every comment of every open thread (pref 3)
- 2026-12-08, final-review (fable): Behaviour 2, a re-run while afk-loop still builds marks the row blocked: build and starts a second afk-loop; decided: /resolve step 1 stops with one BLOCKED line while an afk-loop runs on the feature's index, wording line plus Manual check step 10, Out of Scope line and TODOS entry for a lock in afk-loop, no AC; why: one stop line keeps steps 2, 8 and 9 as they are (pref 2)
- 2026-12-08, F10 (fable): build note; the afk-loop check is pgrep -f "^[^ ]*bash [^ ]*afk-loop [^ ]*docs/work/<feature>/index.md" (probed on Linux only: an unanchored "afk-loop .*index.md" also matches the shell running pgrep, so every /resolve would stop); the stop goes in step 1 before the git status --short check, since a running build can leave the tree dirty
- 2026-12-08, final-review (fable): Behaviour 1, a fixed second row resolves a thread that holds our no; decided: new US-1.AC8, pr post resolves a thread only when every row of it is fixed with a reply url, AC6 Given says two different threads, Posting decision and Manual check step 9 reworded; why: the spec already says only fixed threads are resolved and existing tests stay (pref 3)
- 2026-12-08, final-review (fable): Behaviour 2, pushback that repeats an answered ask is skipped forever; decided: a read-to table per thread in the resolve file, step 3 reads only after it and skips only ours and bots', wording and Data lines replaced, Manual check step 11, no AC; why: one recorded value instead of a guess from urls and ask text (pref 4)
- 2026-12-08, final-review (fable): Behaviour 3, step 1 blocks on another repo's afk-loop with the same feature name; decided: Out of Scope line plus TODOS entry, step 1 unchanged; why: edge case, 0 of 2 running afk-loops share a name, clears when that build ends (pref 2)
- 2026-12-08, final-review (fable): step 1's 'Either may be missing (a hotfix PR)' sentence now follows the git-status check; decided: move it back after the index sentence, built in F12, no spec line; why: restores its meaning before F10 (pref 3)
- 2026-12-09, final-review (owner): Behaviour 1, a fixed thread whose resolve call and pr resolve retry both fail ends DONE with the thread open; pick: Out of Scope line plus TODOS entry; chose: pick; why: needs gh to fail twice in a row, no money, US-1's so that stays true
