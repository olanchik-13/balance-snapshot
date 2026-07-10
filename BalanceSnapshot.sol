// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title BalanceSnapshot
/// @notice Records token balances at a block marker for later claims.
/// @dev Self-contained, no imports. Owner maintains the live ledger.
contract BalanceSnapshot {
    struct Snapshot {
        uint256 blockNumber;
        uint256 createdAt;
        uint256 totalSupply;
        uint256 holderCount;
        bool exists;
    }

    uint256 public constant MAX_HOLDERS = 5000;

    address private _owner;
    uint256 private _activeSnapshotId;
    uint256 private _nextSnapshotId;
    uint256 private _totalSupply;
    address[] private _holders;
    mapping(address => uint256) private _balances;
    mapping(address => uint256) private _holderIndex;
    mapping(uint256 => Snapshot) private _snapshots;
    mapping(uint256 => mapping(address => uint256)) private _snapshotBalances;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event BalanceSet(address indexed account, uint256 previousBalance, uint256 newBalance);
    event SnapshotCreated(uint256 indexed snapshotId, uint256 blockNumber, uint256 totalSupply, uint256 holderCount);

    error NotOwner();
    error ZeroAddress();
    error LengthMismatch();
    error HolderLimitReached();
    error EmptySnapshot();
    error SnapshotMissing();
    error UnknownSnapshot(uint256 snapshotId);
    error IndexOutOfBounds();

    modifier onlyOwner() {
        if (msg.sender != _owner) revert NotOwner();
        _;
    }

    constructor() {
        _owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    /// @notice Returns the current owner.
    function owner() external view returns (address) {
        return _owner;
    }

    /// @notice Returns the active snapshot id, or zero when no snapshot exists.
    function activeSnapshotId() external view returns (uint256) {
        return _activeSnapshotId;
    }

    /// @notice Returns the live total supply tracked by the contract.
    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    /// @notice Returns the number of tracked holders.
    function holderCount() external view returns (uint256) {
        return _holders.length;
    }

    /// @notice Returns a holder address by zero-based index.
    function holderAt(uint256 index) external view returns (address) {
        if (index >= _holders.length) revert IndexOutOfBounds();
        return _holders[index];
    }

    /// @notice Returns the live balance for an account.
    function currentBalance(address account) external view returns (uint256) {
        return _balances[account];
    }

    /// @notice Sets one live balance. Only the owner can call this.
    function setBalance(address account, uint256 amount) external onlyOwner {
        _setBalance(account, amount);
    }

    /// @notice Sets live balances in batch. Only the owner can call this.
    function setBalances(address[] calldata accounts, uint256[] calldata amounts) external onlyOwner {
        if (accounts.length != amounts.length) revert LengthMismatch();
        for (uint256 i = 0; i < accounts.length; i++) {
            _setBalance(accounts[i], amounts[i]);
        }
    }

    /// @notice Captures all live balances at the current block and returns the snapshot id.
    function snapshot() external onlyOwner returns (uint256 snapshotId) {
        if (_holders.length == 0) revert EmptySnapshot();
        snapshotId = _nextSnapshotId + 1;
        _nextSnapshotId = snapshotId;
        _activeSnapshotId = snapshotId;
        _snapshots[snapshotId] = Snapshot({
            blockNumber: block.number,
            createdAt: block.timestamp,
            totalSupply: _totalSupply,
            holderCount: _holders.length,
            exists: true
        });
        for (uint256 i = 0; i < _holders.length; i++) {
            address account = _holders[i];
            _snapshotBalances[snapshotId][account] = _balances[account];
        }
        emit SnapshotCreated(snapshotId, block.number, _totalSupply, _holders.length);
    }

    /// @notice Returns the balance for an account at the active snapshot.
    function balanceAt(address account) external view returns (uint256) {
        if (_activeSnapshotId == 0) revert SnapshotMissing();
        return _snapshotBalances[_activeSnapshotId][account];
    }

    /// @notice Returns the balance for an account at a specific snapshot.
    function balanceAtSnapshot(uint256 snapshotId, address account) external view returns (uint256) {
        if (!_snapshots[snapshotId].exists) revert UnknownSnapshot(snapshotId);
        return _snapshotBalances[snapshotId][account];
    }

    /// @notice Returns metadata for a snapshot.
    function getSnapshot(uint256 snapshotId) external view returns (Snapshot memory) {
        if (!_snapshots[snapshotId].exists) revert UnknownSnapshot(snapshotId);
        return _snapshots[snapshotId];
    }

    /// @notice Returns the latest snapshot id and metadata.
    function latestSnapshot() external view returns (uint256, Snapshot memory) {
        if (_activeSnapshotId == 0) revert SnapshotMissing();
        return (_activeSnapshotId, _snapshots[_activeSnapshotId]);
    }

    /// @notice Transfers ownership to a new account.
    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        address previousOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Leaves the contract without an owner.
    function renounceOwnership() external onlyOwner {
        address previousOwner = _owner;
        _owner = address(0);
        emit OwnershipTransferred(previousOwner, address(0));
    }

    function _setBalance(address account, uint256 amount) private {
        if (account == address(0)) revert ZeroAddress();
        uint256 previousBalance = _balances[account];
        if (previousBalance == 0 && amount > 0 && _holderIndex[account] == 0) {
            if (_holders.length >= MAX_HOLDERS) revert HolderLimitReached();
            _holders.push(account);
            _holderIndex[account] = _holders.length;
        }
        _balances[account] = amount;
        _totalSupply = _totalSupply - previousBalance + amount;
        emit BalanceSet(account, previousBalance, amount);
    }
}
