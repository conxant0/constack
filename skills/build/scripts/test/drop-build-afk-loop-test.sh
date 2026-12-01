#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
b=/buil; needle="${b}d"
mkdir -p "$d/bin"; printf '#!/bin/sh\n' > "$d/bin/osascript"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "$CALLS"\necho %s\n' "'{\"result\":\"ok\",\"session_id\":\"none\"}'" > "$d/bin/claude"
chmod +x "$d/bin/"*
export CALLS=$d/calls

for tk in folder none; do
  rm -rf "$d/r"; mkdir -p "$d/r/docs/work/x"; cd "$d/r" || exit 1
  git init -q; git config user.email t@t; git config user.name t
  echo spec > docs/work/x/spec.md
  printf '# X\n\nBranch: b\nBase: origin/main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | todo |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n\n## Rulings\n' > docs/work/x/index.md
  [ $tk = none ] || { mkdir docs/work/x/tickets; echo t > docs/work/x/tickets/T01-a.md; }
  git add docs; git commit -qm plan
  rm -f "$CALLS"; PATH=$d/bin:$PATH HOME=$d "$s/afk-loop" docs/work/x/index.md >/dev/null 2>&1
  first=$(head -1 "$CALLS" 2>/dev/null)
  case $first in "-p /direct docs/work/x/spec.md AFK "*) ;; *) echo "FAIL US-2.AC1 tickets $tk, first session: $first"; fail=1 ;; esac
  ! grep -q -- "-p $needle" "$CALLS" 2>/dev/null || { echo "FAIL US-2.AC1 tickets $tk started the ticket build"; fail=1; }
done
grep -nE "$needle([^/A-Za-z]|\$)" "$s/afk-loop" | sed 's/^/FAIL US-2.AC1 afk-loop names the ticket build: /' | grep . && fail=1

[ $fail = 0 ] && echo "OK drop-build-afk-loop-test"; exit $fail
