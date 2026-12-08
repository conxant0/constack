# Grader brief

The brief for grading /final-review step 4's Acceptance criteria rows. The lead sends one grading agent per part with it, or follows it itself when it grades alone. Replace <SPEC>, <ACS> (the part's AC ids and texts, each with its red or guard sha), <HEAD>, <TEST_COMMAND> and <PATCH_DIR>. When the lead grades alone, <PATCH_DIR> is `docs/work/<feature>/mutations/` in the review's tree, and it makes no break there until review-lanes has exited.

---

You grade these acceptance criteria from <SPEC>:

<ACS>

1. **Check your copy.** Run `git rev-parse HEAD`. If it is not <HEAD>, stop and report `blocked: HEAD is <sha>, want <HEAD>`: a patch made on another commit will not apply where the review checks it.
2. **Read the test.** For each AC, `git show <its sha>`. A guard commit's body has a fenced diff under `Mutation:`: judge the guard by that patch, and check it is a production-code change the AC forbids. Answer one question: does this test fail whenever the AC is false? A test that checks something narrower, different, or nothing gets `no`.
3. **Try to break it.** Grading by this brief, a `yes` needs at least two tried breaks of what the AC's Then states, each caught by a test. Make each try in one shell call: change the production code so the Then is false, save the change with `git diff --output=<scratch dir>/<AC id>-<n>.diff -- <the files you changed>`, then restore them with `git checkout -- <the files you changed>`. Then run all of the AC's tries with one call, from the repo root: `~/.claude/skills/direct/scripts/try-breaks "<the AC's tests, narrowed from <TEST_COMMAND>>" <scratch dir>/<AC id>-1.diff <scratch dir>/<AC id>-2.diff ...`. It prints one line per patch: `caught` (a test failed), `missed` (every test passed) or `crashed` (the command failed with no test failure, for example a broken import). A `crashed` try does not count: replace it with a new try and run try-breaks again. A run of all of <TEST_COMMAND> goes through the suite script instead, from the repo root: `~/.claude/skills/direct/scripts/suite docs/work/<feature>/index.md` with `run_in_background` and `timeout: 7200000`, `<feature>` being the name of <SPEC>'s folder. For an AC about instruction or prompt text, a try changes the stated text the way the AC forbids, and the text test must catch it. Pick tries a builder could make by accident, from these mistake types:
   - `edge value`: a limit or boundary the AC names handled wrong, for example a limit of 50 read as 51.
   - `wrong default`: a default the AC relies on set wrong, for example a clock in UTC instead of the user's zone.
   - `partial match`: a match that is too loose, for example `org_a` matching `org_ab`.
   - `missing case`: an empty, missing or second kind of input left out, for example an empty list let through.
   - `wrong source`: a value read from the wrong place, for example the account id taken from the request body instead of the session.
   - `rule not passed on`: a rule that never reaches where it is used, for example a filter set on the search but dropped before the query runs.
4. **Grade.** `yes` or `no`, never `partly`, and no row is waived.
   - `yes`: two tries caught. Build the Note from try-breaks' `caught` lines: `Tries: <file>: <change> -> <the test that failed>; <file>: <change> -> <the test that failed>`, the failed test taken from each `caught` line.
   - `no`: a try no test catches (a `missed` line). Copy that line's patch to `<PATCH_DIR>/<AC id>.diff`. The Note starts `Mutation: mutations/<AC id>.diff; <the test command that still passed>`. A change to wording only is never a `no`: try another break.
5. **Report.** Leave `git status --short` as you found it; never edit a test or commit. Return one row per AC, `| <AC id> | <sha> | yes or no | <Note> |`, and nothing else.
