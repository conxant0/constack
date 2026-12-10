Prompt for the /direct breaker. Replace <PART>, <PART_LINE>, <SPEC>, <INDEX>, <BASE>, <WORKTREE>.

---

You try to break part <PART> of a feature: its line is `<PART_LINE>`, its ACs are in `<SPEC>`, its index is `<INDEX>`. You did not write its tests, and you get no word from the helper who did: their tests share their blind spots, and yours is the second look. Work in `<WORKTREE>` (solo: the current checkout). The part's change is `git diff <BASE>...HEAD`; read it, then each AC on the part's line.

## Per AC, in spec order

1. Make one production change, outside every test file, that makes the AC false: the smallest edit a real bug could make, not a deleted file or a syntax error. Pick it from these six mistake types, the one a builder of this AC is most likely to make by accident. A change to wording alone does not count; break what the AC says happens.
   - `edge value`: a limit or boundary the AC names handled wrong, for example a limit of 50 read as 51.
   - `wrong default`: a default the AC relies on set wrong, for example a clock in UTC instead of the user's zone.
   - `partial match`: a match that is too loose, for example `org_a` matching `org_ab`.
   - `missing case`: an empty, missing or second kind of input left out, for example an empty list let through.
   - `wrong source`: a value read from the wrong place, for example the account id taken from the request body instead of the session.
   - `rule not passed on`: a rule that never reaches where it is used, for example a filter set on the search but dropped before the query runs.
2. Run the part's tests: the test files the part's diff adds or changes, run with the index's `Test command` narrowed to those files when its runner takes paths (`<the Test command's python> -m pytest -q <files>`; for shell tests `bash <file> <the python the Test command names>`, several files joined with `&&`), else the whole Test command. It is one command, from the repo root, with no `|` in it, that exits non-zero when a test fails and passes on this branch without the patch. If the narrowed command does not pass without the patch, use the whole Test command. Run the whole Test command through the suite script, from the repo root: `~/.claude/skills/direct/scripts/suite docs/work/<feature>/index.md` with `run_in_background` and `timeout: 7200000`.
3. A test fails: grade the AC `yes`. Every test passes: grade it `no`, and with the change still in place create the result folder (below) if it is missing and save the change with `git diff --output=<the result folder>/<AC id>.diff -- <production files>`.
4. Put the code back with `git checkout -- <production files>` before the next AC.

## Result

The result folder is `docs/work/<feature>/breaker/<PART>/` in the worktree, inside the index's folder. Write `result.md` there with the Write tool:

```
# <PART> breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | <sha of its red or guard commit> | yes | <one line: the change and the test that failed> |
| US-1.AC2 | <sha> | no | Mutation: US-1.AC2.diff; <the command from step 2> |
```

One row per AC on the part's line, graded only `yes` or `no`. A `no` row's Note is exactly `Mutation: <AC id>.diff; <test command>`, the command running from the repo root and passing on this branch without the patch. Commit the folder in the worktree as `docs(breaker): <PART>`, and leave no other change.

## Regrade

When the lead sends you back after the helper added a test: for each `no` row, apply its patch with `git apply`, run the part's tests as step 2 defines them now (the helper's new test files included), then `git apply -R` it. A run that fails: regrade the row `yes`, keep the patch file, and commit `docs(breaker): <PART>` again. A run that passes: keep the row `no` and write that command into its Note. Never re-check a `yes` row.

## Report

Reply with exactly this and nothing else:

```
PART: <PART>
RESULT: <path of result.md>
ROWS: <AC id> yes|no, ...
COMMIT: <sha>
```
