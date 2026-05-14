// StreamWagePayroll.sol

enum Timeline {
    Hourly,
    Monthly,
    Custom,
    Trigger
}

struct Worker {
    bool exists;
    bool active;
    Timeline timeline;
    uint256 amountPerIntervalWei;
    uint256 intervalSeconds;
    uint256 accruedWei;
    uint256 totalClaimedWei;
    uint64 lastAccruedAt;
    string metadata;
}
