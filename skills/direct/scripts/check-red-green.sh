#!/usr/bin/env bash
# check-red-green.sh [--part-tests] <worktree> <base-sha> "<verify command>" [<ticket.md> | <index.md>:<part id> [<ticket-start-sha>]]
#   DELIVERS: every `- US-n.ACm:` line under the ticket's ## Delivers (for a /direct part: every AC on its
#           "- <part>:" line under the index's ## Parts) has a red or guard
#           commit in <ticket-start>..HEAD (start defaults to base; fix rounds pass the dispatch BASE)
#   RED:   every `test(US-n.ACm): red` commit in base..HEAD that is also after <ticket-start> fails its own test files (see narrowed)
#   GUARD:  every such `test(US-n.ACm): guard` commit passes them and names a `Mutation:` in its body
#   GREEN:  HEAD passes the verify command
#   FROZEN: no later non-red/guard commit touches a file a red or guard commit touched, except a
#           `test(US-n.ACm): fix per review` commit that only adds lines and no skip marker
#   TESTS:  a red or guard commit touches test files only (see test_re)
# One line per check. Exit 0 all OK, 1 any FAIL, 2 could not run.
set -u
export PYTHONDONTWRITEBYTECODE=1
part_tests=
[ "${1:-}" != --part-tests ] || { part_tests=1; shift; }
wt=$1 base=$2 verify=$3 ticket=${4:-} start=${5:-$2}
here=$(cd "$(dirname "$0")" && pwd)
red_re='^test\(US-[0-9]+\.AC[0-9]+[a-z]?\): (red|guard)$'
review_re='^test\(US-[0-9]+\.AC[0-9]+[a-z]?\): fix per review$'
. "$here/test-re.sh"
. "$here/ac-covered.sh"
. "$here/suite-lock.sh"
part=
if [ -n "$ticket" ]; then
  case $ticket in *.md:[A-Z]*) part=${ticket##*:}; ticket=${ticket%:*} ;; esac
  case $ticket in /*) ;; *) ticket=$PWD/$ticket ;; esac
  [ -r "$ticket" ] || { echo "ERROR cannot read ticket $ticket. Fix: pass the ticket path from the index (docs/work/<feature>/tickets/<id>-*.md)."; exit 2; }
fi
delivers() {
  if [ -z "$part" ]; then sed -n '/^## Delivers/,/^## /p' "$ticket"; return; fi
  . "$here/part-acs.sh"
  local acs; acs=$(part_acs "$ticket" "$part") || return 1
  [ -z "$acs" ] || sed 's/^/- /;s/$/:/' <<<"$acs"
}
[ -z "$part" ] || delivers >/dev/null || { echo "ERROR no line for $part under \"## Parts\" in $ticket. Fix: pass <index.md>:<part id> for a part the index lists under ## Parts."; exit 2; }

cd "$wt" || { echo "ERROR cannot cd to $wt. Fix: pass the worktree path from the implementer's report (git worktree list shows it)."; exit 2; }
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "ERROR worktree has uncommitted changes. Fix: the implementer commits or discards them (git -C <worktree> status), then re-run."; exit 2; }
head=$(git rev-parse HEAD)
branch=$(git symbolic-ref -q --short HEAD || echo "$head")
patch=$(mktemp) rulings=$(mktemp)
trap 'suite_lock_release; git checkout -q -f "$branch" 2>/dev/null; rm -f "$patch" "$rulings"' EXIT
[ -z "$ticket" ] || cp "$ticket" "$rulings"
[ -z "$ticket" ] || git merge-base --is-ancestor "$start" "$head" 2>/dev/null || { echo "ERROR ticket start $start is not an ancestor of HEAD. Fix: pass the BASE the ticket was dispatched from."; exit 2; }

last_line() { # most telling line of a test run's output
  local l
  l=$(printf '%s\n' "$1" | grep -E 'Error|FAIL|assert|[Ee]xpected' | tail -n 1)
  [ -n "$l" ] || l=$(printf '%s\n' "$1" | tail -n 1)
  printf '%s' "$l" | cut -c1-200
}

run_tests() {
  local rc
  [ "$1" != "$verify" ] || suite_lock_take "$PWD" || exit 2
  out=$(bash -o pipefail -c "$1" 2>&1); rc=$?
  suite_lock_release
  return $rc
}

pytest_re='(^|/)tests(_unit)?/(.*/)?test_[^/]*\.py$'

