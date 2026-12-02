# review-lanes refuses a Test command line with extra text

Status: approved
Branch: feature/test-command-line
Base: origin/main
Date: 2026-12-03

## Problem

review-lanes runs the whole "Test command:" line of the index as the suite command. When a note follows the command on that line, the note is run as part of the command, so the suite cannot run and the final review stops on a confusing shell error. This happened in the behaviour-note-checks final review on 2026-11-28, and the note had to be removed by hand.

## User stories

### US-1 A note after the command is refused with a Fix

As the owner, I want review-lanes to refuse an index whose Test command line has text after the command, so that the run that hits it is told how to repair the line instead of running a broken command.

- US-1.AC1: Given an index whose "Test command:" line holds a command in backticks followed by more text after the closing backtick, when review-lanes runs on it, then it exits 2 without running any suite, and prints one line that names the index and has a `Fix:` saying to keep only the command on that line.

## Changes without a test

- removal: the TODOS entry "review-lanes: fail an index whose Test command line has text after the closing backtick".

## Decisions

- Boundaries: a line whose command is in backticks with nothing after the closing backtick runs as today. A line with no backticks runs as today (the whole line is the command).
- Testing seams: review-lanes run on an index file in a scratch repo; its exit code and printed lines.
- The index uses the full suite command the earlier indexes in this repo use.
- Least code: one check where review-lanes already reads the line. No new script, no new option.

## Out of Scope

- Any change to how other scripts read the Test command line.
- Checking the Test command line when the index is written.
- A check for a command with no backticks.

## Manual check

1. In a scratch copy of an index, add ` (note)` after the closing backtick of the Test command line and run review-lanes on it: it exits 2 and prints the Fix line.
