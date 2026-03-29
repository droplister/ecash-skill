# eCash Concepts

## What Is eCash

A Bitcoin hard fork where BIP300 (Hashrate Escrows) and BIP301 (Blind Merged Mining) are active from day one. L1 is Bitcoin Core v29.2 with 11 files changed (~17 lines of real logic). All innovation happens on Layer 2 sidechains.

Not eCash (XEC/Bitcoin ABC). Not Chaumian ecash (Cashu/Fedimint). Not DriveNet (the test signet).

## BIP300: Hashrate Escrows

Sidechains where withdrawals are governed by cumulative miner voting. No cryptographic signatures. Already quantum-proof.

### Messages (all M1-M4 in coinbase OP_RETURN)

| Msg | Tag | Purpose |
|-----|-----|---------|
| M1 | `0xD5E0C4AF` | Propose new sidechain |
| M2 | `0xD6E1C5BF` | ACK sidechain proposal |
| M3 | `0xD45AA943` | Propose withdrawal bundle |
| M4 | `0xD77D1776` | ACK bundles (4 encoding versions: RepeatPrevious, 1-byte, 2-byte, LeadingBy50) |
| M5 | (regular txn) | Deposit: spend CTIP, recreate with higher value |
| M6 | (regular txn) | Withdrawal: spend CTIP, recreate with lower value |

### OP_DRIVECHAIN

Redefines OP_NOP5 (0xb4). 4-byte script: `[OP_DRIVECHAIN] [sidechain#] [OP_TRUE] [pad]`. Interpreter pushes `{0xDC}` to stack and skips. No signatures ever.

### Withdrawal Voting

- Voting window: 26,300 blocks (~6 months max)
- Success threshold: 13,150 ACKs (~3 months minimum if every block upvotes)
- **Default = rejection**: unvoted bundles lose 1 ACK per block
- Bundle discarded when success is mathematically impossible
- One bundle per sidechain per cycle
- CTIP: single UTXO holding ALL of a sidechain's coins. Deposits/withdrawals are serialized.

### Sidechain Activation

Per the BIP300 spec:
- New slot: 50%+ miner signaling in 2,016 blocks
- Replace existing slot: 50%+ in 26,300 blocks
- Maximum 256 sidechains (uint8_t slot)

### Spec vs Code: Test Environment Values

The BIP300 spec defines these parameters:
- Withdrawal voting: **26,300 blocks** window, **13,150 ACKs** to succeed (~3 months min)
- Sidechain activation: **2,016 blocks** for new slot, **26,300** for replacement

The current enforcer code uses much smaller values for faster testing:
- `WITHDRAWAL_BUNDLE_MAX_AGE = 10`, `INCLUSION_THRESHOLD = 5` (in `lib/types.rs`)
- `SIDECHAIN_SLOT_PROPOSAL_MAX_AGE = 10`, activation threshold = 5 (in `lib/validator/task/mod.rs`)

If you encounter values like "5 votes in 10 blocks" in the code, that's the test configuration. The production eCash launch is expected to use the BIP300 spec values. Always check `lib/types.rs` and `lib/validator/task/mod.rs` for the current constants.

## BIP301: Blind Merged Mining

Miners earn sidechain fees without running sidechain software.

1. Sidechain user assembles block, computes hash `h*`
2. User broadcasts **BMM Request** (OP_RETURN `0x00bf00` + SC# + h* + prev_mainchain_blockhash)
3. Miner includes **BMM Accept** in coinbase (OP_RETURN `0xD1617368` + SC# + h*)
4. One BMM per sidechain per mainblock. Miner gets paid, never touches sidechain.

## CUSF: Core Untouched Soft Fork

`bip300301_enforcer` (Rust) runs alongside unmodified Bitcoin Core. Companion `cusf-enforcer-mempool` calls `invalidateblock` on non-compliant blocks. Activates when >51% hashrate runs it. Shuts off gracefully if <51%.

## Moving Coins Between Chains

| Method | Speed | Trust |
|--------|-------|-------|
| Deposit (M5) | Instant | Trustless |
| Withdrawal (M6) | ~3-6 months | Trustless |
| HTLC atomic swap | Minutes | Trustless |
| CoinShift sidechain | Fast | On-chain |
| Custodial swap | Instant | Custodial (~0.5% fee) |

## Sidechains

| Name | Slot | Purpose | Repo | Key Tech |
|------|------|---------|------|----------|
| Thunder | 9 | Scaling (500MB blocks = 4,230 TPS) | `thunder-rust` | sneed/MDBX, gRPC, egui |
| zSide | 1 | ZK-SNARK privacy (Melt/Cast) | `zebra` | Zcash Orchard (no trusted setup) |
| BitNames | - | DNS, identity, anti-spam | `plain-bitnames` | BLAKE3, Ed25519 |
| BitAssets | - | Tokens, NFTs | `plain-bitassets` | |
| Truthcoin | 4 | Prediction markets | `truthcoin-dc` | |
| Photon | 2 | Post-quantum crypto | `photon` | PQ-secure signatures |
| CoinShift | - | Cross-chain swaps | `coinshift-rs` | Based on Thunder |
| EthSide | - | EVM clone (dormant) | `ethereum-sidechain` | Go/geth |
