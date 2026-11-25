// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/SimpleBank.sol";

contract SimpleBankTest is Test {
    SimpleBank bank;
    address alice = makeAddr("alice");

    function setUp() public {
        bank = new SimpleBank();
        vm.deal(alice, 10 ether);
    }

    function testDepositThenWithdraw() public {
        vm.startPrank(alice);
        bank.deposit{value: 1 ether}();
        assertEq(bank.getBalance(), 1 ether);

        bank.withdraw(1 ether);
        assertEq(bank.getBalance(), 0);
        assertEq(alice.balance, 10 ether);
        vm.stopPrank();
    }

    function testWithdrawMoreThanBalanceReverts() public {
      vm.startPrank(alice);
      bank.deposit{value: 1 ether}();
      vm.expectRevert("Insufficient balance");
      bank.withdraw(2 ether);
      vm.stopPrank();
  }

  function testDepositZeroReverts() public {
      vm.prank(alice);
      vm.expectRevert("Must deposit something");
      bank.deposit{value: 0}();
  }
}