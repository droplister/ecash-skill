#!/bin/bash
# repo-status.sh -- eCash repo status overview
REPOS_DIR="${1:-$HOME/Documents/GitHub/ecash-repos}"
[ ! -d "$REPOS_DIR" ] && echo "Not found: $REPOS_DIR" && exit 1
echo "eCash Repos:"
for repo in "$REPOS_DIR"/*/; do
  name=$(basename "$repo"); cd "$repo" 2>/dev/null || continue
  date=$(git log -1 --format='%ci' 2>/dev/null | cut -d' ' -f1)
  msg=$(git log -1 --format='%s' 2>/dev/null | head -c 50)
  rs=$(find . -name "*.rs" -not -path "*/target/*" 2>/dev/null | wc -l)
  dart=$(find . -name "*.dart" -not -path "*/.dart_tool/*" 2>/dev/null | wc -l)
  lang=""; [ "$rs" -gt 0 ] && lang="Rs:$rs "; [ "$dart" -gt 0 ] && lang="${lang}Dart:$dart "
  printf "  %-22s %s [%s] %s\n" "$name" "$date" "${lang:-?}" "$msg"
done
