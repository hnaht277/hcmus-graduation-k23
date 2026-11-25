// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IToken} from "./TokenVault.sol";

contract TokenVaultFixed {
    IToken public immutable token;
    mapping(address => uint256) public deposits;

    constructor(IToken _token) {
        token = _token;
    }

    function deposit(uint256 amount) external {
        require(
            token.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );

        deposits[msg.sender] += amount;
    }

    function withdraw(uint256 amount) external {
        require(deposits[msg.sender] >= amount, "Not enough");
        deposits[msg.sender] -= amount;
        require(token.transfer(msg.sender, amount), "Transfer failed");
    }
}