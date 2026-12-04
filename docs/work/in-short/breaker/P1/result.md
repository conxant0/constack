# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 2e46c0b | no | Mutation: US-1.AC1.diff; bash skills/direct/scripts/test/in-short-limits-test.sh /home/lumbab/.local/share/constack/venv/bin/python3 && bash skills/direct/scripts/test/in-short-optional-test.sh /home/lumbab/.local/share/constack/venv/bin/python3 |
| US-1.AC2 | e5aca15 | yes | skills/direct/scripts/wf: END bullet limit also flags fewer than 1 bullet, so a review with no In short section counts 0 bullets -> FAIL in-short-optional-test: US-1.AC2 review with no In short section: exit 1, want 0 with no output |
