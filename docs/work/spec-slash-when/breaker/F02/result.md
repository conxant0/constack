# F02 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC4 | fef39d9 | yes | skills/direct/scripts/wf: `runs /cmd` rule lets a following `/` end the command name (missing case), so `runs /usr/bin/env` is flagged -> slash-when-test.sh "US-1.AC4 a path in the When is not a slash command" failed (exit 1) |
