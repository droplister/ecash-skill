#!/bin/bash
# grep-proto.sh -- Look up gRPC types
S="${1:?Usage: grep-proto.sh <search_term>}"
for d in "$HOME/Documents/GitHub/ecash-repos/cusf_sidechain_proto/proto" "$HOME/Documents/GitHub/ecash-repos/bip300301_enforcer/cusf_sidechain_proto/proto"; do
  [ -d "$d" ] && grep -rn --include="*.proto" -i "$S" "$d" 2>/dev/null | sed "s|$d/||g" && exit 0
done
echo "No proto files found. Clone: git clone https://github.com/LayerTwo-Labs/cusf_sidechain_proto.git"
