applied=
patch_apply() { git -C "$root" apply "$1" && applied=$1; }
patch_restore() { [ -z "$applied" ] || git -C "$root" apply -R "$applied"; applied=; }
trap patch_restore EXIT; trap 'patch_restore; exit 130' INT; trap 'patch_restore; exit 143' TERM
patch_files() { git -C "$root" apply --numstat "$1" | cut -f3; }
patch_dirty() { git -C "$root" status --porcelain -- "$@" | cut -c4- | paste -sd, - | sed 's/,/, /g'; }
patch_applies() { git -C "$root" apply --check "$1" 2>/dev/null; }
