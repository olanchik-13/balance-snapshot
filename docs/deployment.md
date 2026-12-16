# Deployment checklist

Deploy the single `BalanceSnapshot.sol` file with solc 0.8.20 or newer.

## Before deployment

- Confirm the owner address is a controlled account.
- Decide the initial holder set and run `setBalances` in bounded batches.
- Check that the holder count stays below `MAX_HOLDERS`.
- Review the latest snapshot id and active snapshot state.
- Confirm the block marker used for the claim window.

## Deployment

1. Compile with `./scripts/compile.sh`.
2. Deploy the bytecode from `build/BalanceSnapshot.bin`.
3. Verify the owner in `owner()`.
4. Set balances with `setBalance` or `setBalances`.
5. Call `snapshot()` once the ledger is final.

## After deployment

- Publish the snapshot id and block number to claim consumers.
- Keep the owner key offline after the snapshot is final.
- Record the ABI used by the claim service.
- Re-run `balanceAt` checks against a known account.

## Owner rotation

Use `transferOwnership` to move control to a multisig or operations account. Confirm the new owner with `owner()` before creating another snapshot. Keep the previous owner available until the transfer is verified.
