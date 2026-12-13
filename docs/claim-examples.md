# Claim examples

A claim service reads a snapshot once and reuses the recorded balance.

## Active snapshot

```text
snapshotId = activeSnapshotId()
claimValue = balanceAt(account)
```

The active snapshot changes only when the owner calls `snapshot()`.

## Fixed snapshot

```text
claimValue = balanceAtSnapshot(7, account)
```

Use a fixed id when a claim window must not follow later snapshots.

## Event indexing

`SnapshotCreated` carries the snapshot id, block number, total supply, and holder count. Store those fields with the claim batch.

## Guardrails

- Check that the snapshot id exists before opening claims.
- Reject accounts with a zero recorded balance.
- Keep the block marker next to the claim total.
- Do not treat live `currentBalance` as a claim value.
