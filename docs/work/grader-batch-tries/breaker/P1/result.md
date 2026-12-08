# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 7465bbd | no | Mutation: US-1.AC1.diff; bash skills/direct/scripts/test/try-breaks-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC2 | 8f717d6 | yes | try-breaks last() took the first output line instead of the last; "FAIL AC2: a break that stops the tests running is crashed, not caught" failed |
| US-1.AC3 | 57dabc3 | yes | a crashed patch no longer set the exit code to 1; "FAIL AC3: a crashed patch exits 1" failed |
| US-1.AC4 | 7dc1f2b | yes | patch-lib.sh patch_restore ran git checkout -- . instead of git apply -R; both "FAIL AC4" git status checks failed |
| US-1.AC5 | 780d054 | no | Mutation: US-1.AC5.diff; bash skills/direct/scripts/test/try-breaks-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC6 | 32f99ff | yes | usage check accepted one argument; "FAIL AC6: a test command and no patches" failed |
