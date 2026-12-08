# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e0da4b5 | yes | partial match: dropped `has` from the `/cmd (runs\|reruns\|has)` pattern in `wf` check_spec; "US-1.AC1 a slash command as the When's actor, one line per AC" failed (AC3 line missing) |
| US-1.AC2 | ef81a5d | yes | partial match: made the slash optional in `runs \/[a-z]` in `wf` check_spec; "US-1.AC2 a slash command only in the Given or Then prints nothing" failed ("the post command runs on it" flagged) |
