export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
s=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
d=$(mktemp -d) && d=$(cd "$d" && pwd -P) || exit 1; trap 'rm -rf "$d"' EXIT
fail=0

bad() { echo "FAIL $*"; fail=1; }

same() { # same <name> <got> <want>
  [ "$2" = "$3" ] || bad "$(printf '%s: got:\n%s\nwant:\n%s' "$@")"
}

expect() { # expect <name> <exit> <output> <command...>
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$@" 2>&1); rc=$?
  same "$name" "exit $rc: $out" "exit $want_rc: $want"
}

repo() { # repo <dir> [<branch>]
  mkdir -p "$1"; git -C "$1" init -q -b "${2:-main}"
  git -C "$1" config user.email t@t; git -C "$1" config user.name t
}

save() { git -C "$1" add -A; git -C "$1" commit -q --allow-empty -m "${2:-save}"; }

sedi() { # sedi <sed script> <file>: in-place edit with a backup suffix, which BSD and GNU sed read the same way
  sed -i.bak "$1" "$2" && rm -f "$2.bak"
}
