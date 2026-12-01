#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
mkdir -p "$d/bin"; printf '#!/bin/sh\n' > "$d/bin/osascript"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "$CALLS"\necho %s\n' "'{\"result\":\"ok\",\"session_id\":\"none\"}'" > "$d/bin/claude"
chmod +x "$d/bin/"*
export CALLS=$d/calls

mkdir -p "$d/r/docs/work/x"; cd "$d/r" || exit 1
git init -q; git config user.email t@t; git config user.name t
echo spec > docs/work/x/spec.md
printf '# X\n\nBranch: b\nBase: origin/main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | todo |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n\n## Rulings\n' > docs/work/x/index.md
git add docs; git commit -qm plan
rm -f "$CALLS"; PATH=$d/bin:$PATH HOME=$d "$s/afk-loop" docs/work/x/index.md >/dev/null 2>&1
first=$(head -1 "$CALLS" 2>/dev/null)
case $first in "-p /direct docs/work/x/spec.md AFK "*) ;; *) echo "FAIL US-2.AC1 first session: $first"; fail=1 ;; esac

[ $fail = 0 ] && echo "OK drop-build-afk-loop-test"; exit $fail
