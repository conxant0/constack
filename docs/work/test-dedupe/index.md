# Stop test helpers being copied between test files: build index

Spec: docs/work/test-dedupe/spec.md
Branch: feature/test-dedupe
Base: origin/main
Test command: test/run-all.sh ~/.local/share/constack/venv/bin/python3

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | test-dedupe | none | done 0a6e965b |
| F01 | wrapped arrow helpers are seen | none | done 3406d39a |

## Open questions

- Q1: Which TypeScript prefixes count as a helper definition (`export`, `async`, `export default`)? The spec's Decisions name only column-0 `function <name>` and `const <name> = ` with an arrow or `function`. Answer: count an optional `export ` and an optional `async ` (before `function`, or before the arrow params or `function` after `const <name> = `); `export default` does not count; spec Decisions updated (fable)
- Q2: In what order are lines printed when several names are flagged, and which collation sorts the paths in a line (US-1.AC1 says "sorted")? Answer: paths in LC_ALL=C byte order; lines sorted by name in byte order, then by file list; a name copied in both language groups prints one line per group; US-1.AC1 reworded (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-2.AC1, US-2.AC2; files: skills/build/scripts/dup-test-helpers, skills/build/scripts/test/dup-test-helpers-test.sh, skills/final-review/SKILL.md, skills/build/references/quality-reviewer.md, skills/direct/SKILL.md
- F01: US-1.AC5; files: skills/build/scripts/dup-test-helpers, skills/build/scripts/test/dup-test-helpers-test.sh; fixes: review.md ## Behaviour, the dup-test-helpers:50-58 wrapped arrow line

## Rulings

- 2026-12-01, Q1 (fable): which TS prefixes count as a helper; reproduced: on ai-agent-pr1 `async function ask` is a third copy the literal rule misses, 2 `export function` lines; decided: optional `export ` and `async `, not `export default`; why: without them a real copy is under-listed and the Fix's shared module plus a leftover copy passes silently
- 2026-12-01, Q2 (fable): line order and path collation; reproduced: warn-log dedupes by exact match, so path order must be fixed across locales; decided: LC_ALL=C paths, lines by name then file list, one line per language group; why: keeps the one-line-after-rerun log behaviour on any machine with no wf change
- 2026-12-01, P1 (direct): a second test(US-1.AC2): red commit added after the build: `const rows = (items as Row[]).map((r) => r.id)` was flagged as a helper; arrow detection now matches the first paren group
- 2026-12-01, final-review (fable): behaviour finding, wrapped arrow helper missed; decided: new US-1.AC5 with made-up names and a prints-nothing control for a wrapped non-arrow const; why: the story's promise holds and existing behaviour stays (wrapped non-arrow const prints nothing today)