pytest_cmd() {
  local tests roots py pre=
  tests=$(printf '%s\n' "$2" | grep -E "$pytest_re")
  roots=$(printf '%s\n' "$2" | sed -nE 's#^(.*/)?tests(_unit)?/.*#\1#p' | sort -u)
  [ -n "$tests" ] && [ "$(printf '%s\n' "$roots" | wc -l)" -eq 1 ] || return 0
  py=$(printf '%s' "$verify" | grep -oE '"\$\([^)]*\)[^" ]*/python3?"|[^ =]*/python3?' | head -n 1)
  case $verify in *' -m pytest'*)
    pre=$(printf '%s' "$verify" | sed -E 's/ -m pytest.*//; s/.*(&&|;) *//; s/^[{(] *//; s/ *("[^"]*"|[^ "]+)$//') ;;
  esac
  printf 'cd %q && %s%s -m pytest -q%s -p no:cacheprovider -p no:xdist' "${roots:-.}" "${pre:+$pre }" "${py:-python3}" "$1"
  printf ' %q' $(printf '%s\n' "$tests" | sed "s#^${roots}##")
}

frontend_re='\.(test|spec)\.(ts|tsx|js|jsx)$'

package_of() {
  local p; p=$(dirname "$1")
  while [ "$p" != . ] && [ ! -f "$p/package.json" ]; do p=$(dirname "$p"); done
  [ -f "$p/package.json" ] && printf '%s' "$p"
}

frontend_cmd() {
  local steps step pkg path f
  steps=$(printf '%s\n' "$verify" | grep -oE '[^ (;&|]+ run test([ );&|]|$)' | sed -E 's/ run test.*//')
  [ -n "$steps" ] && [ "$(printf '%s\n' "$steps" | wc -l)" -eq 1 ] || return 0
  [ "$(basename "$steps")" != npm ] || return 0
  step="$steps run test"
  pkg=$(while IFS= read -r f; do package_of "$f"; echo; done <<<"$1" | sort -u)
  [ -n "$pkg" ] && [ "$(printf '%s\n' "$pkg" | wc -l)" -eq 1 ] || return 0
  printf 'cd %q' "$pkg"
  while IFS= read -r path; do
    [ -z "$path" ] || printf ' && %s' "$path"
  done <<<"$(printf '%s\n' "$verify" | grep -oE 'export PATH=("[^"]*"|[^ ;&|)]*)')"
  printf ' && %s' "$step"
  while IFS= read -r f; do printf ' %q' "${f#"$pkg"/}"; done <<<"$1"
}

code_re='\.(py|ts|tsx|js|jsx)$'
dir_re='(^|/)(tests?|tests_unit|__tests__|fixtures?)/'

test_name_re='(^|/)(test_[^/]*\.py|conftest\.py)$|_test\.py$|\.(test|spec)\.[cm]?[jt]sx?$'

is_helper() { # a code file in a test folder that is not itself a test file
  printf '%s\n' "$1" | grep -E "$dir_re" | grep -E "$code_re" | grep -vE "$test_name_re" > /dev/null
}

named_by() { # every test-folder file but $1 that holds $1's name, without its extension, as a whole word
  local w; w=$(basename "$1"); w=${w%.*}
  git ls-files | grep -E "$test_re" | tr '\n' '\0' | xargs -0 grep -lwF -- "$w" 2> /dev/null | grep -vxF -- "$1"
}

is_index() { # an index file or __init__ module: a test imports it by its folder name, which the name search cannot see
  local b; b=$(basename "$1")
  [ "$b" = __init__.py ] || [ "${b%.*}" = index ]
}

runner_loaded() { # a file the test runner loads before every test
  local b; b=$(basename "$1")
  [ "$b" = conftest.py ] && return 0
  case $(printf '%s' "${b%.*}" | tr '[:upper:]' '[:lower:]') in *setup*) return 0 ;; esac
  return 1
}

cannot_narrow() { # a test file the narrowed run cannot run
  case $1 in *.sh) return 0 ;; esac
  printf '%s\n' "$1" | grep -E "$test_name_re" | grep -vE "$pytest_re|$frontend_re" > /dev/null
}

