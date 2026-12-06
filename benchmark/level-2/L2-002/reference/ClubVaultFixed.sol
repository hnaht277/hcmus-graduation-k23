// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ClubVaultFixed {
    uint256 public constant PERIOD = 1 days;
    uint256 public constant PERIOD_CAP = 1 ether;

    address public admin;
    address public operator;
    mapping(address => uint256) public deposits;
    mapping(uint256 => uint256) public usagePerPeriod;

    error NotAdmin();
    error NotOperator();
    error ZeroAmount();
    error QuotaExceeded();
    error PayoutFailed();

    constructor(address initialOperator) {
        admin = msg.sender;
        operator = initialOperator;
    }

    function deposit() external payable {
        if (msg.value == 0) revert ZeroAmount();
        deposits[msg.sender] += msg.value;
    }

    function assignOperator(address newOperator) external {
        if (msg.sender != admin) revert NotAdmin();
        operator = newOperator;
    }

    function disburse(address payable recipient, uint256 amount) external {
        if (msg.sender != operator) revert NotOperator();
        _consumeQuota(amount);
        (bool sent, ) = recipient.call{value: amount}("");
        if (!sent) revert PayoutFailed();
    }

    function _consumeQuota(uint256 amount) internal {
        uint256 period = block.timestamp / PERIOD;
        // FIX: tính cả amount của lần chi hiện tại khi so với hạn mức
        if (usagePerPeriod[period] + amount > PERIOD_CAP) revert QuotaExceeded();
        usagePerPeriod[period] += amount;
    }
}
