# One full test run at a time, and fewer full runs per build

Status: approved
Branch: feature/suite-runs
Base: origin/main
Date: 2026-12-04

## Problem

Full Test command runs of the product repo overlap on one 12-core PC, and each one already uses every core. On 2026-12-04 one full run took 21 minutes instead of about 10 while three other sessions ran full suites, and it ended with 7 frontend failures that were probably load timeouts (measured, issue #48). Nothing stops two sessions, or the two suites of one final review, from starting a full run at the same moment. A /direct build with 5 helpers also runs the full suite at least 16 times (inferred from the skill text).

## User stories

### US-1 A full run waits while another full run of the same repo is going

As the owner, I want a full run to wait while another full run of the same repo is going, so that each run gets the whole PC and finishes in about 10 minutes without load timeouts.

- US-1.AC1: Given a full run of a repo going through the suite script in one worktree, when a full run of the same repo starts through the suite script in another worktree, then the second one prints one line naming the folder and the start time of the run it waits for, starts its Test command only after the first one ends, and exits with the same exit code as its Test command (for example 0, 1 or 5).
- US-1.AC2: Given a full run of one repo going through the suite script, when a full run of a different repo starts through the suite script, then it starts its Test command at once.
- US-1.AC3: Given a full run going through the suite script and a second full run of the same repo waiting for it, when the first run is killed with all its processes, then the second starts its Test command within 5 seconds.
- US-1.AC4: Given a full run of a repo that does not end, when a second full run of the same repo has waited 60 minutes, then the second stops without running its Test command, exits 2, and prints a line naming the folder and start time of the run it waited for, followed by a `Fix:` line.
- US-1.AC5: Given a PC with no `flock` command (as on a stock Mac), when two full runs of the same repo start through the suite script, then the second waits for the first as in US-1.AC1, and a killed first run frees it as in US-1.AC3.
- US-1.AC6: Given an index whose first `Test command:` line holds a command, in each of these forms: in backticks; with no backticks; when the suite script runs with that index's path as its one argument, then it runs that command without the backticks from the top folder of the worktree that holds the index (not the main checkout) and exits with its exit code. In each of these cases it exits 2 with a `Fix:` line and runs nothing: the index file does not exist; it has no `Test command:` line; the line is empty; the line has text after the closing backtick.

### US-2 The scripts that run the full suite wait for their turn

As the owner, I want the final review's suites and the commit check's full runs to wait like any other full run, so that no script starts a full run beside another one.

- US-2.AC1: Given a full run of a repo going through the suite script, when the final review's two suites start for the same repo, then neither suite starts until that run ends, the two suites run one after the other (the full suite's end time is at or before the clean suite's start time in their headers), and a full run started through the suite script while they run waits until both have ended.
- US-2.AC2: Given a full run of a repo going through the suite script, when the commit check runs on a branch of the same repo, then a red commit whose test files it can narrow is judged while that run is still going, and the check's full runs (for HEAD, and for a commit it cannot narrow) start only after that run ends. A full run started through the suite script while one of the check's full runs is going waits until it ends.

### US-3 A helper's done check runs only the part's own tests

As the owner, I want the check that runs when a helper reports done, or after it fixes a review finding, to run only the part's own test files at HEAD, so that a 5-part build does not run the full suite at every report; the full run after each merge still catches a break elsewhere.

- US-3.AC1: Given an older test outside the part that fails at HEAD, when the commit check runs with the part-tests option on a part whose commits since its start add or change test files, then in each of these cases (one backend test file; one backend and one frontend test file) the full Test command does not run, HEAD's line is `OK   green HEAD <sha>: part tests only`, and when HEAD instead fails one of the part's own tests, HEAD's line is `FAIL green` with that test's failure.
- US-3.AC2: Given the part-tests option, when the commit check runs on a part whose own test files it cannot narrow in each of these cases, then the full Test command runs once for HEAD, waiting for its turn as in US-2.AC2: the part changes no test file; the part's test files are of a kind the check cannot run alone (a shell test); the part has one backend test file and one shell test file (one file the check cannot run alone is enough); the part's backend test files sit under two test roots.

## Changes without a test

- wording: /direct runs every full suite through the suite script, in the background: its solo suite step, the run after each merge, and the last suite step.
- wording: /direct with helpers runs the full suite once through the suite script before it starts the first wave; a later wave gets no new start run, because its start commit already passed the full suite at its merge. Tests that fail in that start run are logged by name with one ruling line and the build goes on; it stops only when the suite cannot run at all.
- wording: the helper brief no longer runs the Test command before it starts; a helper whose copy cannot run its tests at its first test run reports blocked, as today; after a check failure or review finding it runs its part's own test files, not the whole Test command.
- wording: /direct's done check for a helper and its fix-line check (solo and with helpers) pass the part-tests option.
- wording: /encode-comments' suite step runs the whole Test command through the suite script, in the background, when docs/work holds an index whose `Branch:` line is the current branch (the newest by last commit when several do); the breaker brief and the grader brief run the whole Test command through the suite script whenever they run all of it.
- wording: /final-review's step that starts the suites says the two suites run one after the other and wait for any other full run of the same repo.
- wording: when the suite script gives up after 60 minutes, /direct, /final-review and /encode-comments stop that step and tell the owner which run they waited for; no agent kills another session's run.
- wording: TODOS.md has an entry: on or after 2026-12-18, scan the session logs of agents in the product repo for Bash commands that run a whole test folder, `bun run test` with no files, or the whole Test command, without the suite script; the baseline before this change was 13 agents and 28 such runs outside the steps that ask for a full run (measured 2026-12-04). If any such run happens after this change, build a hook that refuses a full run typed without the suite script.
- wording: every skill line that runs the suite script or the final review's suite script in the background also passes the Bash tool's longest time limit (`timeout: 7200000`, 2 hours), because a background command given no time limit is stopped after 10 minutes; /direct's Hard rule 6 says to run the commit check the same way.

## Decisions

- The suite script is a new script that runs an index's Test command, waiting while another full run of the same repo is going. Agents run it with `run_in_background` and the Bash tool's longest time limit (`timeout: 7200000`), because waiting plus running can pass both the 10-minute limit of a foreground command and the 10-minute default limit of a background command.
- A full run is a run of the whole Test command. A run of chosen test files (a commit's or a part's own) is not a full run and never waits.
- The same repo means every worktree that shares one git folder. A full run of another repo never waits for it (only the product repo has a suite that fills the cores: measured by the decision agent on 2026-12-04).
- The final review's suite script waits once and runs both suites inside that one turn. The commit check waits for each of its full runs. No run waits inside another run: this repo's own tests run the scripts on throwaway repos, which have their own git folders and wait on their own.
- Waiting runs are not served in any order: whichever takes the free turn first goes next.
- The wait ends as soon as the run it waits for ends, is killed, or its session closes. The 60-minute limit is not a setting for users; the tests may shorten it.
- The suite script passes its Test command's exit code through unchanged. Its own stops (the 60-minute limit, a bad index) exit 2 and always print a `Fix:` line, which is how a caller tells them from a Test command that itself exits 2, as the other scripts here do.
- It works on Linux and on a stock Mac.
- Without the part-tests option the commit check works as today, so the existing tests that count one full run for HEAD stay as they are.
- A part's own test files are the test files its commits since its start add or change, narrowed the same way as a red commit's files. When they cannot be narrowed, HEAD gets the full Test command. With helpers, the full run after the merge catches a break in any other test before the part counts as done, and the merge is undone and sent back to the helper. A solo fix line has no merge: a break in another test shows up at /direct's last suite step, not tied to the line that caused it, and the final review's full runs catch it too. The product repo has no end-to-end test folder or config, and its 7 integration test files are skipped by every backend test run, full or narrowed, because its test settings skip them by default (both measured 2026-12-04).
- The existing final-review suites test that requires the two suites to overlap in time changes to require that they do not overlap: US-2.AC1 changes that contract.
- Testing seams: each script's exit code, printed lines and the start and end times its fake Test command writes, run on throwaway git repos with two worktrees, as the existing tests of the commit check and the final-review suites do.
- Expected result, not timed: full runs no longer overlap inside one repo, and a 5-part build drops from at least 16 full runs to 7 (inferred, issue #48).

## Out of Scope

- A hook that refuses a full run typed without the suite script (agents used the named script in 55 of 60 past final reviews, measured; the TODOS.md entry re-checks in 2 weeks).
- More than one full run of a repo at a time, or a limit tuned by core count or load (two product runs at once is the measured problem).
- One limit across different repos (only one repo here has a suite that fills the cores; revisit when a second one appears).
- A queue order among waiting runs.
- A user setting for the 60-minute limit.
- Making runs of a few test files wait.
- Changing when /direct runs its full suite after each merge and at the end: they still run every time, and now they wait for their turn.
- Any agent killing another session's stuck run.
- Fixing the product repo's tests that time out under load.
- Making the final review's mutation re-runs wait: they re-run the command a breaker or grader Note names, which the briefs ask to be a run of a few test files.
- Two waiting runs both taking over the turn of a run that died (both see the dead pid within the same moment and both start), and a dead run's pid reused by another process (the waiter then stops at the 60-minute limit): rare, and the result is no worse than today's overlap.
- /encode-comments' suite step on a branch with no index (a path-mode cleanup, or a branch built without /direct): it runs the project's test command directly, as today, and does not wait for its turn (the suite script takes only an index; the TODOS.md scan counts these runs).
- A full run whose script alone is stopped (TERM to the suite script or the final review's suite script, not to its Test command): its Test command keeps running, the turn is freed, and the next waiting run overlaps it. Rare (nobody signals the script alone; the Bash tool's stop at its time limit ends the Test command too, measured 2026-12-07), and the result is no worse than today's overlap.

## Manual check

1. In two worktrees of the product repo, start the full suite through the suite script within a few seconds of each other. The second prints the line naming the first one's folder and start time, and starts only after the first ends; each takes about 10 minutes.
2. While one product-repo full run is going, start a full run of this repo through the suite script. It starts at once and ends in about a minute.
3. Run the final review's suite script on this repo. The full suite's end time is at or before the clean suite's start time in their headers.
