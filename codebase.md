# eCash Codebase

All repos at `github.com/LayerTwo-Labs` unless noted.

## Who Works Where

| You Are | Primary Repo | Also Touch | Key Files |
|---------|-------------|------------|-----------|
| Sidechain builder | Fork `plain` (or `thunder-rust`) | `cusf_sidechain_proto` | `lib/types/types.rs`, `lib/node.rs` |
| Frontend/UX dev | `drivechain-frontends` | -- | `sail_ui/`, `bitwindow/lib/providers/` |
| Core protocol dev | `bip300301_enforcer` | `cusf_sidechain_proto` | `lib/messages.rs`, `lib/validator/task/mod.rs` |
| SC contributor | `thunder-rust` (or specific SC) | `drivechain-frontends/<sc>/` | SC's `lib/` + GUI's `lib/` |
| Mobile dev | `BlueWallet` | `sail_ui` (RPC patterns) | TypeScript, SPV+ |
| DevOps | `drivechain-frontends/sidechain-orchestrator` | `signet-server` | Go: binary mgmt |
| Security auditor | `bitcoin-patched` + `bip300301_enforcer` | `cusf_sidechain_proto` | C++: 11 files + Rust: validator |

## Backend <-> Frontend Pairing

Each sidechain has a Rust backend AND a Dart GUI in the frontends monorepo:

| Sidechain | Backend Repo (Rust) | Frontend (Dart) | Slot |
|-----------|-------------------|-----------------|------|
| Thunder | `thunder-rust` | `drivechain-frontends/thunder/` | 9 |
| zSide | `zebra` | `drivechain-frontends/zside/` | 1 |
| BitNames | `plain-bitnames` | `drivechain-frontends/bitnames/` | - |
| BitAssets | `plain-bitassets` | `drivechain-frontends/bitassets/` | - |
| Truthcoin | `truthcoin-dc` | `drivechain-frontends/truthcoin/` | 4 |
| Photon | `photon` | `drivechain-frontends/photon/` | 2 |
| CoinShift | `coinshift-rs` | `drivechain-frontends/coinshift/` | - |
| (EthSide) | `ethereum-sidechain` (Go, dormant) | (none) | - |

Also in the frontends monorepo but not sidechains: `bitwindow/` (L1 portal), `sail_ui/` (shared lib), `sidechain-orchestrator/` (Go), `faucet/` (Next.js).

## Sidechain Architecture Pattern

Every sidechain shares the same 9 core modules. Plain is the minimal version; Thunder expands each into subdirectories.

```
lib/
├── archive        # Block storage (height-indexed)
├── authorization  # Signature scheme (Ed25519 in plain, same in Thunder)
├── mempool        # Transaction pool + double-spend guard
├── miner          # 2-phase BMM (attempt_bmm → confirm_bmm)
├── net            # P2P networking (QUIC/quinn in plain, expanded in Thunder)
├── node           # Orchestrator: connects to mainchain, processes blocks
├── state          # UTXO set, withdrawal bundles, deposit processing
├── types          # Core types: Output<C>, Transaction<C>, Header, Verify trait
└── wallet         # HD wallet, coin selection, key derivation
```

| Aspect | Plain (template) | Thunder (mature) |
|--------|-----------------|------------------|
| Workspace | `lib` + `app` | `lib` + `app` + `cli` + `rpc-api` + `integration_tests` |
| Mainchain conn | `bip300301` crate (JSON-RPC) | `cusf_sidechain_proto` (gRPC/tonic) |
| Storage | `heed` (LMDB) | `sneed` (MDBX fork of heed) |
| Hashing | BLAKE3 | BLAKE3 |
| Signing | Ed25519 (ed25519-dalek) | Ed25519 |
| P2P | `quinn` (single file) | `quinn` (expanded: peer/, channel_pool, mailbox) |
| State | Single `state.rs` | `state/` dir: block.rs, rollback.rs, two_way_peg_data.rs |
| Extra | -- | `types/proto.rs` (gRPC types), `types/schema.rs`, `util.rs` |

### Layer 1: What `plain` gives you (the skeleton)

Every sidechain starts here. Out of the box you get: UTXO model with generic `Output<C>`, Ed25519+BLAKE3 crypto, LMDB storage, QUIC P2P, 2-phase BMM mining, HD wallet, JSON-RPC to mainchain, mempool with double-spend guard, withdrawal bundle creation, deposit processing. All 9 modules work. You can run it immediately.

### Layer 2: How every sidechain grows (common extensions)

As sidechains mature, they all make similar structural changes:
- `state.rs` -> `state/` directory (add rollback.rs, two_way_peg_data.rs)
- `net.rs` -> `net/` directory (add peer management, mailbox, channel pool)
- `node.rs` -> `node/` directory (split into mainchain_task + net_task)
- Add `rpc-api/` crate (JSON-RPC server for external clients)
- Add `cli/` crate and `integration_tests/` crate
- Upgrade `heed` (LMDB) to `sneed` (MDBX) for better performance
- Upgrade `bip300301` (JSON-RPC) to `cusf_sidechain_proto` (gRPC) for the enforcer connection

