# Fold /code-review's remaining checks into /final-review

Status: approved
Branch: feature/fold-code-review
Base: origin/main
Date: 2026-11-29

## Problem

The owner still types `/code-review` after a branch passes `/final-review`, because some problems only `/code-review` catches: breaks of the CLAUDE.md rule "no implicit state machines", wrong values on the normal path, bugs whose damage is only in what the code saved or sent while the reply looks fine, and bugs that need two calls or timing to show (the behaviour pass looks only at the reply in edge states, and drops what one call cannot reproduce). Issue 13 asks to close both gaps so `/code-review` is no longer needed, and to write that decision down.

## User stories

### US-1 The final review flags likely implicit state machines in any language

As the owner, I want the final review to flag two or more mode fields added together, whatever the project's language, so that a break of "no implicit state machines" fails the review instead of waiting for a manual `/code-review`.

- US-1.AC1: Given a branch whose diff against its base adds, in one source file that is not a test, the lines `const [busy, setBusy] = useState(false)` and `const [error, setError] = useState<string | null>(null)`, when the state-machine check runs on that branch, then it prints exactly one line, `<path from the repo root>: busy, error. Fix: replace busy, error with one status (an enum or tagged union) set in one named place; if they are independent, grade this line false alarm.` (names in the order they first appear in the diff, spelled as first seen, no line number); and it exits 0 whether or not it flagged anything.
- US-1.AC2: Given a diff that adds one of these pairs to one non-test source file, when the check runs, then it prints one line naming that file and both names, for each of: Rust `loading: bool,` and `error: Option<String>,`; Go `loading bool` and `failed  bool`; C `bool loading = false;` and `char *error = NULL;`; Swift `var isLoading = false` and `var error: Error?`; Java `private boolean loading;` and `private String error = null;`; Python `self.loading = False` and `self.error = None`; and given one file that adds `loading: boolean`, `error: string | null`, `saving: boolean` and `failed: boolean`, it prints one line naming all four.
- US-1.AC3: Given a diff where the added lines hold any one of the following, when the check runs, then it prints nothing: only one mode-word field (`saving: boolean`); two mode words with no yes/no or empty marker on their lines (`done = run(job)` and `started = time.monotonic()`); the same name twice (`finished = False` and `finished = True`); the TS pair from AC1 inside a test file, a Markdown file or a JSON file; the TS pair inside lines starting with `//`, `#`, `/*`, `*` or `--`; the two names only inside quoted text (`log("loading: true, error: null")`); a marker only as part of a longer word (`loading: trueish`, `error: Nonesuch`); a pair where one field is on an added line and the other only on an unchanged line; the two names only read or compared, not declared or assigned (`if (loading === false && error === null)`).
- US-1.AC4: Given the check flags a file during a final review, when the review records its warnings, then the feature's check-warnings log holds the line `state-machine final-review <path>: <names>` for that file, one line per flagged file; when the review runs again after a fix round that moved the flagged lines but kept the same file and names, the log still holds exactly one line for it; and the final review's instructions run the check at the structure step and tell the grader that a `state-machine` line is `real` when the named fields together mean one mode (they are set together or tested together to decide what to show or do), and `false alarm` otherwise.

### US-2 The behaviour pass looks at the normal path, at what the code leaves behind, and tries harder to reproduce

As the owner, I want the behaviour finder to consider a wrong value on the normal path, so that a bug a user meets with no unusual action is caught even when no edge state is involved.

- US-2.AC1: Given the behaviour pass instructions, when the finder reads its list of states to always consider, then that list includes the normal path returning the wrong value, and the money/common sorting applies to such bugs unchanged.
- US-2.AC2: Given the behaviour pass instructions, when the finder writes what each state gives the user, then it also writes what the code left behind (data saved, messages sent, outside calls made), and its bug list includes "leaves wrong, duplicate or missing data behind while the reply looks fine", reproduced by calling the code and then reading what it saved; for a script or command, the user is whoever runs it, so what it prints, whether it crashes or exits non-zero, and the files it writes count as its reply; the money/common sorting is unchanged.
- US-2.AC3: Given the behaviour pass instructions, when the finder cannot reproduce a bug with one call, then before dropping it the instructions require it to try two calls at the same time, a change between two calls, and a controlled clock, and to drop the bug only if none of those reproduces it.

### US-3 The decision log says /code-review is not needed after /final-review

As the owner, I want the decision log to say `/code-review` is not needed after `/final-review`, and why, so that no stage tells me to run it.

- US-3.AC1: Given this repo's decision log, when it is read after this change, then no line says the user may type `/code-review` on large branches, and a dated 2026-11-29 entry says `/code-review` is not needed after `/final-review`, naming the state-machine check, the behaviour pass's three additions (normal path, what the code leaves behind, harder reproduction), and that cleanups, low-confidence findings and bugs no script reproduces are dropped on purpose.

