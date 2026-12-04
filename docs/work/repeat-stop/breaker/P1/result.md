# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | ae04909 | yes | repeat-check: `fixes:` must hold "Acceptance criteria row" instead of "Acceptance criteria" (partial match) -> "US-1.AC1: fixes cites the row after the section" failed |
| US-1.AC2 | cf18f7b | yes | repeat-check: counts a fix line that cites the row without listing the criterion (US-1.AC2.diff) -> "US-1.AC2: a fix line cites the criterion's row but lists only another criterion" failed (repeat-check-breaker-test.sh) |
| US-1.AC3 | 15563dc | yes | repeat-check: reads only Rulings lines holding "; step:" (US-1.AC3.diff) -> "US-1.AC3: the ruling line exactly as the criterion writes it" failed (repeat-check-breaker-test.sh) |
| US-1.AC4 | 0cfa505 | yes | repeat-check: names the first counted fix line instead of the lowest (`if (n == 1) last = id`) -> "US-1.AC4: a tighten decision and a second fix line" failed |
| US-1.AC5 | 275505b | yes | repeat-check: tighten decision wins over manual check -> "US-1.AC5: a manual check decision after a tighten decision" failed |
| US-1.AC6 | 5c8f10b | yes | repeat-check: checks the file exists, not that it is readable (US-1.AC6.diff) -> "US-1.AC6: an index that exists but cannot be read" failed (repeat-check-breaker-test.sh) |
