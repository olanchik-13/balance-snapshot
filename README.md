# balance-snapshot

Capture token balances at a block marker, then query the recorded balance later with `balanceAt`.

## Quick start

Compile with a local solc 0.8.20+ binary:

```sh
./scripts/compile.sh
```

Sample output:

```text
compiled BalanceSnapshot.sol
abi -> build/BalanceSnapshot.abi
bin -> build/BalanceSnapshot.bin
```

## How it works

The owner maintains the live ledger with `setBalance` or `setBalances`. Calling `snapshot()` records the current block number, timestamp, total supply, and each tracked holder balance.

Snapshots are append-only. `balanceAt(account)` reads the active snapshot, while `balanceAtSnapshot(id, account)` reads a specific historical snapshot.

## Contract API

| Function | Purpose |
| --- | --- |
| `setBalance(address,uint256)` | Set one live balance as owner |
| `setBalances(address[],uint256[])` | Set live balances in batch |
| `snapshot()` | Record balances at the current block |
| `balanceAt(address)` | Read an account from the active snapshot |
| `balanceAtSnapshot(uint256,address)` | Read an account from a chosen snapshot |
| `latestSnapshot()` | Return the active snapshot id and metadata |

## Example flow

```text
setBalances([alice, bob], [1000, 250])
snapshot() -> 1
balanceAt(alice) -> 1000
setBalance(alice, 400)
balanceAt(alice) -> 1000
balanceAtSnapshot(1, alice) -> 1000
```

The live balance changes after the snapshot, but the recorded claim value stays fixed.

## Build and test

```sh
git clone https://github.com/olanchik-13/balance-snapshot.git
cd balance-snapshot
./scripts/compile.sh
```

The compile script expects `solc` on `PATH`. It writes ABI and bytecode into `build/`.

## Deployment

Deploy `BalanceSnapshot.sol` with any solc 0.8.20+ toolchain. The deploying account becomes the owner and can set balances or create snapshots.

See `docs/deployment.md` for a short checklist and `docs/storage-gas.md` for storage notes.

## Limitations

The snapshot loop is bounded by `MAX_HOLDERS` and costs gas per holder. The contract does not transfer tokens or verify external balances; it records the ledger supplied by the owner.

## License

MIT
