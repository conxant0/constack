#!/usr/bin/env python3
"""Refuse a commit that adds comments to Python, TypeScript or JavaScript. git-hooks/dispatch runs it before each commit.

Passes: Python docstrings, licences, instructions to tools (noqa, eslint-disable), any comment with a link, and
comments that were moved or edited in place, as long as an edit leaves no more comment lines than it replaced. Merges, squashes and rebases are skipped, because they carry other people's lines.
Exits 3 when it refuses. Any other failure is a fault here, and dispatch lets the commit through with a warning.
"""
import bisect
import io
import os
import re
import subprocess
import sys
import tokenize

SCRIPT = (".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".mts", ".cts")
GENERATED = re.compile(r"\.(gen|min)\.|_pb2\.py|(^|/)(vendor|node_modules)/")
GENERATED_HEAD = re.compile(r"^\s*(#|//|/?\*).*(@generated|auto-?generated|do not edit)", re.I | re.M)
LONGEST_LINE = 5000
SOURCED = re.compile(r"https?://|copyright|licensed under|(mit|apache|bsd|gpl)\W.{0,20}licen[sc]e|spdx-|/// script", re.I)
TOOL = re.compile(
    r"\W*(noqa\b|nosec\b|nosemgrep|type:\s*ignore|pragma:|coding[:=]|(pylint|mypy|ruff|isort|pyright|flake8):"
    r"|fmt:\s*(on|off|skip)|(eslint|oxlint)-(disable|enable)|eslint [\w@/-]+:|(prettier|biome|@vite|deno-lint)-ignore"
    r"|@ts-[a-z]|(istanbul|c8|v8) ignore|webpack[A-Z]\w+:|__PURE__|<reference\b|@(vitest|jest)-environment|@jsx"
    r"|@(type|typedef|satisfies)\b|sourceMappingURL)|/\*\s*globals?\s")
COMMENT_LINE = re.compile(r"(^|\s)(#|//|/?\*+)\s*\w")
REGEX = re.compile(r"/(?![*/])(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\n\[])+/[a-z]*")
STRING = re.compile(r"\"(?:\\[\s\S]|[^\"\\\n])*\"|'(?:\\[\s\S]|[^'\\\n])*'")
TEMPLATE = re.compile(r"(?:\\[\s\S]?|\$(?!\{)|[^`\\$])*(`|\$\{|$)")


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
        if source.startswith("//", at) and (at == 0 or source[at - 1] not in ":>"):
            end = (source.find("\n", at) + 1 or len(source) + 1) - 1
            found.append((at, end))
        elif source.startswith("/*", at) and not re.match(r"[\w>]", source[at - 1:at]):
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
        elif char == "/" and source[end:end + 1] != ">" and REGEX.match(source, at) and (
                last in "(,=:[!&|?{};+" or re.search(r"(return|=>|typeof|case)\s*$", source[max(0, at - 12):at])):
            end, last = REGEX.match(source, at).end(), "/"
        else:
            if braces and char in "{}":
                braces[-1] += 1 if char == "{" else -1
            if not char.isspace():
                last = char
        at = end
    breaks = [m.start() for m in re.finditer("\n", source)]
    line = lambda position: bisect.bisect_left(breaks, position) + 1
    return [(line(start), line(end), source[start:end]) for start, end in found]


def staged_changes():
    changes, removed, path, line, allowance = {}, [], None, 0, [0]
    for text in git("-c", "core.quotePath=false", "diff", "--cached", "-U0", "-M", "--no-color", "--no-ext-diff",
                    "--src-prefix=a/", "--dst-prefix=b/").split("\n"):
        if text.startswith("diff --git "):
            path, line = None, 0
        elif text.startswith("+++ b/") and not line:
            path = text[6:].rstrip("\t")
        elif text.startswith("@@"):
            line = int(re.search(r"\+(\d+)", text).group(1)) or 1
            allowance = [0]
        elif text.startswith("+") and path and line:
            changes.setdefault(path, {})[line] = allowance
            line += 1
        elif text.startswith("-") and line:
            removed.append(text[1:])
            allowance[0] += bool(COMMENT_LINE.search(text[1:]))
    return changes, "\n".join(removed)


def unsourced(comments):
    block = []
    for comment in [*comments, None]:
        if block and (comment is None or comment[0] > block[-1][1] + 1):
            if not any(SOURCED.search(text) for _, _, text in block):
                yield from (c for c in block if not TOOL.match(c[2]))
            block = []
        block.append(comment)


def refused():
    changes, removed = staged_changes()
    for path, added in changes.items():
        if GENERATED.search(path) or not path.endswith((".py", *SCRIPT)):
            continue
        source = git("show", ":" + path)
        rows = source.split("\n")
        if GENERATED_HEAD.search("\n".join(rows[:5])) or max(map(len, rows)) > LONGEST_LINE:
            continue
        for start, _, text in unsourced((python_comments if path.endswith(".py") else script_comments)(source)):
            for line, part in enumerate(text.split("\n"), start):
                part = part.strip()
                if line not in added or not re.search(r"\w", part) or part in removed:
                    continue
                if added[line][0]:
                    added[line][0] -= 1
                else:
                    yield path, line, part[:100]


def main():
    state = ("MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "SQUASH_MSG", "rebase-merge", "rebase-apply")
    if any(os.path.exists(git("rev-parse", "--git-path", name).rstrip("\n")) for name in state):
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
    return 3


sys.exit(main())
