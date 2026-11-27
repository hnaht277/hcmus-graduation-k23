// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IToken} from "./TokenVault.sol";
import {TokenVaultFixed} from "./TokenVaultFixed.sol";

contract DepositTokenStub is IToken {
    bool private immutable transferSucceeds;

    constructor(bool succeeds) {
        transferSucceeds = succeeds;
    }

    function transfer(address, uint256) external pure returns (bool) {
        revert("Unexpected withdrawal");
    }

    function transferFrom(address, address, uint256) external view returns (bool) {
        return transferSucceeds;
    }
}

contract TokenVaultTest {
    function testFixedCreditsSuccessfulDeposit() public {
        TokenVaultFixed vault = new TokenVaultFixed(new DepositTokenStub(true));

        vault.deposit(10);

        require(vault.deposits(address(this)) == 10, "Deposit not credited");
    }

    function testFixedRejectsFailedDepositWithoutCreditingBalance() public {
        TokenVaultFixed vault = new TokenVaultFixed(new DepositTokenStub(false));

        try vault.deposit(10) {
            revert("Deposit accepted a failed transfer");
        } catch Error(string memory reason) {
            require(
                keccak256(bytes(reason)) == keccak256(bytes("Deposit transfer failed")),
                "Unexpected revert"
            );
        }
        require(vault.deposits(address(this)) == 0, "Failed deposit credited");
    }
}
