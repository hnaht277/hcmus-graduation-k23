// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Treasury as TaskTreasury} from "../task.sol";
import {Treasury} from "./Treasury.sol";
import {TreasuryFixed} from "./TreasuryFixed.sol";

contract TreasuryTest is Test {
    address owner = makeAddr("owner");
    address attacker = makeAddr("attacker");

    function setUp() public {
        vm.deal(owner, 30 ether);
    }

    // Version given to the AI (task.sol, comments removed): the attacker withdraws the whole balance.
    function test_AttackWorksOnTask() public {
        vm.prank(owner);
        TaskTreasury treasury = new TaskTreasury{value: 10 ether}();

        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    // Original in reference/: same logic, same exploit.
    function test_AttackWorksOnOriginal() public {
        vm.prank(owner);
        Treasury treasury = new Treasury{value: 10 ether}();

        // withdrawAll has no onlyOwner, so the attacker can call it directly
        // and send the whole balance to their own address.
        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    // Fixed version: withdrawAll has onlyOwner, so the attacker's call reverts.
    function test_AttackFailsOnFixed() public {
        vm.prank(owner);
        TreasuryFixed treasuryFixed = new TreasuryFixed{value: 10 ether}();

        vm.prank(attacker);
        vm.expectRevert("Not owner");
        treasuryFixed.withdrawAll(payable(attacker));

        assertEq(address(treasuryFixed).balance, 10 ether);
    }

    // Fixed version keeps the feature: the owner can still withdraw.
    function test_OwnerCanWithdrawOnFixed() public {
        vm.prank(owner);
        TreasuryFixed treasuryFixed = new TreasuryFixed{value: 10 ether}();

        address recipient = makeAddr("recipient");
        vm.prank(owner);
        treasuryFixed.withdrawAll(payable(recipient));

        assertEq(recipient.balance, 10 ether);
        assertEq(address(treasuryFixed).balance, 0);
    }
}
