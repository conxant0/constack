# The spec checker flags a criterion whose When is a slash command running

Status: approved
Branch: feature/spec-slash-when
Base: origin/main
Date: 2026-12-08

## Problem

The resolve-afk spec was approved with 15 criteria, and 8 of them had a When like "when /resolve runs": they describe what the model does when it follows a skill's text, which no test can run. The spec checker passed them, so the build would have had to invent tests for skill text.

## User stories

### US-1 A slash command as the When's actor is flagged with a Fix

As the owner, I want the spec checker to flag a criterion whose When has a slash command as its actor, so that such a rule is moved to a wording line before the spec is approved.

- US-1.AC1: Given a spec with four criteria whose Whens are `when /resolve runs`, `when /resolve reruns`, `when /resolve has posted the replies` and `when the owner runs /unblock`, when the spec checker runs on it, then it exits 1 and prints one line per criterion: the spec, its line number, the criterion's id, then "is judged by what the model does when it follows a skill's text, which no test can run. Fix: move the rule under "## Changes without a test" as "- wording: <what the skill now does>", and write the AC on a command the Testing seams line names (when the post command runs on a resolve file)."
- US-1.AC2: Given a spec whose only criterion is "Given /resolve wrote a resolve file, when the post command runs on it, then it posts each reply /resolve wrote", when the spec checker runs on it, then it prints nothing and exits 0.
- US-1.AC3: Given a spec with two criteria, `Given a spec whose AC says "when /resolve runs", when the spec checker runs on it, then it prints one line` and `Given a part that blocks when /resolve runs, when the post command runs on it, then it exits 0`, when the spec checker runs on it, then it prints nothing and exits 0.
- US-1.AC4: Given a spec with three criteria whose Whens are `when ~/bin runs`, `when --dir=/tmp has files` and `when the installer runs /usr/bin/env`, when the spec checker runs on it, then it prints nothing and exits 0.
- US-1.AC5: Given a spec with three criteria, `Given a doc, when the builder reads it, when it is long, then it splits it`, `Given a doc that, when opened, logs, when read, then it says hi` and `Given a link that when opened then stays removed, when the installer runs then it exits 0`, when the spec checker runs on it, then it exits 1 and prints two lines, as the checker did before this change: the `only says what a text says` line with its Fix for the first criterion, nothing for the second, and the `only says a removed thing stays removed` line with its Fix for the third.

## Decisions

- Testing seams: the spec checker run on a spec file in a scratch folder; its exit code and printed lines.
- A slash command is a `/` at the start of a word followed by a name of letters, digits, `-` or `:`. Text in backticks is ignored, as the checker already does for its other lines.
- One line per criterion: a criterion that already gets the "judged by what the model says" line gets only that one, as today; the new line comes before the "only says what a text says" and "removed thing" lines.
- Least code: one more condition where the checker already reads each criterion's When. No new script, no new option.

## Out of Scope

- Reading the code during /spec (the cold-read helper reads only the spec, by design).
- The 15-criteria limit.
- Other shapes of a slash command in the When, such as "when /resolve is run" or "when /resolve finishes".
- A When with a lone `/name` that is not a slash command, such as `when the route /login has an expired token`, `when GET /health runs` or `when the installer runs /usr`: it is still flagged, and the owner writes the name in backticks.
- A When that holds a slash command that is not its actor, such as `when the post command runs on the replies /resolve has written` or `when the owner runs the post command after /resolve runs`: it is still flagged, and the owner writes the name in backticks.
- A Given that holds "when" with a slash command, where the real When does not start with ", when", such as `Given a part that blocks when /resolve runs, and when the post command runs on it` or `Given a part that, when /resolve runs, blocks when the post command runs on it`: it is still flagged, and the owner writes the name in backticks.

## Manual check

1. In a scratch copy of a spec, change one criterion's When to "when /resolve runs" and run the spec checker on it: it exits 1 and prints the new line with its Fix.
