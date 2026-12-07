# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | c7fc37e | yes | Missing case: pattern matched only /Users/, not /home/; "home path: no line '  a.txt:1'" failed |
| US-1.AC2 | 7a700c8 | yes | Partial match: dropped the preceding-character guard so a web address path matched; "no personal path: blocked" failed |
| US-1.AC3 | bdc02e5 | yes | Rule not passed on: pre-commit branch exits 0 when clean instead of reaching the repo's own hook; "own pre-commit did not run after the path check" failed |