## Decisions

- Testing seams: the state-machine check's printed lines and exit code, run on a throwaway git repo with a base commit and a branch commit (US-1.AC1 to AC3); the warning log's contents after the check is recorded twice (US-1.AC4); the text of the final review's and the behaviour pass's instructions, and of the decision log (US-1.AC4, US-2.AC1, US-3.AC1).
- Mode words: loading, pending, running, done, failed, error, ready, finished, complete, completed, started, success, succeeded, busy, saving, fetching, submitting, each also with an `is`/`has` prefix in camelCase or snake_case. `cancelled` is left out (it is the usual React effect-cleanup flag and caused 4 of the false alarms measured).
- Yes/no or empty markers, matched as whole words: bool, boolean, Bool, Boolean, true, false, True, False, None, null, nil, NULL, nullptr, undefined, Optional, Option, Maybe, or a type ending in `?`.
- One flag per file: two or more distinct mode-word names, each declared next to a marker on an added line of that file's diff. Names compare without case and underscores, so `is_done` and `isDone` are one name. The `is`/`has` prefix is not folded: `loading` and `isLoading` are two names. Declared means the name is followed by `:`, sits left of a single `=`, or stands directly beside a marker type; a line that only reads or compares names counts nothing.
- Source file: any changed file not skipped, whatever its extension (`.sh`, `.sql`, none). Only lines added between the base and the reviewed commit count, so a file deleted, renamed or fixed by then is not flagged again; its earlier log line stays and is graded `real: <reason> (fixed in <ticket id>)`.
- Files skipped: tests (the build scripts' existing test-file pattern), docs and config (Markdown, text, JSON, YAML, TOML, lock, CSV, HTML, CSS, SVG). A line starting with `#`, `//`, `/*`, `*` or `--` is ignored, and quoted text is blanked before matching. A comment at the end of a code line is not handled (accepted noise). A declaration split across lines is judged one line at a time.
- Command: `skills/build/scripts/state-machine <BASE> [--log <feature-dir>]`, reading lines added in `git diff <BASE>...HEAD`; `--log` writes each flagged file's line through `wf warn-log`; a bad base or wrong arguments exit 2 with an `ERROR ... Fix: ...` line and write nothing. The final review passes the index's Base on delta runs too.
- Language: no per-language rules; the same patterns run on every file. In a language whose syntax matches none of them, the check flags nothing (fails quiet, never noisy).
- Log line: written with the existing warning-log writer as `state-machine final-review <path>: <names>`; file and names only, no line number and no `Fix:` text, because the log is never pruned and duplicates are caught only by exact match.
- Grading: a `real` state-machine line fails the verdict and becomes a fix ticket, like any other `real` warning (owner, 2026-11-29). A line a done ticket already fixed is graded `real: <reason> (fixed in <ticket id>)` as today.
- The final review becomes a new writer of the warning log; until now only build-time checks wrote it.
- Test examples use made-up names only; the measured numbers from the private project (11 flagged, about 8 real, over 3 months) go only in the private overlay's decision log.
- The private overlay's decision log gets the same line-59 edit and new entry in a separate pull request in that repo (it keeps its own log); this branch does not test it.

## Out of Scope

- Cleanups and style fixes: the final review bans them on purpose; tracked in issue #16. Use `/simplify` by hand.
- `/code-review`'s low-confidence findings: a bug that cannot be reproduced does not block the PR.
- A tool that re-runs the behaviour pass on an old branch automatically to prove it finds a bug.
- Reporting a timing or race bug no script reproduces, even as a note (a step-by-step trace checked by a second agent was considered; about 3 such bugs in 60 PRs did not justify it).
- A new blocking rule for saved-data bugs: they use the existing money/common sorting.
- Checking how AI prompts behave (needs many model runs; tracked in issue #18).
- CI and merge-rule choices, and features the spec did not ask for: not code bugs the review can check.
- Catching a new mode field added next to one that already existed (needs reading whole files; more noise).
- Mode fields whose names are not on the mode-word list.

## Manual check

1. In a checkout of the product repo, run `/code-review medium` on the `workflow-improve` branch (it passed `/final-review` with the behaviour pass). Write each real bug it finds into the private overlay's new decision entry, with whether the behaviour pass's three additions would have caught it; none found is written as "tested, no gap found".
2. Open the private overlay's pull request with the same line-59 edit and new entry, plus the measured numbers.
3. On a scratch branch in any repo, add `const [busy, setBusy] = useState(false)` and `const [error, setError] = useState<string | null>(null)` to one source file, run the state-machine check, and see one line naming the file, `busy` and `error`.
