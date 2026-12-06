// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract RewardPoolFixed {
    uint256 private constant SCALE = 1e27;
    address public owner;
    address[] public stakers;
    mapping(address => uint256) public stakes;
    uint256 public totalStaked;
    uint256 public rewardPerShare;
    mapping(address => uint256) public rewardDebt;
    mapping(address => uint256) private accruedScaled;

    constructor() {
        owner = msg.sender;
    }

    function stake() external payable {
        require(msg.value > 0, "Zero stake");
        _settle(msg.sender);
        if (stakes[msg.sender] == 0) stakers.push(msg.sender);
        stakes[msg.sender] += msg.value;
        totalStaked += msg.value;
        rewardDebt[msg.sender] = stakes[msg.sender] * rewardPerShare;
    }

    function distribute() external payable {
        require(msg.sender == owner, "Not owner");
        require(totalStaked > 0, "No stakers");
        rewardPerShare += msg.value * SCALE / totalStaked;
    }

    function rewards(address user) external view returns (uint256) {
        return (accruedScaled[user] + stakes[user] * rewardPerShare - rewardDebt[user]) / SCALE;
    }

    function claimReward() external {
        _settle(msg.sender);
        uint256 amount = accruedScaled[msg.sender] / SCALE;
        // Preserve fractional wei across claims and top-ups.
        accruedScaled[msg.sender] %= SCALE;
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }

    function _settle(address user) internal {
        uint256 accumulated = stakes[user] * rewardPerShare;
        accruedScaled[user] += accumulated - rewardDebt[user];
        rewardDebt[user] = accumulated;
    }
}