Thunder shows the end state of all these common extensions.

### Layer 3: Where each sidechain diverges (purpose-specific)

The divergence happens almost entirely in two places: the **`Content` enum** (what data lives in UTXOs) and the **`Verify` trait** (what rules govern transactions). Everything else stays structurally the same.

| Sidechain | Content Divergence | Verify Divergence |
|-----------|-------------------|-------------------|
| Thunder | Standard value + withdrawal (no custom content) | Large block validation, fraud proofs, accumulator (rustreexo) |
| zSide | Replaces crypto entirely with Zcash Orchard ZK-SNARKs | Melt/Cast shielding rules, nullifier tracking |
| BitNames | Name registrations, DNS records, social keys | Hash-reveal for front-running prevention, name uniqueness |
| BitAssets | Token definitions, NFT metadata | Token supply rules, issuance authority |
| Truthcoin | VoteCoins, prediction market positions, oracle data | Market creation rules, voting mechanics, oracle resolution |
| Photon | Standard value (same as plain) | Post-quantum signature verification replaces Ed25519 |
| CoinShift | Swap orders, liquidity pool shares | AMM pricing rules, atomic swap validation |

**The insight**: fork `plain` for the skeleton (Layer 1). Study Thunder for how to grow the structure (Layer 2). Then customize `Content` + `Verify` for your sidechain's unique purpose (Layer 3).

## Enforcer (`bip300301_enforcer`)

The critical middleware. v0.3.4, Rust.

```
lib/
├── messages.rs              # M1-M8 parsing (tags, structs)
├── types.rs                 # Sidechain, Ctip, M6id, BmmCommitment
├── cli.rs                   # Config + all CLI args
├── validator/
│   ├── task/mod.rs          # connect_block(), disconnect_block() -- the core logic
│   ├── dbs/mod.rs           # MDBX database schema
│   └── cusf_enforcer.rs     # CusfEnforcer trait
├── wallet/
│   ├── cusf_block_producer.rs  # Block template creation
│   └── mine.rs              # Signet mining
└── server/
    ├── validator/grpc.rs    # ValidatorService (tonic)
    └── wallet/grpc.rs       # WalletService (tonic)
```

Key deps: `tonic`, `jsonrpsee`, `sneed` (MDBX), `bdk_wallet`, `bitcoin` 0.32.6

## Sidechain Template (`plain`)

Fork this to build new sidechains. Uses `cargo-generate`.

```
lib/
├── node.rs          # THIS_SIDECHAIN const, submit_block()
├── state.rs         # UTXO set (heed/LMDB), withdrawal bundles, deposits
├── miner.rs         # 2-phase BMM (attempt_bmm → confirm_bmm)
├── types/types.rs   # Output<C>, Transaction<C>, Verify trait
├── authorization.rs # Ed25519 signing, batch verification
├── wallet.rs        # HD wallet (BIP32, Ed25519, BLAKE3 addresses)
├── net.rs           # QUIC P2P (quinn)
└── mempool.rs       # Txn pool
```

Crypto: Ed25519 + BLAKE3 (NOT secp256k1 + SHA256 like Bitcoin). Connects to mainchain via `bip300301` crate (JSON-RPC). Storage: LMDB via `heed`.

## Frontends (`drivechain-frontends`)

Flutter 3.41.2 / Dart 3.11.0+. 9 desktop apps + 1 Go backend.

```
├── sail_ui/              # SHARED: 15 RPC clients, 100+ widgets, theme, settings
├── bitwindow/            # Main L1 portal (wallet, sidechains, explorer, console)
│   └── lib/providers/    # 20+ ChangeNotifier state managers
├── thunder/zside/bitnames/bitassets/photon/truthcoin/coinshift/  # SC GUIs
├── sidechain-orchestrator/  # Go daemon: binary lifecycle (port 30300)
└── faucet/               # Web (Next.js, NOT Flutter)
```

Patterns: `ChangeNotifier` + `GetIt` DI. `auto_route` navigation. Theme: dark default, accent by network. Build: `just gen` then `flutter run`.

## L1 (`bitcoin-patched`)

Bitcoin Core v29.2 with 11 files changed. Only 3 have real logic:

| File | What |
|------|------|
| `script/script.h` | `OP_DRIVECHAIN = 0xb4` (redefines OP_NOP5) |
| `script/interpreter.cpp` | Pushes `{0xDC}`, skips 4 bytes. No signatures. |
| `common/args.cpp` | Data dir: `~/.drivechain` |

The other 8 files all just add `case TxoutType::DRIVECHAIN: return false/break`. Tells Core to ignore these outputs -- they're spent by hashrate escrow, not keys.

## Networks

| Network | Address | Purpose |
|---------|---------|---------|
| SigNet | 172.105.148.135:38333 | Test (standard Core signet) |
| ForkNet | 157.180.8.224:8333 | Test (patched variant) |
| Explorer | node.drivechain.info | Faucet + multi-chain explorer |
