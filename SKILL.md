---
name: ecash
description: eCash development - Bitcoin hard fork with BIP300/301 (Drivechains). Use when working on eCash, drivechain, sidechain, BIP300, BIP301, CUSF enforcer, Thunder, zSide, BitNames, BitAssets, or LayerTwo Labs code.
user-invocable: true
---

# eCash

A Bitcoin hard fork (July 2026) where BIP300/301 are active. L1 is Bitcoin Core with ~17 lines changed. All innovation happens on sidechains.

## eCash in Terms of Things You Know

eCash is new but built entirely from known parts. Orient yourself:

- **L1** = Bitcoin Core v29.2 (C++). Same RPC, same wallet, same P2P. Treat Bitcoin Core docs as eCash L1 docs.
- **Enforcer** = Rust daemon using `tonic` (gRPC) + `jsonrpsee` (JSON-RPC) + `sneed` (MDBX).
- **Sidechains** = Independent Rust binaries. `plain` template uses `heed` (LMDB), `ed25519-dalek`, `blake3`, `quinn` (QUIC).
- **Frontends** = Flutter/Dart monorepo. `ChangeNotifier` + `GetIt` + `auto_route`.
- **gRPC** = Protobuf with `tonic`/`prost`. Four services, 24 RPCs. Standard proto3 with buf.
- **Block production** = Blind Merged Mining. Auction for sidechain block-creation rights, committed in L1 coinbase.
- **Withdrawals** = Cumulative miner voting over ~3 months. Slow-motion referendum where apathy = "no."
- **CUSF** = Enforcer + `cusf-enforcer-mempool` alongside Core. Rejects non-compliant blocks via `invalidateblock`.

Everything unfamiliar about eCash is a thin layer over something familiar. When stuck, find the known equivalent.

## Approach

- **Don't touch L1.** It mirrors Core automatically. The modified C++ files are done.
- **Sidechains are the frontier.** New features, consensus rules, transaction types -- all sidechains.
- **Check Thunder first.** Most mature sidechain and best reference implementation.
- **Two Rust connection patterns.** `plain` uses `bip300301` crate (JSON-RPC to mainchain). Thunder uses `cusf_sidechain_proto` (gRPC to enforcer). Don't mix them.
- **Frontends are highest-leverage work.** `drivechain-frontends` monorepo. Use `sail_ui` components.
- **Bitcoin Core docs apply to L1.** For RPC, wallet, P2P -- consult Core documentation.

## Stack

```
[BitWindow]  (desktop, Dart/Flutter)     [RedWallet]  (mobile, TypeScript, SPV+)
        |                                     |        branch: 2025-12-03-redwallet
[sidechain-orchestrator]  Go (port 30300)     |        repo: LayerTwo-Labs/BlueWallet
        |                                     |
[bip300301_enforcer]      Rust, gRPC (port 50051)
   |              |
[Bitcoin Core]  [Sidechains]   C++ (8332/8333)  |  Rust (P2P 4000+slot, RPC 6000+slot)
```

## Resources

- [concepts.md](concepts.md) -- BIP300/301 protocol, voting, sidechains
- [codebase.md](codebase.md) -- repos, key files, architecture
- [grpc.md](grpc.md) -- gRPC services, L1 diff, data flow
- [building.md](building.md) -- quick start, sidechain template, code patterns
- [troubleshooting.md](troubleshooting.md) -- debugging, testing, regtest setup
- [gotchas.md](gotchas.md) -- myths and dev mistakes

## Scripts

```bash
bash ${CLAUDE_SKILL_DIR}/scripts/check-stack.sh          # Is everything running?
bash ${CLAUDE_SKILL_DIR}/scripts/grep-proto.sh GetCtip    # Look up gRPC types
bash ${CLAUDE_SKILL_DIR}/scripts/new-sidechain.sh name 7  # Scaffold sidechain
bash ${CLAUDE_SKILL_DIR}/scripts/test-cycle.sh            # Test deposit/withdraw
bash ${CLAUDE_SKILL_DIR}/scripts/diff-from-core.sh        # L1 changes from Core
bash ${CLAUDE_SKILL_DIR}/scripts/repo-status.sh           # Repo overview
```
