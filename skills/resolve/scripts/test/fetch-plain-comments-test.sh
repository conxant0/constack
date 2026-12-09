#!/usr/bin/env bash
set -u
pr=$(cd "$(dirname "$0")/.." && pwd)/pr
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/bin"
cat > "$d/data.json" <<'JSON'
{"data":{"repository":{"pullRequest":{
  "reviewThreads":{"nodes":[]},
  "reviews":{"nodes":[
    {"state":"CHANGES_REQUESTED","body":"1. fix it","url":"R1","submittedAt":"2026-01-02T00:00:00Z","author":{"login":"ann","__typename":"User"}},
    {"state":"APPROVED","body":"","url":"R2","submittedAt":"2026-01-04T00:00:00Z","author":{"login":"bob","__typename":"User"}}]},
  "comments":{"nodes":[
    {"body":"before ann's review","url":"C1","createdAt":"2026-01-01T00:00:00Z","author":{"login":"ann","__typename":"User"}},
    {"body":"after ann's review","url":"C2","createdAt":"2026-01-03T00:00:00Z","author":{"login":"ann","__typename":"User"}},
    {"body":"bob before approving","url":"C3","createdAt":"2026-01-03T00:00:00Z","author":{"login":"bob","__typename":"User"}},
    {"body":"bob after approving","url":"C4","createdAt":"2026-01-05T00:00:00Z","author":{"login":"bob","__typename":"User"}},
    {"body":"cat never reviewed","url":"C5","createdAt":"2026-01-01T00:00:00Z","author":{"login":"cat","__typename":"User"}},
    {"body":"mine","url":"C6","createdAt":"2026-01-05T00:00:00Z","author":{"login":"me","__typename":"User"}},
    {"body":"a bot","url":"C7","createdAt":"2026-01-05T00:00:00Z","author":{"login":"ci","__typename":"Bot"}}]}}}}}
JSON
cat > "$d/bin/gh" <<GH
#!/usr/bin/env bash
case "\$*" in
  *'repos/{owner}/{repo}'*) echo o/r ;;
  *'api user'*) echo me ;;
  *graphql*) cat "$d/data.json" ;;
  *) echo "unexpected \$*" >&2; exit 9 ;;
esac
GH
chmod +x "$d/bin/gh"
out=$(PATH="$d/bin:$PATH" "$pr" fetch 7 | jq -c .comments)
want='[{"who":"ann","body":"after ann'"'"'s review","url":"C2"},{"who":"bob","body":"bob after approving","url":"C4"},{"who":"cat","body":"cat never reviewed","url":"C5"}]'
[ "$out" = "$want" ] || { printf 'FAIL fetch returns plain PR comments:\n%s\nwant:\n%s\n' "$out" "$want"; exit 1; }
