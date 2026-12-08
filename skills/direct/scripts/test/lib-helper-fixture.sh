. "$(dirname "${BASH_SOURCE[0]}")/lib-frontend-fixture.sh"

hf_index() {
  printf '# X: build index\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: %s; files: pkg\n\n## Rulings\n' "$1" > "$2"
}

hf_fe_test() {
  printf '# imports %s\ngrep -qx "$(cat app.txt)" %s || { echo "expected app.txt in %s"; exit 1; }\n' "$1" "$2" "$2"
}

hf_be_test() {
  printf 'import os, sys\nsys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))\n%s\ndef test_%s():\n    open(os.environ["BE_LOG"], "a").write("test_%s\\n")\n    assert %s\n' "$1" "$2" "$2" "$3"
}

hf_check() {
  head=$(git -C "$r" rev-parse HEAD)
  out=$("$s/check-red-green.sh" --part-tests "$r" "$base" "$(fe_verify "$py" "$(fe_step 'bun run test')")" "$d/index.md:P1" "$base" 2>&1); rc=$?
}

hf_case() { # hf_case <ac> <pre files...> -- <red files...> -- <green files...>: base is the pre commit
  local ac=$1 pre=() red=() green=(); shift
  while [ "$1" != -- ]; do pre+=("$1" "$2"); shift 2; done; shift
  while [ "$1" != -- ]; do red+=("$1" "$2"); shift 2; done; shift
  while [ $# -gt 0 ]; do green+=("$1" "$2"); shift 2; done
  fe_repo "$r"; hf_index "$ac" "$d/index.md"
  fx_commit "$r" 'chore: older tests' "${pre[@]}" > /dev/null
  base=$(git -C "$r" rev-parse HEAD)
  fx_commit "$r" "test($ac): red" "${red[@]}" > /dev/null
  fx_commit "$r" "feat($ac): green" "${green[@]}" > /dev/null
  hf_check
}
