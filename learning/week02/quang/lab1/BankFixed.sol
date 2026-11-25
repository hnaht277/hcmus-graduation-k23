// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BankFixed {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "No balance");

        balances[msg.sender] = 0; // số dư không đủ thì không cho rút tiền nữa, tránh bị tấn công reentrancy

        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
