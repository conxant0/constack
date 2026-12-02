part_acs() {
  awk -v id="$2" '/^## / { sec = substr($0, 4); next }
    sec == "Parts" && index($0, "- " id ":") == 1 { found = 1; t = $0; sub(/^- [^:]*:/, "", t); sub(/; *files:.*/, "", t)
      while (match(t, /US-[0-9]+[.]AC[0-9]+[a-z]?/)) { print substr(t, RSTART, RLENGTH); t = substr(t, RSTART + RLENGTH) } }
    END { exit !found }' "$1"
}
