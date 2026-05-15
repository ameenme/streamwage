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

receive() external payable {
    emit TreasuryFunded(msg.sender, msg.value);
}

function fundTreasury() external payable onlyOperator {
    if (msg.value == 0) revert InvalidAmount();
    emit TreasuryFunded(msg.sender, msg.value);
}
function _resolveInterval(
    Timeline timeline,
    uint256 customIntervalSeconds
) internal pure returns (uint256) {
    if (timeline == Timeline.Hourly) return 1 hours;
    if (timeline == Timeline.Monthly) return 30 days;
    if (timeline == Timeline.Custom) {
        if (customIntervalSeconds == 0) revert InvalidConfiguration();
        return customIntervalSeconds;
    }
    if (timeline == Timeline.Trigger) return 0;
    revert InvalidConfiguration();
}

function grantTriggerPayment(
    address workerAddr,
    uint256 amountWei
) external onlyOperator {
    if (amountWei == 0) revert InvalidAmount();
    Worker storage worker = workers[workerAddr];
    if (!worker.exists) revert InvalidWorker();
    if (worker.timeline != Timeline.Trigger) revert InvalidConfiguration();
    worker.accruedWei += amountWei;
    emit TriggerPaymentGranted(workerAddr, amountWei);
}
