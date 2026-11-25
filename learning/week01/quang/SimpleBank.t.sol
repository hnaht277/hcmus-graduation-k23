// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

import "forge-std/Test.sol";
import "./SimpleBank_23127464.sol";

contract SimpleBankTest is Test {
    // Allow SimpleBank to send the withdrawn ETH back to this test contract.
    receive() external payable {}

    function testDepositAndWithdrawOneEther() public {
        SimpleBank bank = new SimpleBank();
        uint256 amount = 1 ether;
        vm.deal(address(this), amount);

        uint256 depositedBalance = bank.deposit{value: amount}();
        assertEq(depositedBalance, amount, "Deposit must return 1 ETH");
        assertEq(bank.getBalance(), amount, "Account must hold 1 ETH");
        assertEq(address(bank).balance, amount, "Bank must receive 1 ETH");

        uint256 balanceBeforeWithdrawal = address(this).balance;
        uint256 remainingBalance = bank.withdraw(amount);

        assertEq(
            address(this).balance - balanceBeforeWithdrawal,
            amount,
            "Must receive exactly 1 ETH back"
        );
        assertEq(remainingBalance, 0, "Withdraw must return zero");
        assertEq(bank.getBalance(), 0, "Account must be empty");
        assertEq(address(bank).balance, 0, "Bank must be empty");
    }
}
