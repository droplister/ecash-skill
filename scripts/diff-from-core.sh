#!/bin/bash
# diff-from-core.sh -- Show eCash L1 changes from Bitcoin Core
REPO="${1:-$HOME/Documents/GitHub/ecash-repos/bitcoin-patched}"
[ ! -d "$REPO/src" ] && echo "Not found: $REPO" && exit 1
echo "eCash L1 diff (Bitcoin Core v29.2):"
find "$REPO/src" -name "*.cpp" -o -name "*.h" | xargs grep -l "drivechain\|OP_DRIVECHAIN\|DRIVECHAIN\|IsDrivechain" 2>/dev/null | while read f; do
  rel=$(echo "$f" | sed "s|$REPO/||"); lines=$(grep -c "drivechain\|OP_DRIVECHAIN\|DRIVECHAIN\|IsDrivechain" "$f")
  echo "  $rel ($lines lines)"
done
T=$(find "$REPO/src" -name "*.cpp" -o -name "*.h" | xargs grep -l "drivechain\|OP_DRIVECHAIN\|DRIVECHAIN" 2>/dev/null | wc -l)
A=$(find "$REPO/src" -name "*.cpp" -o -name "*.h" | wc -l)
echo "$T/$A files modified"
