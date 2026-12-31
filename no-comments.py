#!/usr/bin/env python3
"""Refuse a commit that adds comments to Python, TypeScript or JavaScript. git-hooks/dispatch runs it before each commit.

Passes: Python docstrings, licences, instructions to tools (noqa, eslint-disable), any comment with a link, and
comments the same commit moves. Merges and conflict fixes are skipped, because they carry other people's lines.
"""
import io
import re
import subprocess
import sys
import tokenize

SCRIPT = (".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".mts", ".cts")
GENERATED = re.compile(r"\.(gen|min)\.|(^|/)(vendor|node_modules)/")
SOURCED = re.compile(r"https?://|copyright|spdx-license-identifier|@license", re.I)
TOOL = re.compile(
    r"\W*(noqa\b|nosec\b|nosemgrep|type:\s*ignore|pragma:|coding[:=]|(pylint|mypy|ruff|isort):|fmt:\s*(on|off|skip)"
    r"|eslint-(disable|enable)|(prettier|biome|@vite)-ignore|@ts-[a-z]|(istanbul|c8|v8) ignore|webpack[A-Z]\w+:"
    r"|__PURE__|<reference\b|@(vitest|jest)-environment|@jsx)")
REGEX = re.compile(r"/(?![*/])(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\n\[])+/[a-z]*")
STRING = re.compile(r"\"(?:\\[\s\S]|[^\"\\\n])*\"|'(?:\\[\s\S]|[^'\\\n])*'")
TEMPLATE = re.compile(r"(?:\\[\s\S]|\$(?!\{)|[^`\\$])*(`|\$\{|$)")


def git(*args):
    return subprocess.run(["git", *args], capture_output=True).stdout.decode("utf-8", "replace")


def python_comments(source):
    found = []
    try:
        for token in tokenize.generate_tokens(io.StringIO(source).readline):
            if token.type == tokenize.COMMENT and not (token.start[0] == 1 and token.string.startswith("#!")):
                found.append((token.start[0], token.start[0], token.string))
    except (tokenize.TokenError, SyntaxError):
        pass
    return found


def script_comments(source):
    found, at, last, braces = [], 0, "", []
    while at < len(source):
        char, end = source[at], at + 1
        if source.startswith("//", at) and source[at - 1:at] != ":":
            end = (source.find("\n", at) + 1 or len(source) + 1) - 1
            found.append((at, end))
        elif source.startswith("/*", at):
            end = (source.find("*/", at + 2) + 1 or len(source) - 1) + 1
            found.append((at, end))
        elif char in "\"'" and STRING.match(source, at):
            end, last = STRING.match(source, at).end(), char
        elif char == "`" or (char == "}" and braces and braces[-1] == 0):
            if char == "}":
                braces.pop()
            template = TEMPLATE.match(source, at + 1)
            end, last = template.end(), "`"
            if template.group(1) == "${":
                braces.append(0)
                last = "{"
        elif char == "/" and REGEX.match(source, at) and (
                last in "(,=:[!&|?{};+" or re.search(r"(return|=>|typeof)\s*$", source[max(0, at - 12):at])):
            end, last = REGEX.match(source, at).end(), "/"
        else:
            if braces and char in "{}":
                braces[-1] += 1 if char == "{" else -1
            if not char.isspace():
                last = char
        at = end
    line = lambda position: source.count("\n", 0, position) + 1
    return [(line(start), line(end), source[start:end]) for start, end in found]


def staged_lines():
    added, removed, path, line = {}, set(), None, 0
    for text in git("-c", "core.quotePath=false", "diff", "--cached", "-U0", "-M", "--no-color", "--no-ext-diff",
                    "--src-prefix=a/", "--dst-prefix=b/").split("\n"):
        if text.startswith("diff --git "):
            path, line = None, 0
        elif text.startswith("+++ b/") and not line:
            path = text[6:].rstrip("\t")
        elif text.startswith("@@"):
            line = int(re.search(r"\+(\d+)", text).group(1)) or 1
        elif text.startswith("+") and path and line:
            added.setdefault(path, set()).add(line)
            line += 1
        elif text.startswith("-") and line:
            removed.add(text[1:].strip())
    return added, removed


def unsourced(comments):
    block = []
    for comment in [*comments, None]:
        if block and (comment is None or comment[0] > block[-1][1] + 1):
            if not any(SOURCED.search(text) for _, _, text in block):
                yield from (c for c in block if not TOOL.match(c[2]))
            block = []
        block.append(comment)


def refused():
    added, removed = staged_lines()
    for path, lines in added.items():
        if GENERATED.search(path) or not path.endswith((".py", *SCRIPT)):
            continue
        source = git("show", ":" + path)
        rows = source.split("\n")
        for start, end, _ in unsourced((python_comments if path.endswith(".py") else script_comments)(source)):
            new = [n for n in range(start, end + 1) if n in lines and rows[n - 1].strip() not in removed]
            if new:
                yield path, new[0], rows[new[0] - 1].strip()[:100]


def main():
    if any(git("rev-parse", "-q", "--verify", head) for head in
           ("MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "REBASE_HEAD")):
        return 0
    found = list(refused())
    if not found:
        return 0
    print(f"pre-commit: blocked: this commit adds {len(found)} comment(s):", file=sys.stderr)
    for path, line, text in found[:20]:
        print(f"  {path}:{line}: {text}", file=sys.stderr)
    print("  Fix: delete each one and make the code say it: a clearer name, a smaller function. Finish a todo now or tell the user\n"
          "  about it. If the comment states a rule a user would notice breaking and no test covers it, write that one test.\n"
          "  A note on how an outside system behaves may stay when it links to the source. Do not use --no-verify.", file=sys.stderr)
    return 1


sys.exit(main())
