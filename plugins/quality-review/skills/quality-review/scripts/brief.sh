#!/bin/sh
# Prints what a lens agent needs for one review: the parts of findings.md
# that lenses use, then each lens file without the sections for other stages.
# Usage: brief.sh <plan|change|audit> <lens>[,<lens>...]
set -eu

stage=${1:-}
lenses=${2:-}
case "$stage" in
  plan) want="Plan stage" ;;
  change) want="Change stage" ;;
  audit) want="Audit stage" ;;
  *) echo "usage: brief.sh <plan|change|audit> <lens>[,<lens>...]" >&2; exit 2 ;;
esac
[ -n "$lenses" ] || { echo "usage: brief.sh <plan|change|audit> <lens>[,<lens>...]" >&2; exit 2; }

ref="$(cd "$(dirname "$0")/.." && pwd)/references"

# findings.md: keep the sections lenses use; the report layout and What's next
# are for the session that writes the report.
awk '
  /^## / {
    keep = ($0 ~ /^## (Stages|Kinds of finding|Fields|Not reviewed|Safety|Review depth|Noise rules)$/)
  }
  NR == 1 || keep
' "$ref/findings.md"

for lens in $(echo "$lenses" | tr ',' ' '); do
  file="$ref/lenses/$lens.md"
  [ -f "$file" ] || { echo "brief.sh: no lens named $lens" >&2; exit 1; }
  printf '\n\n'
  awk -v want="$want" '
    /^## / {
      skip = ($0 ~ /^## (Plan|Change|Audit) stage$/ && $0 != "## " want)
    }
    !skip
  ' "$file"
done
