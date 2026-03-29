# Troubleshooting eCash

## "Nothing works" -- Start Here

```
Can't connect to anything?
├── Is Bitcoin Core running?
│   └── bitcoin-cli -rpcuser=user -rpcpassword=password getblockchaininfo
│       ├── Works → Check enforcer
│       └── "Could not connect" → bitcoind -daemon -rpcuser=user -rpcpassword=password -txindex=1
├── Is the enforcer running?
│   └── curl http://localhost:50051 (or port 8123 for JSON-RPC)
│       ├── Responds → Check sidechains
│       └── "Connection refused" → bip300301_enforcer --node-rpc-addr=localhost:18443 --serve-grpc-addr=0.0.0.0:50051
└── Are sidechains running?
    └── curl -X POST http://localhost:6009 -d '{"jsonrpc":"2.0","method":"getblockcount","id":1}'
```

Run `bash ${CLAUDE_SKILL_DIR}/scripts/check-stack.sh` to check everything at once.

## Common Errors

**"context deadline exceeded on port 50051"** -- Enforcer hasn't finished syncing. Monitor with `SubscribeHeaderSyncProgress`. Or: `--enable-wallet` flag missing.

**"invalid body: expected merkle root X, computed Y"** -- Network was reset. Delete sidechain data dir and resync: `rm -rf ~/.local/share/<sidechain_name>/`

**"Error fetching mainchain ancestors"** -- Same: stale data after network reset, or enforcer hasn't synced to that block yet.

**"No RPC config available"** -- BitWindow can't find enforcer. Check `--node-rpc-addr` matches Core (18443 regtest, 8332 mainnet, 38332 signet).

**"Could not create new address" timeout** -- Enforcer wallet not synced. Check `GetBalance` RPC -- if `has_synced: false`, wait.

**BMM not confirming** -- Is L1 producing blocks? On regtest you must mine manually. Check `bitcoin-cli getrawmempool` for the BMM Request, check coinbase for BMM Accept.

**BitWindow won't launch (Linux)** -- GLIBCXX mismatch. Try direct binary from `releases.drivechain.info` or build from source.

**"Reset Everything" broken (Windows)** -- Known bug. Delete manually: `%APPDATA%\BitWindow\` and `%APPDATA%\Drivechain\`.

**Flutter build fails** -- Need Flutter 3.41.2+ / Dart 3.11.0+. Clone with `--recurse-submodules`.

## Testing on Regtest

```bash
# Full stack
bitcoind -regtest -daemon -rpcuser=user -rpcpassword=password -txindex=1 \
  -zmqpubsequence=tcp://127.0.0.1:29000
bip300301_enforcer --node-rpc-addr=localhost:18443 --enable-wallet --enable-mempool
./my_sidechain_app --regtest --main-addr 127.0.0.1:18443

# Mine blocks
bitcoin-cli -regtest -rpcuser=user -rpcpassword=password generatetoaddress 101 \
  $(bitcoin-cli -regtest -rpcuser=user -rpcpassword=password getnewaddress)
```

## Test Suites

| Component | Run | Location |
|-----------|-----|----------|
| Enforcer | `cargo test -p integration_tests` | `bip300301_enforcer/integration_tests/` |
| Thunder | `cargo test -p integration_tests` | `thunder-rust/integration_tests/` |
| Frontends | `flutter test` | Any app dir. Mocks in `sail_ui/lib/mocks/` |

## What to Test (by component)

**New sidechain**: Verify trait rejects invalid txns, deposits appear as UTXOs, withdrawal bundles aggregate, BMM cycle completes, custom types survive bincode roundtrip.

**Enforcer**: M1-M8 parsing, connect/disconnect block state consistency, gRPC serialization.

**Frontend**: Mock RPC responses, provider state transitions, widget rendering.

## Sidechain Crypto Is Different

| | Bitcoin L1 | Sidechains (plain) |
|--|-----------|-------------------|
| Signing | secp256k1 ECDSA | Ed25519 (ed25519-dalek) |
| Hashing | SHA256d | BLAKE3 |
| Addresses | Base58Check / Bech32 | BLAKE3(pubkey)[0..20], Base58 |
| Verification | per-input | batch (rayon parallel) |

## Log Locations

| Component | Logs |
|-----------|------|
| Bitcoin Core | `~/.drivechain/debug.log` |
| Enforcer | `<data_dir>/logs/` |
| BitWindow | `~/.bitwindow/debug.log` |
| Sidechains | stdout or `~/.local/share/<name>/` |

See [gotchas.md](gotchas.md) for myths and conceptual mistakes.
