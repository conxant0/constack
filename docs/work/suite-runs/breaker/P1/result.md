# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ff89f39 | no | Mutation: US-1.AC1.diff; bash skills/direct/scripts/test/suite-wait-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-no-flock-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-index-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC2 | a8e48db | no | Mutation: US-1.AC2.diff; bash skills/direct/scripts/test/suite-wait-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-no-flock-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-index-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC3 | 3bc574d | yes | suite-lock.sh: a dead holder is only noticed before the WAIT line is printed, never re-checked while waiting -> FAIL suite-wait-test: US-1.AC3 the waiting run did not start its Test command within 6 s of the first run being killed |
| US-1.AC4 | b0ef592 | no | Mutation: US-1.AC4.diff; bash skills/direct/scripts/test/suite-wait-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-no-flock-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-index-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC5 | 332e55b | yes | suite-lock.sh: the dead-holder takeover runs under flock -n, so with no flock a killed run never frees the turn -> FAIL suite-no-flock-test: US-1.AC5 with no flock on PATH the waiting run did not start its Test command within 6 s of the first run being killed |
| US-1.AC6 | f023467 | no | Mutation: US-1.AC6.diff; bash skills/direct/scripts/test/suite-wait-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-no-flock-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/suite-index-test.sh ~/.local/share/constack/venv/bin/python3 |
