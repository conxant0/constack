#!/usr/bin/env bash
# install-chmod-test.sh: install.sh makes the scripts it lists and every hook executable again. Runs a copy of this
# checkout against a throwaway HOME, never the real ones. Prints FAIL lines, exit 1 on any.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL install-chmod-test: $1"; echo "Fix: $2"; fail=1; }

src=$d/constack; mkdir -p "$src/skills/direct" "$d/home"
cp "$repo/install.sh" "$repo/settings.example.json" "$src/"
cp -R "$repo/skills/direct/scripts" "$src/skills/direct/"
cp -R "$repo/hooks" "$src/"
hook=$(ls "$src"/hooks/* | head -n 1)
chmod -x "$src/skills/direct/scripts/suite" "$hook"
HOME=$d/home XDG_CONFIG_HOME=$d/home/.config bash "$src/install.sh" > /dev/null 2>&1
for f in "$src/skills/direct/scripts/suite" "$hook"; do
  [ -x "$f" ] || bad "${f#"$src"/} is not executable after install.sh" \
    "list it in install.sh's chmod +x line, with a space between each path or glob (\"\$src\"/skills/direct/scripts/{...} \"\$src\"/hooks/*)."
done

[ $fail = 0 ] && echo "OK install-chmod-test"; exit $fail
