# Building on eCash

## Quick Start

**Easiest**: Download BitWindow from `layertwolabs.com/download`. It auto-downloads and manages Bitcoin Core, enforcer, and all sidechains. No manual setup needed.

**CLI (Linux)**:
```bash
curl -sSL https://raw.githubusercontent.com/LayerTwo-Labs/drivechain-frontends/refs/heads/master/install/install-bitwindow.sh | bash
```

**Manual**:
```bash
# 1. Bitcoin Core with drivechain config
# ~/.drivechain/bitcoin.conf
rpcuser=user
rpcpassword=password
server=1
listen=1
txindex=1
zmqpubsequence=tcp://127.0.0.1:29000
rest=1
signet=1
signetchallenge=a91484fa7c2460891fe5212cb08432e21a4207909aa987
addnode=172.105.148.135:38333

# 2. Run enforcer
bip300301_enforcer --node-rpc-addr=localhost:18443 --serve-grpc-addr=0.0.0.0:50051 --enable-wallet

# 3. Run a sidechain (connects to enforcer on port 50051)
```

**Faucet**: `node.drivechain.info/#/faucet`

## New Sidechain from Template

```bash
cargo generate https://github.com/LayerTwo-Labs/plain.git \
  --name my_sidechain --define slot_number=5 --define crate_name=my_sidechain
```

**Customize**:
1. `lib/node.rs:13` -- `THIS_SIDECHAIN = 5` (your slot)
2. `lib/types/types.rs` -- Replace `()` in `Output<()>` with your content type
3. Implement the `Verify` trait for custom consensus rules
4. Run: `cargo run --release -- --main-addr 127.0.0.1:18443`

**Key types** (from `lib/types/types.rs`):
```rust
// Sidechain UTXO content (customize this)
pub enum Content {
    Value(u64),
    Withdrawal { value: u64, main_fee: u64, main_address: bitcoin::Address },
}

// Consensus validation (implement this)
pub trait Verify {
    type Error;
    fn verify_transaction(tx: &AuthorizedTransaction) -> Result<(), Self::Error>;
    fn verify_body(body: &Body) -> Result<(), Self::Error>;
}
```

**Two-phase BMM mining** (`lib/miner.rs`):
```rust
// Phase 1: commit sidechain block hash to mainchain
miner.attempt_bmm(bribe_amount, height, header, body).await?;
// Phase 2: verify mainchain accepted it
if let Some((header, body)) = miner.confirm_bmm().await? {
    node.submit_block(header, body).await?;
}
```

## Frontend Development

```bash
git clone --recurse-submodules https://github.com/LayerTwo-Labs/drivechain-frontends.git
cd drivechain-frontends && flutter pub get && just gen
# Run BitWindow:
cd bitwindow && flutter run --dart-define BITWINDOWD_HOST=localhost --dart-define BITWINDOWD_PORT=30301
# Or a sidechain GUI:
cd thunder && flutter run
```

**Flutter patterns**: `ChangeNotifier` + `GetIt` for state. `auto_route` for navigation. `sail_ui` for shared components (`SailText`, `SailButton`, `SailCard`, etc.). Theme accent by network: orange=mainnet, blue=signet, red=regtest.

## gRPC Connection (Thunder pattern)

```rust
use tonic::transport::Channel;
let channel = Channel::from_static("http://127.0.0.1:50051").connect().await?;
let mut validator = ValidatorServiceClient::new(channel.clone());
let tip = validator.get_chain_tip(GetChainTipRequest {}).await?;
```

## JSON-RPC Connection (plain pattern)

```rust
let drivechain = bip300301::Drivechain::new(THIS_SIDECHAIN, addr, user, pass)?;
let peg_data = drivechain.get_two_way_peg_data(prev_hash, last_deposit).await?;
```

See [grpc.md](grpc.md) for the full gRPC reference. See [gotchas.md](gotchas.md) for common mistakes.
