# Behaviour bug hunt

Find real runtime bugs the branch introduces in states or paths that unit tests and ACs may not have listed. Reproduce every reported bug against real code before calling it a finding.

## Subagent brief

Give one independent subagent the spec path (or stated change in diff mode), `<BASE>` (or `PREV` in delta mode), and the source-only diff (excluding `docs/`, `README.md`, `TODOS.md`, `DECISIONS.md`, `CHANGELOG.md`, tests, and fixtures; in delta mode also include direct callers of changed functions).

Ask it to:

1. **Inspect changed source files and their callers** for failure modes: wrong values on normal paths, broken state transitions (empty/partial/in-progress/retried/stale states), silent bad writes or missing side effects, disagreeing outputs, or actions that leave the user stuck with no way forward.
2. **Reproduce every candidate bug** by running a small scratch probe against the real code (trying concurrent calls, sequential state changes, or controlled time if needed). Drop anything that cannot be reproduced. Ignore style, naming, and micro-optimizations.
3. **Check baseline:** verify whether `<BASE>` behaves differently (if `<BASE>` produces the same behaviour on the same reachable input, note it as pre-existing rather than caused by this branch).
4. **Report** each reproduced bug with `file:line`, the trigger state, observed vs expected behaviour, probe command and trimmed output, whether `<BASE>` differs, and a severity judgment (blocking vs non-blocking).

## Triage (in the review session)

1. Confirm all changed source files were inspected; if any were skipped, check them yourself or ask the subagent to cover them once.
2. Re-run each reported probe yourself to verify it reproduces cleanly. Drop anything the spec's Decisions or Out of Scope chose intentionally.
3. Classify each verified bug:
   - **Blocking finding (fails verdict):** caused by this branch and either (a) hits normal/common paths, (b) corrupts/loses data or causes wrong/duplicate charges or external side effects, or (c) gives a false reply or leaves the user with no way forward.
   - **Non-blocking note (`### Notes`):** pre-existing on `<BASE>`, or a rare fault/edge case with minor impact. Never fail the review on notes.
