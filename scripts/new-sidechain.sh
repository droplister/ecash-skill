#!/bin/bash
# new-sidechain.sh -- Scaffold new sidechain
# Usage: bash new-sidechain.sh <name> <slot_number>
NAME="${1:?Usage: new-sidechain.sh <name> <slot>}"
SLOT="${2:?Usage: new-sidechain.sh <name> <slot>}"
! [[ "$SLOT" =~ ^[0-9]+$ ]] || [ "$SLOT" -gt 255 ] && echo "Slot must be 0-255" && exit 1
command -v cargo-generate &>/dev/null || cargo generate --help &>/dev/null 2>&1 || cargo install cargo-generate
cargo generate https://github.com/LayerTwo-Labs/plain.git --name "$NAME" --define "crate_name=$NAME" --define "slot_number=$SLOT" --define "authors=$(git config user.name 2>/dev/null || echo Dev)"
echo "Created $NAME (slot $SLOT, ports P2P:$((4000+SLOT)) RPC:$((6000+SLOT)))"
echo "Edit: lib/types/types.rs (Content enum + Verify trait), lib/node.rs (slot)"
echo "Run:  cd $NAME && cargo run --release -- --main-addr 127.0.0.1:18443"
