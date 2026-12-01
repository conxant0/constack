#!/usr/bin/env bash
# lint-skill-paths.sh [repo]: each ~/.claude/skills/<x>/<path> or ${CLAUDE_SKILL_DIR}/../<x>/<path> a file names must be
# skills/<x>/<path> in the repo, and skills/<x> must hold a SKILL.md: skillshare installs only folders that hold one.
# Skips docs/ and DECISIONS.md (history). Exit 1 on any miss, one line each with its Fix.
set -u
root=${1:-$(cd "$(dirname "$0")/.." && pwd)}
cd "$root" || exit 2
list() {
  if [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ]; then
    git ls-files | grep -vE '^docs/|(^|/)(DECISIONS\.md|lint-skill-paths-test\.sh)$'
  else
    find . -path ./.git -prune -o -path ./docs -prune -o -type f ! -name DECISIONS.md ! -name lint-skill-paths-test.sh -print | sed 's|^\./||'
  fi
}
list | LC_ALL=C sort | perl -e '
  my $bad = 0;
  while (my $f = <STDIN>) {
    chomp $f; open(my $h, "<", $f) or next;
    while (my $l = <$h>) {
      while ($l =~ m{((?:~|\$HOME|\$\{HOME\})/\.claude/skills/|\$\{CLAUDE_SKILL_DIR\}/\.\./)([A-Za-z0-9_.-]+)((?:/[A-Za-z0-9_.-]+)*/?)}g) {
        my ($pre, $x, $rest) = ($1, $2, $3); $rest =~ s/\.+$//; my $ref = "$pre$x$rest";
        if (!-f "skills/$x/SKILL.md") {
          print "$f:$.: $ref: $x has no SKILL.md, so skillshare will not install it. Fix: move the file into a skill folder that has a SKILL.md (shared scripts go in direct/) and point this line there.\n"; $bad = 1;
        } elsif (!-e "skills/$x$rest") {
          print "$f:$.: $ref: no such file in the repo. Fix: point this line at a file that exists, or add the file.\n"; $bad = 1;
        }
      }
    }
    close $h;
  }
  exit $bad;'
