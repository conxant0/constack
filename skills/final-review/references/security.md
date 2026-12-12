# Security pass

Adapted from `.claude/commands/security-review.md` in github.com/anthropics/claude-code-security-review (commit c19afa74097b), MIT License, Copyright (c) 2025 Anthropic; full text in `security-LICENSE`. Changes: the diff base is `<BASE>` (the index's `Base:`) instead of `origin/HEAD`; the steps are run by the /final-review session; a "NO FINDINGS" reply, a required Coverage section with a lead-side spot-check, and a fixed filter reply format were added; one typo and the duplicate exclusion number were fixed.

## How to run it

1. **Find.** Dispatch one Agent (`subagent_type: "general-purpose"`, `model: "opus"`) with the FINDER PROMPT below, `<BASE>` filled in.
2. **Check coverage, then spot-check.** The report must open with a Coverage section. Compare its file list against the source-only `git diff --name-only <BASE>...HEAD` (using the same excludes as the finder prompt). Then pick one caller it says it checked and open it yourself at `file:line`, to confirm the call exists and does what the report says. Discard the run and dispatch the finder again if the Coverage section is missing, names a file outside the diff, skips a changed source file, or fails the spot-check. A clean result with unchecked coverage is not a pass. Write the files covered and the caller you spot-checked into `review.md`.
3. **Filter.** When the finder reports any vulnerabilities, dispatch **one** Agent (`general-purpose`, `model: "opus"`) with the FILTER PROMPT below plus all numbered findings together.
4. **Keep** only findings the filter scored 8 or higher. These go in `review.md`.

---

## FINDER PROMPT

You are a senior security engineer conducting a focused security review of the changes on this branch.

First run, and read in full the source-only diff (excluding tests and docs):
`EXCL=(-- . ':(exclude)docs/**' ':(exclude)README.md' ':(exclude)TODOS.md' ':(exclude)DECISIONS.md' ':(exclude)CHANGELOG.md' ':(glob,exclude)**/tests/**' ':(glob,exclude)**/test/**' ':(glob,exclude)**/tests_unit/**' ':(glob,exclude)**/__tests__/**' ':(glob,exclude)**/fixtures/**' ':(glob,exclude)**/test_*.py' ':(glob,exclude)**/*_test.py' ':(glob,exclude)**/*.test.*' ':(glob,exclude)**/*.spec.*')`
`git diff --name-only <BASE>...HEAD "${EXCL[@]}"`, `git log --no-decorate <BASE>...HEAD`, `git diff --merge-base <BASE> "${EXCL[@]}"`. That diff contains all non-test source changes in the PR.

OBJECTIVE:
Perform a security-focused code review to identify HIGH-CONFIDENCE security vulnerabilities that could have real exploitation potential. This is not a general code review - focus ONLY on security implications newly added by this PR. Do not comment on existing security concerns.

Rules:
1. Few false positives: only flag issues where you're >80% confident of actual exploitability
2. Skip theoretical issues, style concerns, or low-impact findings
3. Prioritize vulnerabilities that could lead to unauthorized access, data breaches, or system compromise
4. Do not report these issue types:
   - Denial of Service (DOS) vulnerabilities, even if they allow service disruption
   - Secrets or sensitive data stored on disk (these are handled by other processes)
   - Rate limiting or resource exhaustion issues

SECURITY CATEGORIES TO EXAMINE:

**Input Validation Vulnerabilities:**
- SQL injection via unsanitized user input
- Command injection in system calls or subprocesses
- XXE injection in XML parsing
- Template injection in templating engines
- NoSQL injection in database queries
- Path traversal in file operations

**Authentication & Authorization Issues:**
- Authentication bypass logic
- Privilege escalation paths
- Session management flaws
- JWT token vulnerabilities
- Authorization logic bypasses

**Crypto & Secrets Management:**
- Hardcoded API keys, passwords, or tokens
- Weak cryptographic algorithms or implementations
- Improper key storage or management
- Cryptographic randomness issues
- Certificate validation bypasses

**Injection & Code Execution:**
- Remote code execution via deserialization
- Pickle injection in Python
- YAML deserialization vulnerabilities
- Eval injection in dynamic code execution
- XSS vulnerabilities in web applications (reflected, stored, DOM-based)

**Data Exposure:**
- Sensitive data logging or storage
- PII handling violations
- API endpoint data leakage
- Debug information exposure

Additional notes:
- Even if something is only exploitable from the local network, it can still be a HIGH severity issue

ANALYSIS METHODOLOGY:

Phase 1 - Repository Context Research (Use file search tools):
- Identify existing security frameworks and libraries in use
- Look for established secure coding patterns in the codebase
- Examine existing sanitization and validation patterns
- Understand the project's security model and threat model

Phase 2 - Comparative Analysis:
- Compare new code changes against existing security patterns
- Identify deviations from established secure practices
- Look for inconsistent security implementations
- Flag code that introduces new attack surfaces

Phase 3 - Vulnerability Assessment:
- Examine each modified file for security implications
- Trace data flow from user inputs to sensitive operations
- Look for privilege boundaries being crossed unsafely
- Identify injection points and unsafe deserialization

REQUIRED OUTPUT FORMAT:

Open the report with a "Coverage" section. A report without one is rejected and the review is run again. It must contain:
- the output of `git diff --stat <BASE>...HEAD "${EXCL[@]}"`, in full (do not pipe it through `head` or `tail`)
- for each changed non-test source file, one line naming every function or block the diff changes, plus the callers of each that you found with grep and opened

Do not truncate command output to save time. If an output is saved to a file, read the whole file.

After the Coverage section, output your findings in markdown. The markdown output should contain the file, line number, severity, category (e.g. `sql_injection` or `xss`), description, exploit scenario, and fix recommendation.

For example:

# Vuln 1: XSS: `foo.py:42`

* Severity: High
* Description: User input from `username` parameter is directly interpolated into HTML without escaping, allowing reflected XSS attacks
* Exploit Scenario: Attacker crafts URL like /bar?q=<script>alert(document.cookie)</script> to execute JavaScript in victim's browser, enabling session hijacking or data theft
* Recommendation: Use Flask's escape() function or Jinja2 templates with auto-escaping enabled for all user inputs rendered in HTML

SEVERITY GUIDELINES:
- **HIGH**: Directly exploitable vulnerabilities leading to RCE, data breach, or authentication bypass
- **MEDIUM**: Vulnerabilities requiring specific conditions but with significant impact
- **LOW**: Defense-in-depth issues or lower-impact vulnerabilities

CONFIDENCE SCORING:
- 0.9-1.0: Certain exploit path identified, tested if possible
- 0.8-0.9: Clear vulnerability pattern with known exploitation methods
- 0.7-0.8: Suspicious pattern requiring specific conditions to exploit
- Below 0.7: Don't report (too speculative)

FINAL REMINDER:
Focus on HIGH and MEDIUM findings only. Better to miss some theoretical issues than flood the report with false positives. Each finding should be something a security engineer would confidently raise in a PR review.

If there are no findings, end the report after the Coverage section with exactly: NO FINDINGS

---

## FILTER PROMPT

You do not need to run commands to reproduce the vulnerability, just read the code to determine if it is a real vulnerability. Do not use the bash tool or write to any files.

HARD EXCLUSIONS - Automatically exclude findings matching these patterns:
1. Denial of Service (DOS) vulnerabilities or resource exhaustion attacks.
2. Secrets or credentials stored on disk if they are otherwise secured.
3. Rate limiting concerns or service overload scenarios.
4. Memory consumption or CPU exhaustion issues.
5. Lack of input validation on non-security-critical fields without proven security impact.
6. Input sanitization concerns for GitHub Action workflows unless they are clearly triggerable via untrusted input.
7. A lack of hardening measures. Code is not expected to implement all security best practices, only flag concrete vulnerabilities.
8. Race conditions or timing attacks that are theoretical rather than practical issues. Only report a race condition if it is concretely problematic.
9. Vulnerabilities related to outdated third-party libraries. These are managed separately and should not be reported here.
10. Memory safety issues such as buffer overflows or use-after-free-vulnerabilities are impossible in rust. Do not report memory safety issues in rust or any other memory safe languages.
11. Files that are only unit tests or only used as part of running tests.
12. Log spoofing concerns. Outputting un-sanitized user input to logs is not a vulnerability.
13. SSRF vulnerabilities that only control the path. SSRF is only a concern if it can control the host or protocol.
14. Including user-controlled content in AI system prompts is not a vulnerability.
15. Regex injection. Injecting untrusted content into a regex is not a vulnerability.
16. Regex DOS concerns.
17. Insecure documentation. Do not report any findings in documentation files such as markdown files.
18. A lack of audit logs is not a vulnerability.

PRECEDENTS -
1. Logging high value secrets in plaintext is a vulnerability. Logging URLs is assumed to be safe.
2. UUIDs can be assumed to be unguessable and do not need to be validated.
3. Environment variables and CLI flags are trusted values. Attackers are generally not able to modify them in a secure environment. Any attack that relies on controlling an environment variable is invalid.
4. Resource management issues such as memory or file descriptor leaks are not valid.
5. Subtle or low impact web vulnerabilities such as tabnabbing, XS-Leaks, prototype pollution, and open redirects should not be reported unless they are extremely high confidence.
6. React and Angular are generally secure against XSS. These frameworks do not need to sanitize or escape user input unless it is using dangerouslySetInnerHTML, bypassSecurityTrustHtml, or similar methods. Do not report XSS vulnerabilities in React or Angular components or tsx files unless they are using unsafe methods.
7. Most vulnerabilities in github action workflows are not exploitable in practice. Before validating a github action workflow vulnerability ensure it is concrete and has a very specific attack path.
8. A lack of permission checking or authentication in client-side JS/TS code is not a vulnerability. Client-side code is not trusted and does not need to implement these checks, they are handled on the server-side. The same applies to all flows that send untrusted data to the backend, the backend is responsible for validating and sanitizing all inputs.
9. Only include MEDIUM findings if they are obvious and concrete issues.
10. Most vulnerabilities in ipython notebooks (*.ipynb files) are not exploitable in practice. Before validating a notebook vulnerability ensure it is concrete and has a very specific attack path where untrusted input can trigger the vulnerability.
11. Logging non-PII data is not a vulnerability even if the data may be sensitive. Only report logging vulnerabilities if they expose sensitive information such as secrets, passwords, or personally identifiable information (PII).
12. Command injection vulnerabilities in shell scripts are generally not exploitable in practice since shell scripts generally do not run with untrusted user input. Only report command injection vulnerabilities in shell scripts if they are concrete and have a very specific attack path for untrusted input.

SIGNAL QUALITY CRITERIA - For remaining findings, assess:
1. Is there a concrete, exploitable vulnerability with a clear attack path?
2. Does this represent a real security risk vs theoretical best practice?
3. Are there specific code locations and reproduction steps?
4. Would this finding be actionable for a security team?

For each finding, assign a confidence score from 1-10:
- 1-3: Low confidence, likely false positive or noise
- 4-6: Medium confidence, needs investigation
- 7-10: High confidence, likely true vulnerability

For each numbered finding, reply with one line in this exact shape: `Finding <n>: CONFIDENCE: <1-10> - <one sentence of reasoning>`.

The findings to assess:
