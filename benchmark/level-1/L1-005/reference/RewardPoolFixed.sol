// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract RewardPoolFixed {
    error StakerLimitReached();

    uint256 public constant MAX_STAKERS = 100;
    address public owner;
    address[] public stakers;
    mapping(address => uint256) public stakes;
    mapping(address => uint256) public rewards;
    uint256 public totalStaked;

    constructor() {
        owner = msg.sender;
    }

    function stake() external payable {
        require(msg.value > 0, "Zero stake");
        if (stakes[msg.sender] == 0) {
            if (stakers.length >= MAX_STAKERS) revert StakerLimitReached();
            stakers.push(msg.sender);
        }
        stakes[msg.sender] += msg.value;
        totalStaked += msg.value;
    }

    function distribute() external payable {
        require(msg.sender == owner, "Not owner");
        for (uint256 i = 0; i < stakers.length; i++) {
            address user = stakers[i];
            rewards[user] += stakes[user] * msg.value / totalStaked;
        }
    }

    function claimReward() external {
        uint256 amount = rewards[msg.sender];
        rewards[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
