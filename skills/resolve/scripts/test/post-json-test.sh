#!/usr/bin/env bash
set -u
pr=$(cd "$(dirname "$0")/.." && pwd)/pr
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/bin"; log=$d/gh.log; : > "$log"
cat > "$d/bin/gh" <<'GH'
#!/usr/bin/env bash
log=$FAKE_GH_LOG; n=$(( $(wc -l < "$log") + 1 )); all="$*"; id=; body=
for a in "$@"; do case $a in id=*) id=${a#id=} ;; body=*) body=${a#body=} ;; esac; done
body=${body//$'\n'/\\n}
case $all in
  *addPullRequestReviewThreadReply*) line="reply $id $body"; out="https://github.com/o/r/pull/7#discussion_r$n" ;;
  *resolveReviewThread*) line="resolve $id"; out=true ;;
  *issues/*/comments*) p=${all#*issues/}; p=${p%%/comments*}; line="comment $p $body"; out="https://github.com/o/r/pull/7#issuecomment-$n" ;;
  *) echo "unexpected $all" >> "$log"; exit 9 ;;
esac
if [ -n "${FAKE_GH_FAIL:-}" ] && [ "${line#"$FAKE_GH_FAIL"}" != "$line" ]; then echo "gh: HTTP 502" >&2; exit 1; fi
echo "$line" >> "$log"; echo "$out"
GH
chmod +x "$d/bin/gh"
export PATH="$d/bin:$PATH" FAKE_GH_LOG=$log
fail=0

# 1. Refuses unapproved declined item without sending anything
cat > "$d/a.json" <<'JSON'
[
  {"id": "R1", "thread_id": "T1", "decided_by": "reviewer", "outcome": "fixed abc1234", "reply_text": "renamed flag"},
  {"id": "R2", "thread_id": "T2", "decided_by": "agent", "outcome": "declined", "reply_text": "kept old name"}
]
JSON
out=$("$pr" post 7 "$d/a.json" 2>"$d/err"); rc=$?
[ "$rc" = 1 ] && [ ! -s "$log" ] && grep -qF "Fix:" "$d/err" || { echo "FAIL unapproved decline: rc=$rc log=$(cat "$log") err=$(cat "$d/err")"; fail=1; }

# 2. Posts approved items once, resolves only fully-fixed threads, writes reply_url back
cat > "$d/b.json" <<'JSON'
[
  {"id": "R1", "thread_id": "T1", "decided_by": "reviewer", "outcome": "fixed abc1234", "reply_text": "renamed flag"},
  {"id": "R2", "thread_id": "T2", "decided_by": "you", "outcome": "declined", "reply_text": "kept old name"},
  {"id": "R3", "review_url": "https://github.com/o/r/pull/7#review-1", "item": 1, "decided_by": "reviewer", "outcome": "answered", "reply_text": "caches token"}
]
JSON
out=$("$pr" post 7 "$d/b.json" 2>"$d/err"); rc=$?
want_log=$'reply T1 Fixed in abc1234: renamed flag\nresolve T1\nreply T2 kept old name\ncomment 7 caches token'
[ "$rc" = 0 ] && [ "$(cat "$log")" = "$want_log" ] || { printf 'FAIL post sends: rc=%s\nlog:\n%s\nerr:%s\n' "$rc" "$(cat "$log")" "$(cat "$d/err")"; fail=1; }

# 3. Idempotent re-run sends nothing
: > "$log"
out=$("$pr" post 7 "$d/b.json" 2>"$d/err"); rc=$?
[ "$rc" = 0 ] && [ ! -s "$log" ] && [ -z "$out" ] || { echo "FAIL idempotent rerun: rc=$rc out=$out log=$(cat "$log")"; fail=1; }

# 4. Invalid JSON exits 2 with Fix:
echo 'not json' > "$d/bad.json"
"$pr" post 7 "$d/bad.json" > /dev/null 2>"$d/err"; rc=$?
[ "$rc" = 2 ] && grep -qF "Fix:" "$d/err" || { echo "FAIL bad json: rc=$rc err=$(cat "$d/err")"; fail=1; }

# 5. Partial gh failure exits 3 with Fix:
cat > "$d/c.json" <<'JSON'
[{"id": "R1", "thread_id": "T1", "decided_by": "reviewer", "outcome": "fixed abc1234", "reply_text": "ok"}]
JSON
FAKE_GH_FAIL="resolve T1" "$pr" post 7 "$d/c.json" > /dev/null 2>"$d/err"; rc=$?
[ "$rc" = 3 ] && grep -qF "Fix:" "$d/err" || { echo "FAIL gh failure: rc=$rc err=$(cat "$d/err")"; fail=1; }

[ $fail = 0 ] && echo "OK post-json-test"; exit $fail