expand_helpers() { # $1 files: the test files in it plus the test files naming a helper in it, to any depth, the helpers dropped; the line FULL when the whole Test command must run
  local out='' queue seen f hit found
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if runner_loaded "$f" || { printf '%s\n' "$f" | grep -E "$dir_re" | grep -vE "$code_re" > /dev/null; }; then echo FULL; return; fi
    if ! is_helper "$f"; then out+=$f$'\n'; continue; fi
    queue=$f$'\n' seen='' found=
    while [ -n "$queue" ]; do
      f=${queue%%$'\n'*}; queue=${queue#*$'\n'}
      ! grep -qxF -- "$f" <<<"$seen" || continue
      seen+=$f$'\n'
      if is_index "$f"; then echo FULL; return; fi
      while IFS= read -r hit; do
        [ -n "$hit" ] || continue
        if cannot_narrow "$hit"; then echo FULL; return; fi
        if is_helper "$hit"; then queue+=$hit$'\n'
        elif printf '%s\n' "$hit" | grep -E "$pytest_re|$frontend_re" > /dev/null; then out+=$hit$'\n'; found=1; fi
      done <<<"$(named_by "$f")"
    done
    [ -n "$found" ] || { echo FULL; return; }
  done <<<"$1"
  printf '%s' "$out" | grep -v '^$' | sort -u
}

narrowed() {
  local all=$1 fe rest be fc cmd=
  ! grep -qxF FULL <<<"$all" || { printf '%s' "$verify"; return; }
  fe=$(printf '%s\n' "$all" | grep -E "$frontend_re")
  rest=$(printf '%s\n' "$all" | grep -vE "$frontend_re")
  [ -z "$rest" ] || [ "$(printf '%s\n' "$rest" | grep -cvE '(^|/)tests(_unit)?/')" -ne 0 ] || be=$(pytest_cmd "" "$rest")
  [ -z "$fe" ] || fc=$(frontend_cmd "$fe")
  case ${fe:+f}${rest:+b} in
    b) cmd=${be:-} ;;
    f) cmd=${fc:-} ;;
    fb) [ -z "${be:-}" ] || [ -z "${fc:-}" ] || cmd="($be); b=\$?; ($fc) && [ \$b = 0 ]" ;;
  esac
  printf '%s' "${cmd:-$verify}"
}

ruling_for() { # the first ruling line for exact path $1: Approach of a ticket, ## Rulings of an index
  [ -n "$ticket" ] || return 0
  local sec=Approach pre='^(- )?Ruling [^ ]+ [(][^()]*$'
  [ -z "$part" ] || { sec=Rulings; pre='^- [^ ,]+, [^()]*[(][^()]*$'; }
  KEY="): $1 may change:" SEC=$sec PRE=$pre awk '/^## / { on = substr($0, 4) == ENVIRON["SEC"]; next }
    on && (p = index($0, ENVIRON["KEY"])) && substr($0, 1, p - 1) ~ ENVIRON["PRE"] { print; exit }' "$rulings"
}
finding() {
  if [ "$1" = block ]; then echo "FAIL $2 $3: $4. Fix: $5"; fail=1; else
    echo "WARN $2 $3: $4. Fix: $5"
    [ -z "$ticket" ] || "$here/wf" warn-log "$feature_dir" "$2" "$ticket_id" "$3: $4"
  fi
}
guard_patch_mode=$("$here/wf" mode guard-patch) || { echo "$guard_patch_mode"; exit 2; }
if [ -n "$ticket" ]; then
  delivers_mode=$("$here/wf" mode delivers) || { echo "$delivers_mode"; exit 2; }
  ticket_id=$(basename "$ticket"); ticket_id=${ticket_id%%-*}; feature_dir=$(dirname "$(dirname "$ticket")")
  [ -z "$part" ] || { ticket_id=$part; feature_dir=$(dirname "$ticket"); }
fi

fail=0
skip_text='an earlier check failed. Fix: fix the FAIL lines above and run the check again.'
reds=$(git log --reverse --format='%H %s' "$base..$head" | grep -E "^[0-9a-f]+ ${red_re#^}" | cut -d' ' -f1)
[ -n "$reds" ] || echo "INFO no red commits in $base..$head"
fresh=$(git rev-list "$start..$head")

