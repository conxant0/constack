ac_uncovered() {
  AC_SUBJECTS=$1 awk '
    BEGIN { n=split(ENVIRON["AC_SUBJECTS"], s, "\n"); for (i=1; i<=n; i++) if (match(s[i], /^(test|proof)\([^)]*\):/)) { k=substr(s[i], 1, RLENGTH); sub(/^[a-z]+\(/, "", k); sub(/\):$/, "", k); have[k]=1 } }
    /^- US-[0-9]+[.]AC[0-9]+[a-z]?:/ { id=$2; sub(/:$/, "", id)
      if (!(id in have)) { print FNR, id; bad=1 } }
    END { exit bad }' "$2"
}
