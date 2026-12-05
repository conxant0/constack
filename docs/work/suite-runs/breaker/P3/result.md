# P3 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-2.AC2 | 8625a31 | no | Mutation: US-2.AC2.diff; bash skills/direct/scripts/test/check-red-green-turn-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/check-red-green-part-tests-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-3.AC1 | e81cdf9 | no | Mutation: US-3.AC1.diff; bash skills/direct/scripts/test/check-red-green-turn-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/check-red-green-part-tests-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-3.AC2 | 47e7038 | yes | check-red-green.sh: with --part-tests, HEAD's test files are always narrowed (no shell-test check), so a backend plus a shell test file runs pytest on the backend file only -> FAIL check-red-green-part-tests-test: US-3.AC2 one backend and one shell test file: the check printed no WAIT line while a full run of the repo was going |
