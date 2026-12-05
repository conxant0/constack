# One full test run at a time, and fewer full runs per build: build index

Spec: docs/work/suite-runs/spec.md
Branch: feature/suite-runs
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | suite script waits for the repo's other full run | none | done 35c7fb20 |
| P2 | final-review suites wait once and run one after the other | P1 | done 5323d0db |
| P3 | commit check waits for its full runs and gains the part-tests option | P1 | doing |
| P4 | skills run full suites through the suite script | P1 | done 938df1b3 |

## Open questions

- Q1: US-1.AC1 says the waiting run "prints one line naming the folder and the start time of the run it waits for" but not the line's words or the time format. Answer: `WAIT suite: a full run of this repo is going in <top folder of that worktree> since <YYYY-MM-DD HH:MM:SS, local time>; this run starts when it ends.`, printed once on stdout; the holder stores the time already formatted (fable)
- Q2: US-1.AC4 says the run that gives up after 60 minutes prints "a line naming the folder and start time of the run it waited for, followed by a `Fix:` line": one line holding both, or a second line starting `Fix:`, and what does the Fix say, given no agent kills another session's run (Out of Scope)? Answer: two lines, `ERROR suite: waited <limit> for the full run in <folder> started <time>; it is still going.` then `Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again.`; AC6's errors keep review-lanes' same-line `ERROR <index>: <problem>. Fix: <repair>.` (fable)
- Q3: US-3 names "the part-tests option" of the commit check but not its spelling or where it goes on the command line (today: `<worktree> <base> "<verify>" [<index>:<part> [<start>]]`). Answer: `--part-tests` as an optional first argument, before `<worktree>`; the positional arguments stay as they are (fable)
- Q4: US-1.AC5 and Decisions ("works on Linux and on a stock Mac"): one lock way for both systems (a lock folder holding the holder's pid, checked about once a second), or `flock` where it exists and the lock folder only where it does not? Answer: the lock folder everywhere (no flock), under `git rev-parse --git-common-dir`, holding the holder's pid, top folder and formatted start time, polled about once a second, a dead pid freeing it; AC5 arrives as a guard (fable)
- Q5: US-2.AC1 and US-2.AC2 say the final review's suites and the commit check's full runs wait, but not whether, while waiting, they print the suite script's wait line, or give up after 60 minutes with exit 2 and a `Fix:` line as US-1.AC4 says for the suite script. Answer: yes to both: the shared lock code prints the same wait line and, on the limit, the same two lines; review-lanes takes the turn once before either lane and releases after both; check-red-green.sh takes and releases around each full run only and exits 2 on the limit (fable)
- Q6: US-3.AC2 says the full Test command runs once for HEAD when the part's tests cannot be narrowed, but not HEAD's line then: today's `OK   green HEAD <sha>`, or one that says why the full command ran? Answer: today's `OK   green HEAD <sha>`, unchanged (fable)
- Q7: P4 asked what /encode-comments' suite step passes to the suite script, which takes only an index, when /encode-comments gets a base ref or paths. Answer: the docs/work/*/index.md whose `Branch:` line is the current branch (the newest by last commit when several match), run with `~/.claude/skills/direct/scripts/suite <index>` in the background; with no such index it runs the project's test command directly, as today (spec wording line and an Out of Scope line changed; TODOS.md entry added by P4) (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-1.AC5, US-1.AC6; files: skills/direct/scripts/suite, skills/direct/scripts/suite-lock.sh, install.sh, skills/direct/scripts/test/lib-suite.sh, skills/direct/scripts/test/suite-wait-test.sh, skills/direct/scripts/test/suite-no-flock-test.sh, skills/direct/scripts/test/suite-index-test.sh, skills/direct/scripts/test/suite-edge-test.sh, test/install-chmod-test.sh
- P2: US-2.AC1; files: skills/direct/scripts/review-lanes, skills/direct/scripts/suite, skills/direct/scripts/suite-lock.sh, skills/direct/scripts/test/review-lanes-test.sh, skills/direct/scripts/test/review-lanes-turn-test.sh
- P3: US-2.AC2, US-3.AC1, US-3.AC2; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-turn-test.sh, skills/direct/scripts/test/check-red-green-part-tests-test.sh
- P4: none (wording); files: skills/direct/SKILL.md, skills/direct/references/helper.md, skills/direct/references/breaker.md, skills/final-review/SKILL.md, skills/final-review/references/grader.md, skills/encode-comments/SKILL.md, TODOS.md

## Rulings
- 2026-12-04, P2 (direct): skills/direct/scripts/test/review-lanes-test.sh may change: the overlap assertion (line 36, full and clean windows overlap) becomes full end <= clean start, per the spec's Decisions (US-2.AC1 changes that contract); nothing else in that file
- 2026-12-04, lead (afk): Test command is test/run-all.sh ~/.local/share/constack/venv/bin/python3, the form of the newest indexes (build-speed-fixes and repeat-stop, committed 2026-12-04), not ${PYTEST_PYTHON:-python3} from the 2026-11-28 ruling: helpers, checks and the suite script run it without that variable set, and bare python3 here has no pytest
- 2026-12-04, Q1 (fable): wait line words and time format; reproduced: read check-red-green.sh:123,141,201 and review-lanes:5-23, every verdict starts with an upper-case word, run-all.sh:14 fails on FAIL or SKIP lines; decided: WAIT suite: line with local YYYY-MM-DD HH:MM:SS, printed once; why: preference 4
- 2026-12-04, Q2 (fable): give-up output shape; reproduced: every exit-2 line here starts ERROR with Fix: on the same line; decided: ERROR suite: line then a second line starting Fix:, AC6 errors keep review-lanes' same-line shape; why: preference 3
- 2026-12-04, Q3 (fable): part-tests option spelling and place; reproduced: check-red-green.sh:14 takes 5 positional arguments, the last two optional; decided: --part-tests as an optional first argument; why: preference 3
- 2026-12-04, Q4 (fable): lock way on Linux and Mac; reproduced: flock keeps the lock while a killed holder's child lives, mkdir and kill -0 work with flock hidden; decided: the lock folder everywhere, no flock, plus an Out of Scope line for the dead-holder takeover race and pid reuse; why: preference 2
- 2026-12-04, Q5 (fable): review-lanes and check-red-green wait line and limit; reproduced: check-red-green.sh:11 exit 2 means could not run, review-lanes:93-94 starts both lanes together; decided: both print the same wait line and give-up lines from the shared code and exit 2 on the limit; why: preference 3
- 2026-12-04, Q6 (fable): HEAD line when part tests cannot be narrowed; reproduced: seven assertions grep ^OK   green HEAD; decided: today's line unchanged; why: preference 3
- 2026-12-04, P4 (fable): TODOS.md also gets the entry: suite lock: two waiters can both take over a dead holder's lock folder, and a reused pid keeps a dead lock held until the 60-minute limit; fix (a takeover only one waiter can win, pid plus process start time) when an overlap or a false 60-minute stop is first seen (suite-runs, 2026-12-04)
- 2026-12-04, P1 (afk): resumed after the session ended; the P1 helper's worktree /home/lumbab/Developer/constack/.claude/worktrees/agent-a499862730ee4cd6c (branch worktree-agent-a499862730ee4cd6c, 132c498..8184297, clean tree, helper pid dead) already holds a red or guard commit for all six ACs, so it is adopted as an unreported done instead of rebuilt; check-red-green.sh, the breaker, the merge and the Test command all still run on it
- 2026-12-04, P2 (afk): suite (P1) copies review-lanes' Test command reading and its ERROR lines line for line; P2, which makes review-lanes take the turn from suite-lock.sh, moves that reading into one function in suite-lock.sh that both scripts call, every printed line unchanged, so the copies cannot drift
- 2026-12-05, Q7 (fable): what /encode-comments' suite step passes to the suite script; reproduced: suite takes one index inside a git worktree, /encode-comments gets a base ref or paths, Branch: lookup can match two indexes (feature/self-improve); decided: the index whose Branch: is the current branch, newest by last commit when several match, else the test command directly as today, plus an Out of Scope line and a TODOS.md entry (on 2026-12-18, if the scan finds an /encode-comments full run with no index in the product repo, give the suite script a way to run without an index); why: preference 2
- 2026-12-05, quality-review (afk): finding 2 (guard commit's full run and Mutation re-run at check-red-green.sh:148 and :167 untested) does not happen: with either line swapped to bare bash, check-red-green-review-test.sh fails (US-2.AC2 a guard commit it cannot narrow); dropped. Finding 1 (with --part-tests HEAD narrows past a test file the narrowed command does not name, e.g. tests/test_a.py plus tests/b_test.py) reproduced from test-re.sh and pytest_cmd; sent to P3
