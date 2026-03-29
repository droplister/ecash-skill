#!/bin/bash
# test-cycle.sh -- Test deposit on regtest
# Usage: bash test-cycle.sh [slot] [sc_address] [amount_sats] [sc_rpc_port]
SLOT="${1:-}"; SC_ADDR="${2:-}"; AMOUNT="${3:-100000}"; SC_RPC="${4:-6000}"
L1="-rpcuser=user -rpcpassword=password"
echo "Deposit Test (regtest):"
BLOCKS=$(bitcoin-cli $L1 -regtest getblockcount 2>/dev/null)
[ -z "$BLOCKS" ] && echo "  FAIL: L1 not running" && exit 1
echo "  L1: height=$BLOCKS"
BAL=$(bitcoin-cli $L1 -regtest getbalance 2>/dev/null)
if [ "$(echo "$BAL < 1" | bc 2>/dev/null)" = "1" ] || [ -z "$BAL" ]; then
  A=$(bitcoin-cli $L1 -regtest getnewaddress 2>/dev/null)
  bitcoin-cli $L1 -regtest generatetoaddress 101 "$A" &>/dev/null
  BAL=$(bitcoin-cli $L1 -regtest getbalance 2>/dev/null)
fi
echo "  L1 balance: $BAL"
SC_H=$(curl -s -X POST http://localhost:$SC_RPC -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","method":"getblockcount","id":1}' 2>/dev/null | grep -o '"result":[0-9]*' | cut -d: -f2)
[ -n "$SC_H" ] && echo "  SC: height=$SC_H (rpc:$SC_RPC)" || echo "  SC: not responding ($SC_RPC)"
[ -z "$SLOT" ] || [ -z "$SC_ADDR" ] && echo "  Run: bash test-cycle.sh <slot> <address> [amount] [rpc_port]" && exit 0
echo "  Depositing ${AMOUNT}sat to slot=$SLOT addr=$SC_ADDR..."
if command -v grpcurl &>/dev/null; then
  grpcurl -plaintext -d "{\"sidechain_id\":$SLOT,\"address\":\"$SC_ADDR\",\"value_sats\":$AMOUNT,\"fee_sats\":1000}" localhost:50051 cusf.mainchain.v1.WalletService/CreateDepositTransaction 2>&1
else
  curl -s -X POST http://localhost:8123 -H "Content-Type: application/json" -d "{\"jsonrpc\":\"2.0\",\"method\":\"create_deposit_transaction\",\"params\":{\"sidechain_id\":$SLOT,\"address\":\"$SC_ADDR\",\"value_sats\":$AMOUNT,\"fee_sats\":1000},\"id\":1}" 2>&1
fi
A=$(bitcoin-cli $L1 -regtest getnewaddress 2>/dev/null)
bitcoin-cli $L1 -regtest generatetoaddress 6 "$A" &>/dev/null
echo "  Mined 6 blocks. Check SC wallet for ${AMOUNT}sat deposit."
