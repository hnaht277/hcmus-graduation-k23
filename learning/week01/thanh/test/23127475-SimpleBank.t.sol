// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SimpleBank} from "../23127475-SimpleBank.sol";

interface Vm {
    function deal(address account, uint256 balance) external;
    function prank(address sender) external;
    function expectRevert(bytes calldata revertData) external;
}

contract SimpleBankTest {
    // Foundry exposes its test helpers at this address.
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    SimpleBank private bank;
    address private constant AN = address(0xA11CE);
    address private constant BINH = address(0xB0B);

    function setUp() public {
        bank = new SimpleBank();
        vm.deal(AN, 3 ether);
        vm.deal(BINH, 3 ether);
    }

    function testDepositAndWithdrawOneEther() public {
        depositAs(AN, 1 ether);
        require(balanceOf(AN) == 1 ether, "Deposit was not recorded");

        uint256 walletBalanceBefore = AN.balance;

        vm.prank(AN);
        bank.withdraw(1 ether);

        require(AN.balance == walletBalanceBefore + 1 ether, "An did not receive 1 ETH");
        require(balanceOf(AN) == 0, "Bank balance should be zero");
    }

    function testMultipleDepositsAccumulate() public {
        depositAs(AN, 1 ether);
        depositAs(AN, 0.5 ether);

        require(balanceOf(AN) == 1.5 ether, "Deposits should accumulate");
    }

    function testPartialWithdrawalLeavesOtherAccountUnchanged() public {
        depositAs(AN, 2 ether);
        depositAs(BINH, 1 ether);
        uint256 walletBalanceBefore = AN.balance;

        vm.prank(AN);
        bank.withdraw(0.5 ether);

        require(AN.balance == walletBalanceBefore + 0.5 ether, "Wrong amount received");
        require(balanceOf(AN) == 1.5 ether, "Wrong remaining balance");
        require(balanceOf(BINH) == 1 ether, "Binh's balance changed");
    }

    function testCannotWithdrawMoreThanOwnBalance() public {
        depositAs(AN, 1 ether);
        depositAs(BINH, 2 ether);

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Insufficient balance"));
        vm.prank(AN);
        bank.withdraw(2 ether);

        require(balanceOf(AN) == 1 ether, "An's balance changed");
        require(balanceOf(BINH) == 2 ether, "Binh's balance changed");
    }

    function testCannotDepositZero() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Deposit must be greater than zero"));
        depositAs(AN, 0);
    }

    function testCannotWithdrawZero() public {
        depositAs(AN, 1 ether);

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Amount must be greater than zero"));
        vm.prank(AN);
        bank.withdraw(0);
    }

    function depositAs(address account, uint256 amount) private {
        vm.prank(account);
        bank.deposit{value: amount}();
    }

    function balanceOf(address account) private returns (uint256) {
        vm.prank(account);
        return bank.getBalance();
    }
}