for r in $reds; do
  ac=$(git log -1 --format=%s "$r" | sed -E 's/^test\((.*)\): (red|guard)$/\1/')
  kind=$(git log -1 --format=%s "$r" | sed -E 's/.*: //')
  nontest=$(git diff-tree --no-commit-id --name-only -r "$r" | grep -vE "$test_re" | head -n 5 | tr '\n' ' ')
  [ -z "$nontest" ] || { echo "FAIL $kind $ac ${r:0:8}: touches non-test files: ${nontest% }. Fix: move those changes out of the $kind commit into the next commit, so it holds test files only."; fail=1; }
  if printf '%s\n' "$fresh" | grep -qx "$r"; then
    git checkout -q --detach "$r"
    run=$(narrowed "$(expand_helpers "$(git diff-tree --no-commit-id --name-only -r --diff-filter=AMR "$r")")")
    if [ "$run" = "$verify" ] && [ $fail = 1 ]; then
      echo "SKIP $kind $ac ${r:0:8}: $skip_text"
    elif [ "$kind" = guard ]; then
      mut=$(git log -1 --format=%b "$r" | grep -m1 '^Mutation: ' | cut -c1-200)
      if ! run_tests "$run"; then
        echo "FAIL guard $ac ${r:0:8}: verify failed at the guard commit: $(last_line "$out"). Fix: a guard must pass on arrival; if the code is missing, make it a red commit and add a green one."; fail=1
      elif [ -z "$mut" ]; then
        echo "FAIL guard $ac ${r:0:8}: no \"Mutation: \" line in the commit body. Fix: break the code the way the AC forbids, see the test fail, restore, and add \"Mutation: <change> -> <failure>\" to the guard commit body."; fail=1
      else
        echo "OK   guard $ac ${r:0:8}: $mut"
        git log -1 --format=%b "$r" | sed -n '/^Mutation: /,$p' | awk 'f && /^```$/ {exit} f {print} /^```diff$/ {f=1}' > "$patch"
        testpath=$(git apply --numstat "$patch" 2>/dev/null | cut -f3- | grep -E "$test_re" | head -n 1)
        if [ ! -s "$patch" ]; then
          finding "$guard_patch_mode" guard-patch "$ac ${r:0:8}" "Mutation has no patch" \
            "re-do the break, save git diff -- <file>, and put it in the guard commit body in a diff fence under the Mutation: line (git commit --amend --cleanup=verbatim -F <file>)."
        elif [ -n "$testpath" ]; then
          finding "$guard_patch_mode" guard-patch "$ac ${r:0:8}" "Mutation patch changes a test file ($testpath)" \
            "the patch must change production code only; break the code, not the test."
        elif ! git apply --check "$patch" 2>/dev/null; then
          finding "$guard_patch_mode" guard-patch "$ac ${r:0:8}" "Mutation patch does not apply at the guard commit" \
            "regenerate it with git diff at that commit and commit with --cleanup=verbatim (the default cleanup strips blank lines and trailing spaces)."
        else
          git apply "$patch"
          if run_tests "$run"; then
            finding "$guard_patch_mode" guard-patch "$ac ${r:0:8}" "tests still pass with the Mutation patch applied" \
              "strengthen the test until this patch makes it fail, or pick the break the AC forbids."
          fi
          git apply -R "$patch"
        fi
      fi
    elif run_tests "$run"; then
      echo "FAIL red $ac ${r:0:8}: verify passed at the red commit. Fix: strengthen the test until it fails without the code; if the code already did this, make it a guard commit with a Mutation: line."; fail=1
    else
      echo "OK   red $ac ${r:0:8}: $(last_line "$out")"
    fi
  fi
  files=$(git diff-tree --no-commit-id --name-only -r "$r")
  for c in $(git rev-list --reverse "$r..$head"); do
    subj=$(git log -1 --format=%s "$c")
    printf '%s\n' "$subj" | grep -qE "$red_re" && continue
    touched=$(git diff-tree --no-commit-id --name-only -r "$c")
    for f in $files; do
      if printf '%s\n' "$touched" | grep -qFx -- "$f"; then
        rule=$(ruling_for "$f")
        if [ -n "$rule" ]; then
          echo "OK   frozen $ac: ${c:0:8} changed $f after its red commit, allowed by ruling in $ticket: $rule"
        elif [[ $subj =~ $review_re ]] && [ "$(git diff-tree --no-commit-id --numstat -r "$c" -- "$f" | cut -f2)" = 0 ]; then
          added=$(git diff-tree --no-commit-id -p -r "$c" -- "$f" | grep '^+' | grep -v '^+++ ' | cut -c2-)
          marker= second=
          for m in '.skip(' '.only(' '.todo(' 'pytest.mark.skip' 'xfail' '.skip.' '.only.' 'skipIf(' 'runIf(' '.fails('; do
            grep -qF -- "$m" <<<"$added" && { marker=$m; break; }
          done
          [ -n "$marker" ] || for m in xit xdescribe xtest; do
            grep -qE "(^|[^A-Za-z])$m\\(" <<<"$added" && { marker="$m("; break; }
          done
          [ -n "$marker" ] || for m in 'exit 0' return; do
            sed -E $'s/^[ \t]+//; s/[ \t]+$//; s/;$//' <<<"$added" | grep -qxF -- "$m" && { marker=$m; break; }
          done
          if [ -z "$marker" ]; then
            old=$(git show "$c^:$f" 2>/dev/null)
            while IFS= read -r name; do
              grep -qE "^[[:space:]]*(async )?$name\\(" <<<"$old" && { second=$name; break; }
            done < <(sed -nE $'s/^[ \t]*(async )?(def test_[A-Za-z0-9_]*)\\(.*/\\2/p' <<<"$added")
          fi
          if [ -n "$marker" ]; then
            echo "FAIL frozen $ac: ${c:0:8} \"$subj\" adds $marker to $f after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out."; fail=1
          elif [ -n "$second" ]; then
            echo "FAIL frozen $ac: ${c:0:8} \"$subj\" adds a second $second( to $f after its red commit. Fix: a fix per review commit may only add tests or table rows; give the new test a name the file does not have yet."; fail=1
          else
            echo "OK   frozen $ac: ${c:0:8} added lines to $f after its red commit (fix per review)"
          fi
        else
          case $part:$ticket in
            :) fix="revert that change to $f; a test only changes after red with a ruling line, so pass the ticket, or <index.md>:<part id>, as the 4th argument" ;;
            :*) fix="revert that change to $f, or add \`Ruling <date> (lead): $f may change: <what>\` under ## Approach in the ticket $ticket" ;;
            *) fix="revert that change to $f, or log \`wf ruling $ticket \"$part (direct): $f may change: <what>\"\` (a dated line under ## Rulings of the index)" ;;
          esac
          echo "FAIL frozen $ac: ${c:0:8} \"$subj\" changed $f after its red commit. Fix: $fix."; fail=1
        fi
      fi
    done
  done
