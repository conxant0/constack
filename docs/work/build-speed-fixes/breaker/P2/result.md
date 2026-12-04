# P2 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 257fd70 | no | Mutation: US-1.AC1.diff; bash skills/direct/scripts/test/check-red-green-frontend-red-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/check-red-green-frontend-guard-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/check-red-green-frontend-fallback-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/review-lanes-tail-test.sh ~/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/review-lanes-frontend-fail-test.sh ~/.local/share/constack/venv/bin/python3 |
| US-1.AC2 | c265f8b | yes | check-red-green.sh: the run with the Mutation patch applied uses the full verify instead of the narrowed command -> check-red-green-frontend-guard-test failed (full Test command ran 2 times, want 1) |
| US-1.AC3 | b777c22 | yes | check-red-green.sh: the case selector reads the backend command instead of the rest files -> check-red-green-frontend-fallback-test failed (neither-kind test file: full Test command ran 1 time, want 2) |
| US-2.AC1 | c1ba39b | yes | review-lanes: tail of 19 lines instead of 20 -> review-lanes-tail-test failed (body not the FAILED line then lines 11 to 30) |
| US-2.AC2 | 97e85c1 | yes | review-lanes: failure-line match allows any number of leading spaces instead of at most one -> review-lanes-frontend-fail-test failed (two-space FAIL line got in) |
