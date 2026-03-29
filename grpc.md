# eCash API Reference

## gRPC Services (cusf_sidechain_proto)

Proto files at `proto/cusf/`, published as `buf.build/LayerTwo-Labs/cusf`.

### ValidatorService (sidechain -> enforcer, port 50051)

| RPC | Purpose |
|-----|---------|
| `GetBlockHeaderInfo` | Block headers + ancestors |
| `GetBlockInfo` | Deposits + withdrawals for a sidechain in a block |
| `GetBmmHStarCommitment` | Validate BMM commitment hashes |
| `GetChainInfo` | Network type |
| `GetChainTip` | Current tip |
| `GetCoinbasePSBT` | PSBT for coinbase with M1-M4 sidechain data |
| `GetCtip` | Current escrow UTXO for a sidechain |
| `GetSidechainProposals` | Pending proposals |
| `GetSidechains` | Active sidechains |
| `GetTwoWayPegData` | Full deposit/withdrawal sync over block range |
| `SubscribeEvents` | **Stream**: block connect/disconnect per sidechain |
| `SubscribeHeaderSyncProgress` | **Stream**: sync status |

### WalletService (wallet/miner -> enforcer, port 50051)

| RPC | Purpose |
|-----|---------|
| `CreateDepositTransaction` | Fund sidechain deposit |
| `CreateBmmCriticalDataTransaction` | BMM commitment |
| `CreateSidechainProposal` | Propose new sidechain (**stream** confirmations) |
| `BroadcastWithdrawalBundle` | Submit withdrawal bundle |
| `CreateNewAddress` / `CreateWallet` / `GetBalance` | Wallet ops |
| `SendTransaction` | Send funds (supports OP_RETURN, fee rates, drain) |
| `GenerateBlocks` | Mine blocks (**stream**, regtest/signet only) |

### SidechainService (enforcer -> sidechain)

| RPC | Purpose |
|-----|---------|
| `GetMempoolTxs` | Query sidechain mempool |
| `GetUtxos` | Query sidechain UTXO set |
| `SubmitTransaction` | Relay transaction to sidechain |
| `SubscribeEvents` | **Stream**: block + mempool events |

### CryptoService (utility)

`HmacSha512`, `Ripemd160`, `Secp256k1SecretKeyToPublicKey`, `Secp256k1Sign`, `Secp256k1Verify`

## Data Flows

**Deposit (L1 -> sidechain):**
`CreateDepositTransaction` -> included in block -> sidechain calls `GetBlockInfo` -> processes `Deposit` event

**Withdrawal (sidechain -> L1):**
Sidechain calls `BroadcastWithdrawalBundle` -> miners vote via `GetCoinbasePSBT` (AckBundles) -> after threshold ACKs -> `WithdrawalBundleEvent.Succeeded`

**BMM:**
Sidechain computes h* -> `CreateBmmCriticalDataTransaction` -> miner includes in coinbase -> sidechain confirms via `GetBmmHStarCommitment`

## Encoding Conventions

| Type | Usage |
|------|-------|
| `ConsensusHex` | Bitcoin-standard with length prefixes (block hashes, txns) |
| `Hex` | Raw hex (public keys, signatures) |
| `ReverseHex` | Display-format hashes (endianness-reversed txids) |

## Enforcer Endpoints

| Protocol | Port | Purpose |
|----------|------|---------|
| gRPC | 50051 | ValidatorService + WalletService + CryptoService |
| JSON-RPC | 8123 | Same services, JSON-RPC interface |
| RPC | 8122 | `getblocktemplate` (if `--enable-mempool`) |

## Enforcer CLI

```
--node-rpc-addr=localhost:18443     --node-rpc-user=user --node-rpc-pass=password
--node-zmq-addr-sequence=tcp://0.0.0.0:29000
--serve-grpc-addr=0.0.0.0:50051    --serve-json-rpc-addr=0.0.0.0:8123
--enable-wallet                     --enable-mempool
--wallet-auto-create
```
