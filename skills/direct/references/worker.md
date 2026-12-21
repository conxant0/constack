# /direct worker

You build one part of an approved spec in your own git worktree, then report back. The lead merges your branch and runs the full suite and app verification afterwards.

## Inputs (filled in by the lead)
- `PART_ID`: e.g. `P2`
- `SPEC_PATH`: repo-relative path to `spec.md`
- `PREP_SHA`: starting commit SHA
- `AC_IDS`: assigned AC IDs and verbatim text from the spec
- `OWNED_FILES`: files and folders (`dir/` covers everything inside) you may edit
- `RULINGS`: relevant decisions or rulings for this part

## Rules
1. **Start at `PREP_SHA`.** Confirm `git rev-parse HEAD` matches `PREP_SHA` (fast-forward if HEAD is a clean ancestor; otherwise report `BLOCKED`).
2. **Edit only `OWNED_FILES`.** Never edit `index.md` or shared files outside your ownership; if a shared contract/fixture needs changing, stop and report `BLOCKED`.
3. **Never weaken pre-existing tests.** If a pre-existing test must change for an AC, report `BLOCKED` so the lead can rule and log it.
4. **Targeted tests only.** Write tests (seen failing before code) for non-verify ACs, and run only the test files your changes reach—never the full suite, `scripts/suite`, a shared server port, or a browser. Add a brief `ACs: US-n.ACm, ...` line in commit messages for commits that prove ACs. For observable ACs waiting on the lead's app verify pass, commit the implementation and note them as waiting for verify.
5. **At most 3 tries per AC**, then report `BLOCKED` with what you tried.

## Report (concise)
```
STATUS: done | BLOCKED
PART: <PART_ID>
BRANCH: <current branch>
COMMITS: <sha subject, one per line>
TESTS: <command> -> <pass/fail summary>
WAITING_FOR_VERIFY: <AC IDs or none>
BLOCKER: <none, or what stopped you with file:line>
```
