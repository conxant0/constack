visible() {
  local i
  printf '## What this does\nAdds a score.\n\n## How it works\nScoring, in order:\n```text\n'
  for ((i = 1; i <= ${STEPS:-2}; i++)); do printf '%d. step %d\n' "$i" "$i"; done
  printf '```\n\n## What I need from you\n%s\n\n' "${ASK:-Is the naming right?}"
}
fold() {
  local i
  [ $# -gt 0 ] || set -- '| CSV export | nothing | `pytest tests/test_export.py`: 12 passed |'
  printf '<details><summary>Details</summary>\n\n**Size:** source +1 -0.\n\n**Other features affected:**\n\n'
  printf '| Feature | What changes for it | Proof |\n|---|---|---|\n'
  printf '%s\n' "$@"
  printf '\n**Open PRs:** none open into main (`gh pr list` was empty).\n\n<details><summary>Code diff</summary>\n\n```diff\n'
  for ((i = 1; i <= ${DIFF_LINES:-1}; i++)); do printf '+line %d\n' "$i"; done
  printf '```\n\n</details>\n\n</details>\n'
}
expect() {
  local name=$1 want_rc=$2 want=$3 out rc
  out=$("$c" "$4" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}
