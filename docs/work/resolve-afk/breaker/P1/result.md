# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3615c33 | yes | Missing case: `pr post` resolved every replied thread, not only fixed ones (answered and declined threads closed); post-sends-test.sh "settled items posted once" failed on the extra `resolve T2`/`resolve T3` calls |
| US-1.AC2 | f91f433 | yes | Missing case: the review comment took every settled row of the review, including R5 that already had a reply url; post-once-test.sh "new review item posted alone" failed on the comment holding items 2 and 5 and R5's url being overwritten |
| US-1.AC3 | 7f39584 | yes | Rule not passed on: the Fix line printed and the unapproved declined row was skipped, but the fixed row was still sent before exit 1; post-no-test.sh "unapproved no sends nothing" failed on the `reply T1`/`resolve T1` calls and the written reply url |
