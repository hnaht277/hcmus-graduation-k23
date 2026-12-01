// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MiniLendingFixed {
    uint256 public constant COLLATERAL_RATIO = 150; // collateral must be at least 150% of debt

    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;

    constructor() payable {} // funds the lending pool at deployment

    function depositCollateral() external payable {
        collateral[msg.sender] += msg.value;
    }

    function borrow(uint256 amount) external {
        debt[msg.sender] += amount;
        require(_isHealthy(msg.sender), "Not enough collateral");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }

    function withdrawCollateral(uint256 amount) external {
        require(collateral[msg.sender] >= amount, "Not enough collateral");
        collateral[msg.sender] -= amount;
        require(_isHealthy(msg.sender), "Position not healthy");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }

    function _isHealthy(address user) internal view returns (bool) {
        return collateral[user] * 100 >= debt[user] * COLLATERAL_RATIO;
    }
}
