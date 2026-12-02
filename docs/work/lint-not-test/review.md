# A lint script kept in a test folder counts as code, not as a test: final review

Verdict: PASS
Spec: docs/work/lint-not-test/spec.md
Range: origin/main...dc5fbe8be06a460d6044a0135c34c5a7ab51f9ab
Mode: full
Date: 2026-12-03

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | a2a519a | yes | Tries: skills/direct/scripts/test-re.sh: `lint[^-/]` -> `lint[^/]` (partial match, so `lint-x.sh` counts as a test file) -> guard-patch-lint-test.sh "AC1 exit 1, want 0" and "AC1 printed a guard-patch line"; skills/direct/scripts/test-re.sh: folder part `/(.*/)?$not_lint_sh` -> `/.*$not_lint_sh` (partial match, so every path under tests/ counts as a test file) -> guard-patch-lint-test.sh "AC1 exit 1, want 0" and "AC1 printed a guard-patch line" |
| US-1.AC2 | a2c4aa0 | yes | Guard; its Mutation patch drops the `-test.sh` alternative in test-re.sh, a production change the AC forbids, and the AC was true before the part. Tries: skills/direct/scripts/check-red-green.sh:112: `cut -f3-` -> `cut -f2-` on `git apply --numstat` (wrong source, so the test_re grep never matches a path) -> guard-patch-lint-test.sh "AC2 [tests/lint-y-test.sh] exit 0, want 1" and "AC2 [tests/y-test.sh] exit 0, want 1"; skills/direct/scripts/test-re.sh: `[^/]*-test\.sh` -> `[^l/][^/]*-test\.sh` (missing case, so `lint-*-test.sh` scripts are no longer test files) -> guard-patch-lint-test.sh "AC2 [tests/lint-y-test.sh] exit 0, want 1" |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796233514 end=1796233556
LANE clean: PASS start=1796233514 end=1796233556 unset=2

The new test is picked up by the suite's `skills/*/scripts/test/*-test.sh` glob and prints `OK guard-patch-lint-test` when run alone.

## Out of Scope

none

`wf scope` printed nothing. Only `skills/direct/scripts/test-re.sh` changed in product code; `check-red-green.sh` is unchanged. Changes without a test: the TODOS entry "test-re.sh counts `test/lint-*.sh` as test files" is removed (commit c567ea0).

## Structure

`wf size`: none
none

## Security

none

Files covered by the finder: TODOS.md, docs/work/lint-not-test/breaker/P2/result.md, docs/work/lint-not-test/index.md, docs/work/lint-not-test/spec.md, skills/direct/scripts/test-re.sh, skills/direct/scripts/test/guard-patch-lint-test.sh (all 6 files of `git diff --name-only origin/main...HEAD`). Caller spot-checked: skills/direct/scripts/check-red-green.sh:112 runs `grep -E "$test_re"` over the paths of the Mutation patch, and that result decides whether `git apply "$patch"` runs at :122, as the report says.

Safe because: check-red-green applies a Mutation patch against a lint file in a test folder and then reverts it, so the checked repo's HEAD, status and every file are left as they were. Proof: `bash /tmp/claude-1000/lnt-proof/proof.sh` -> `check-red-green exit=0`, `OK   guard US-1.AC1 272f4c5c: Mutation: tests/lint-x.sh: 1 -> 9 -> fails`, `PROOF OK: HEAD, status and every file hash unchanged after the patch was applied and reverted`.

## Behaviour

none

### Notes

- skills/direct/scripts/test-re.sh:2 (used at skills/direct/scripts/state-machine:65): a file in a test folder whose name holds a byte that is not valid UTF-8, with state-machine run in a UTF-8 locale, is no longer skipped as a test file and gets a state-machine line. Common: no (measured: 0 of 240 tracked paths hold a non-ASCII byte). neither
- skills/direct/scripts/test-re.sh:1 (used at skills/direct/scripts/check-red-green.sh:112): a Mutation patch against a lint file under a folder with a non-ASCII name (`src/tests/café/lint-x.sh`) is still reported as "changes a test file", because git quotes the path. Common: no (measured: 0 of 240 tracked paths hold a non-ASCII byte). older
- skills/direct/scripts/test-re.sh:2 (used at skills/direct/scripts/check-red-green.sh:99): a red commit adding a test with a non-ASCII name at the top of a test folder (`tests/café.sh`) is told it touches non-test files, because git quotes the path. Common: no (measured: 0 of 240 tracked paths hold a non-ASCII byte). older

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
