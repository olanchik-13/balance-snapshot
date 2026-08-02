# Storage and gas notes

`BalanceSnapshot` keeps a live ledger and one balance map per snapshot.

## Storage layout

- `_balances` stores the current balance for each tracked account.
- `_holders` stores every account that has received a positive balance.
- `_holderIndex` records the one-based holder position and prevents duplicate entries.
- `_snapshotBalances` stores the balance map for each snapshot id.
- `_snapshots` stores block number, timestamp, total supply, holder count, and existence.

## Snapshot cost

The `snapshot()` loop writes one storage slot per holder. Gas therefore grows linearly with the number of holders.

Keep holder batches small. `MAX_HOLDERS` is 5000, which is a hard safety bound rather than a target.

## Practical bounds

- Prefer 500 or fewer holders for predictable snapshot cost.
- Call `setBalances` in batches when preparing the ledger.
- Read `holderCount()` before a snapshot.
- Avoid repeated snapshots unless claim windows require them.

## Claim reads

`balanceAt` and `balanceAtSnapshot` are view functions. Claim services can call them without sending a transaction.

Off-chain indexers should cache the snapshot id and block number from `SnapshotCreated`.
