# eCash Gotchas

## Myths (from 7.5 years of Paul Sztorc correcting people)

These are wrong. Don't repeat them.

**"Miners can steal from sidechains."** They can already 51% attack L1. Drivechain theft is harder (3-month visible window, economically irrational -- kills fee revenue). Paul: "The idea that miners steal says nothing about DC. It demonstrates the sidechain designer/users failed."

**"Drivechains cause mining centralization."** Paul: "Not only wrong, but backwards." Centralization = cost to start a pool. Merged mining doesn't increase that. Drivechain may actually decrease it by lowering pool payment thresholds.

**"Liquid is a sidechain."** No. Liquid is a federated multisig controlled by known signers. Drivechain sidechains are P2P with no federation, no trusted parties. Paul: "I have a problem with federation being described as a sidechain."

**"Drivechains bring shitcoins to Bitcoin."** Sidechains create blockchains without new coins. All use the same 21M eCash. The opposite of altcoins.

**"It's like Lightning."** Paul actively rejects this comparison. Drivechains are independent blockchains, not state channels. No liquidity, no routing, no HTLCs. The only similarity is "fast in, slow out."

**"Withdrawals take 6 months."** The voting WINDOW is 6 months max. Minimum success is ~3 months (13,150 blocks). Most users will use instant withdrawal (HTLCs/CoinShift) and never wait.

**"BIP300 voting is like a multisig."** No keys, no signatures. It's cumulative PoW-weighted sequential voting where apathy = rejection. Fundamentally different mechanism.

**"BMM is unnecessary / optional."** Paul said BMM was "probably unnecessary" (Mar 2026) meaning the original *motivation* (prohibitively expensive sidechain nodes) may not apply anymore. BMM itself is NOT optional -- it's the block production mechanism. Without it, sidechains can't anchor blocks to L1.

**"The enforcer calls invalidateblock."** The enforcer validates. The companion `cusf-enforcer-mempool` does the block rejection. Both must run together.

**"BIP300 spec values = enforcer code values."** The spec says 26,300/13,150 for withdrawals and 2,016 for activation. The enforcer code currently uses `MAX_AGE = 10` / `THRESHOLD = 5` -- these are test values for faster iteration. If you see "5 votes in 10 blocks" in the code, that's the test config, not the production design. Check `lib/types.rs` for current constants.

---

### Dev Mistakes (sourced from 182K Telegram messages + code review)

#### Connection & Setup

**1. BitWindow downloads everything automatically.** You don't need to install Bitcoin Core, the enforcer, or sidechains separately. The Go `sidechain-orchestrator` (port 30300) handles it. Only install manually if you're developing.

**2. Data directory is `~/.drivechain/`, not `~/.bitcoin/`.** The patched Core uses a separate dir. If connections fail, check you're pointing to the right one.

**3. "Reset Everything" is glitched on Windows.** After network resets, manually delete the data dir if the button doesn't work. On Linux, BTCapsule recommends deleting and re-running BitWindow.

**4. Linux AppImage may fail on some distros.** GLIBCXX version mismatches. Try the direct binary from `releases.drivechain.info` instead, or build from source.

**5. `--recurse-submodules` is required for the frontends monorepo.** Without it, `vendors/` (bitassets, photon) is empty and builds fail.

#### Architecture

**6. Two Rust connection patterns -- don't mix them.** `plain` and older sidechains use `bip300301` crate (JSON-RPC to mainchain node directly). Thunder and newer sidechains use `cusf_sidechain_proto` (gRPC to enforcer on port 50051). They are NOT interchangeable.

**7. The enforcer doesn't call `invalidateblock`.** That's the companion `cusf-enforcer-mempool` crate. The enforcer validates; `cusf-enforcer-mempool` rejects. Both must run together.

**8. Sidechains use Ed25519 + BLAKE3, not secp256k1 + SHA256.** Bitcoin crypto libraries don't work on sidechain transactions. The `plain` template uses `ed25519-dalek` for signing and BLAKE3 for hashing.

**9. CTIP is a single UTXO per sidechain.** All coins on L1 live in ONE output. Deposits and withdrawals are serialized -- only one per block per sidechain.

#### Protocol

**10. Withdrawal takes ~3 months minimum, not 6.** The 26,300-block window is the maximum. If every block upvotes, success at 13,150 blocks (~91 days). Default = rejection (unvoted bundles lose ACKs).

**11. M4 RepeatPrevious (0x00) is 6 bytes total.** The ultra-compact encoding for "same votes as last block." Use this when building mining software -- it's the common case and saves coinbase space.

**12. OP_DRIVECHAIN scripts are 4 bytes, not 2.** Despite CryptAxe saying "only 2 bytes" in chat, the interpreter checks `script.size() != 4`. Always check `script.h` for current spec.

#### Development

**13. Wallet seed in `plain` template is stored in plaintext.** There's a FIXME comment in `wallet.rs`. Don't deploy to production without fixing this. The enforcer wallet uses BDK with proper encryption.

**14. Enforcer timeout on `CreateNewAddress`?** Common error: `context deadline exceeded on port 50051`. Usually means the enforcer hasn't finished syncing. Wait for `SubscribeHeaderSyncProgress` to complete.

**15. Fast payments on Thunder with 10-min blocks?** Use pre-confirmed transactions (similar concept to Lightning), or accept 0-conf for small amounts. Block time matches mainchain by design (BMM = one SC block per mainchain block).

See [building.md](building.md) for setup. See [grpc.md](grpc.md) for gRPC details. See [codebase.md](codebase.md) for repo navigation.

**16. READMEs in drivechain-frontends are stale.** Most sidechain READMEs are copy-pasted boilerplate referencing old "TestSail/EthSail/ZSail flavors." The flavor system is dead -- each sidechain is now its own app directory. The "Sail" name survives only in `sail_ui` (shared library). Don't follow README flavor instructions; use `scripts/build-app.sh {os} {app_name}` directly.
