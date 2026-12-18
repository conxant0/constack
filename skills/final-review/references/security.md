# Security pass

Adapted in part from `anthropics/claude-code-security-review` (MIT, see `security-LICENSE`).

## How to run it

1. **Find:** Dispatch one independent subagent on the source-only diff (`git diff <BASE>...HEAD` excluding `docs/`, `README.md`, `TODOS.md`, `DECISIONS.md`, `CHANGELOG.md`, tests, and fixtures; in delta mode use `PREV...HEAD` and inspect callers of changed functions).
2. **Verify:** Re-read the cited `file:line` and callers for any reported finding yourself (and drop false positives). If findings are numerous or ambiguous, you may dispatch a second independent pass to filter them before reporting.
3. **Report** only concrete, high-confidence vulnerabilities introduced or widened by this branch.

## Subagent prompt

Review the source-only diff against `<BASE>` as a senior security engineer. Focus strictly on **concrete, exploitable security vulnerabilities** newly introduced or widened by this branch.

### What to look for

- **Auth & authorization:** missing/bypassed auth checks, broken ownership/tenant isolation, privilege escalation, session/JWT flaws.
- **Injection & code execution:** SQL/NoSQL/command/template/eval/deserialization injection, path traversal, XSS (where framework auto-escaping is bypassed), unsafe prompt/tool boundaries where untrusted input can trigger privileged actions or exfiltrate secrets.
- **Data & secrets exposure:** hardcoded credentials, plaintext secrets/PII logged or leaked across principals, unsafe debug output.
- **Trust-boundary regressions:** deviations from the codebase's established validation, sanitization, or permission patterns.

### What to skip

- Theoretical defense-in-depth wishes with no realistic exploit path, style issues, outdated dependencies (tracked separately), or pre-existing issues untouched by this branch.
- Non-security validation gaps, self-only impact, or client-side checks that the server properly enforces.

### Output format

Start with a brief list of the changed source files reviewed, then for each confirmed high- or medium-severity finding provide: `file:line`, severity (`High`/`Medium`), category, concrete exploit scenario (attacker, crossed boundary, impact), and smallest fix. If there are no real vulnerabilities, end with `NO FINDINGS`.
