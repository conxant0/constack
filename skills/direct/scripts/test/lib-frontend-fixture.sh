. "$(dirname "${BASH_SOURCE[0]}")/lib-fixture.sh"
. "$(dirname "${BASH_SOURCE[0]}")/lib-py.sh"

fe_python() { # fe_python <$1 of the test> <test name>: prints an absolute python that has pytest, or fails with a Fix
  local py=${1:-python3}
  py=$(command -v "$py") || py=$1
  need_pytest "$py" "$2"
  printf '%s' "$py"
}

fe_repo() { # fe_repo <dir> [<runner name>]: two frontend packages, one backend package, a fake runner outside the repo
  local r=$1 n=${2:-bun}
  rm -rf "$r" "$r.x"; mkdir -p "$r/pkg/web" "$r/pkg/admin" "$r/pkg/tests" "$r.x/bin"
  export FE_LOG=$r.x/runner.log FE_COUNT=$r.x/count BE_LOG=$r.x/backend.log
  FE_BIN=$r.x/bin
  cat > "$FE_BIN/$n" <<'EOF'
#!/bin/sh
case "$1 $2" in "run test"|"x vitest") shift 2 ;; *) echo "unknown command: $*"; exit 2 ;; esac
echo "$(basename "$PWD"):$*" >> "$FE_LOG"
[ $# -gt 0 ] || set -- $(find . -name '*.test.ts' | sort)
rc=0; for f; do sh "$f" || rc=1; done; exit $rc
EOF
  chmod +x "$FE_BIN/$n"
  git -C "$r" init -q
  git -C "$r" config user.email t@example.com
  git -C "$r" config user.name t
  echo 1 > "$r/pkg/web/app.txt"; echo '{}' > "$r/pkg/web/package.json"
  echo 1 > "$r/pkg/admin/app.txt"; echo '{}' > "$r/pkg/admin/package.json"
  echo 'X = 1' > "$r/pkg/src.py"
  printf 'def test_old():\n    assert True\n' > "$r/pkg/tests/test_old.py"
  git -C "$r" add -A
  git -C "$r" commit -qm init
  base=$(git -C "$r" rev-parse HEAD)
}

fe_test() { # fe_test <file name> <want>: a frontend test that passes when app.txt of its package holds <want>
  printf 'grep -qx %s app.txt || { echo "expected %s in app.txt (%s)"; exit 1; }' "$2" "$2" "$1"
}

be_test() { # be_test <want>: a backend test that passes when src.X is <want>, and adds a line to BE_LOG on each run
  printf 'import os, sys\nsys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))\nimport src\ndef test_new():\n    open(os.environ["BE_LOG"], "a").write("test_new\\n")\n    assert src.X == %s\n' "$1"
}

fe_step() { # fe_step <runner command>: the frontend step of a Test command, with the fake runner put on PATH
  printf '(cd pkg/web && export PATH="%s:$PATH" && %s)' "$FE_BIN" "$1"
}

fe_verify() { # fe_verify <python> <frontend steps>: a Test command that adds a line to FE_COUNT on each full run
  printf 'echo x >> %s; %s && (cd pkg && %s -m pytest -q -p no:cacheprovider)' "$FE_COUNT" "$2" "$1"
}

fe_lines() { # fe_lines <file> : how many lines it holds, 0 when missing
  [ -f "$1" ] && wc -l < "$1" | tr -d ' ' || echo 0
}
