# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ae04909 | yes | repeat-check: `fixes:` must hold "Acceptance criteria row" instead of "Acceptance criteria" (partial match) -> "US-1.AC1: fixes cites the row after the section" failed |
| US-1.AC2 | cf18f7b | no | Mutation: US-1.AC2.diff; bash skills/direct/scripts/test/repeat-check-test.sh /home/lumbab/.local/share/constack/venv/bin/python3 |
| US-1.AC3 | 15563dc | no | Mutation: US-1.AC3.diff; bash skills/direct/scripts/test/repeat-check-test.sh /home/lumbab/.local/share/constack/venv/bin/python3 |
| US-1.AC4 | 0cfa505 | yes | repeat-check: names the first counted fix line instead of the lowest (`if (n == 1) last = id`) -> "US-1.AC4: a tighten decision and a second fix line" failed |
| US-1.AC5 | 275505b | yes | repeat-check: tighten decision wins over manual check -> "US-1.AC5: a manual check decision after a tighten decision" failed |
| US-1.AC6 | 5c8f10b | no | Mutation: US-1.AC6.diff; bash skills/direct/scripts/test/repeat-check-test.sh /home/lumbab/.local/share/constack/venv/bin/python3 |
