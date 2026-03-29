#!/bin/bash
# check-stack.sh -- eCash stack health check
ok() { echo "  OK   $1"; }
fail() { echo "  FAIL $1"; }
warn() { echo "  WARN $1"; }
echo "eCash Stack:"
if bitcoin-cli -rpcuser=user -rpcpassword=password getblockchaininfo &>/dev/null; then
  CHAIN=$(bitcoin-cli -rpcuser=user -rpcpassword=password getblockchaininfo 2>/dev/null | grep -o '"chain":"[^"]*"' | cut -d'"' -f4)
  BLOCKS=$(bitcoin-cli -rpcuser=user -rpcpassword=password getblockcount 2>/dev/null)
  ok "L1 $CHAIN height=$BLOCKS"
else fail "L1 (8332)"; fi
if curl -s http://localhost:50051 &>/dev/null || curl -s http://localhost:8123 &>/dev/null; then
  ok "Enforcer (50051/8123)"
else fail "Enforcer (50051/8123)"; fi
curl -s http://localhost:30300 &>/dev/null && ok "Orchestrator (30300)" || warn "Orchestrator (30300)"
for sc in "Thunder:4009:6009" "zSide:4001:6001" "BitNames:4002:6002" "BitAssets:4003:6003" "Truthcoin:4004:6004" "Photon:4005:6005"; do
  IFS=: read -r n p r <<< "$sc"
  if curl -s -X POST http://localhost:$r -d '{"jsonrpc":"2.0","method":"getblockcount","id":1}' 2>/dev/null | grep -q "result"; then
    H=$(curl -s -X POST http://localhost:$r -d '{"jsonrpc":"2.0","method":"getblockcount","id":1}' 2>/dev/null | grep -o '"result":[0-9]*' | cut -d: -f2)
    ok "$n h=$H ($r)"
  else warn "$n ($r)"; fi
done
