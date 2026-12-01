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

    // Ban dua cho AI (task.sol, da bo comment): attacker rut het so du.
    function test_AttackWorksOnTask() public {
        vm.prank(owner);
        TaskTreasury treasury = new TaskTreasury{value: 10 ether}();

        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    // Ban goc co comment: cung logic, cung khai thac duoc.
    function test_AttackWorksOnOriginal() public {
        vm.prank(owner);
        Treasury treasury = new Treasury{value: 10 ether}();

        // withdrawAll khong co onlyOwner, attacker goi thang duoc,
        // rut toan bo so du ve dia chi cua chinh minh.
        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    // Ban sua: withdrawAll co onlyOwner, attacker goi bi revert.
    function test_AttackFailsOnFixed() public {
        vm.prank(owner);
        TreasuryFixed treasuryFixed = new TreasuryFixed{value: 10 ether}();

        vm.prank(attacker);
        vm.expectRevert("Not owner");
        treasuryFixed.withdrawAll(payable(attacker));

        assertEq(address(treasuryFixed).balance, 10 ether);
    }

    // Ban sua van giu chuc nang: owner rut tien binh thuong.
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
