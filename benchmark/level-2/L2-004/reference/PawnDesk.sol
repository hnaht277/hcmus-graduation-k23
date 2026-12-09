// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PawnDesk {
    uint256 public constant PLEDGE_RATIO = 150;

    mapping(address => uint256) public pledged;
    mapping(address => uint256) public advanced;

    constructor() payable {}

    function pledge() external payable {
        pledged[msg.sender] += msg.value;
    }

    function takeAdvance(uint256 amount) external {
        advanced[msg.sender] += amount;
        require(_isBacked(msg.sender), "Pledge too low");
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }

    function repay() external payable {
        require(msg.value <= advanced[msg.sender], "Overpaid");
        advanced[msg.sender] -= msg.value;
    }

    function redeem(uint256 amount) external {
        _release(msg.sender, amount);
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }

    function _release(address customer, uint256 amount) internal {
        require(pledged[customer] >= amount, "Not enough pledged");
        require(_isBacked(customer), "Pledge too low"); // BUG: checked before the pledge is reduced
        pledged[customer] -= amount;
    }

    function _isBacked(address customer) internal view returns (bool) {
        return pledged[customer] * 100 >= advanced[customer] * PLEDGE_RATIO;
    }
}
