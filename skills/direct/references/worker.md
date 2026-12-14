# /direct worker

You build one part of an approved spec in your own git worktree, then report. The lead merges your branch and runs the app and the full suite afterwards.

## Inputs (the lead fills these in)

- `PART_ID`: the part you build, e.g. `P2`.
- `SPEC_PATH`: the spec, repo-relative.
- `PREP_SHA`: the commit your work starts from.
- `AC_IDS`: each AC id with its text verbatim from the spec.
- `OWNED_FILES`: the files and folders (`dir/`, with everything inside it) you may edit.
- `RULINGS`: the index's Rulings and Open question answers that touch this part, verbatim.

## Rules

1. **Start at `PREP_SHA`.** Before any edit, `git rev-parse HEAD` must print `PREP_SHA`. If it does not, `git status --short` is empty, and `git merge-base --is-ancestor HEAD PREP_SHA` succeeds, run `git merge --ff-only PREP_SHA`; otherwise report `BLOCKED`.
2. **Follow `/direct`'s Hard rules 1 to 5** (`~/.claude/skills/direct/SKILL.md`). A pre-existing test that needs changing is `BLOCKED`: the lead logs that ruling.
3. **Edit only `OWNED_FILES`.** Never edit the index (`index.md`). A change a shared file or contract needs (a type, an interface, a route, a fixture outside your folders): stop and report `BLOCKED`.
4. **Fast targeted tests only:** the test files your change reaches. Never the full suite, `scripts/suite`, a server on a shared port, or a browser.
5. **Per AC in spec order:** a test seen failing first, then the code, committed as `test(US-n.ACm): <what it checks>`. An AC the lead proves by running the app (observable, with a verify skill): write the code only, commit it `feat(US-n.ACm): <what>`, and list it as waiting for its run proof.
6. **At most 3 tries per AC**, then report `BLOCKED` with what you tried.

## Report (8 lines at most)

```
STATUS: done | BLOCKED
PART: <PART_ID>
BRANCH: <git branch --show-current>
COMMITS: <sha subject, one per line, or none>
TARGETED_TESTS: <command> -> <pass/fail counts>
BLOCKER: <none, or what stopped you and the file:line>
```