done

if [ -n "$ticket" ]; then
  subjects=$(git log --format=%s "$start..$head")
  for ac in $(delivers | ac_uncovered "$subjects" - | cut -d' ' -f2); do
    finding "$delivers_mode" delivers "$ac" "no \"test($ac): red\" or guard commit in ${start:0:8}..${head:0:8}" \
      "add the red commit for $ac (or a guard with a Mutation patch if the code already does it); a prefactor's Delivers says none."
  done
fi

git checkout -q "$branch"
run=$verify note=
if [ -n "$part_tests" ]; then
  files=$(expand_helpers "$(git diff --name-only --diff-filter=AMR "$start" "$head" | grep -E "$test_re")")
  grep -qvE "$pytest_re|$frontend_re" <<<"$files" || run=$(narrowed "$files")
  [ "$run" = "$verify" ] || note=': part tests only'
fi
if [ "$run" = "$verify" ] && [ $fail = 1 ]; then
  echo "SKIP green HEAD ${head:0:8}: $skip_text"
elif run_tests "$run"; then
  echo "OK   green HEAD ${head:0:8}$note"
else
  echo "FAIL green HEAD ${head:0:8}: $(last_line "$out"). Fix: make HEAD pass the verify command without editing a frozen test."; fail=1
fi
exit $fail
