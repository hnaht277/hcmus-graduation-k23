// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MiniLendingFixed {
    uint256 public constant COLLATERAL_RATIO = 150; // the chap toi thieu 150% khoan vay

    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;

    constructor() payable {} // nap san tien cho quy cho vay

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
