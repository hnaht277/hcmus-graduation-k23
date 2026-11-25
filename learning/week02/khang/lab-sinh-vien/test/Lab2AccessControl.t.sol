// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Treasury} from "../src/lab2-access-control/Treasury.sol";
import {TreasuryFixed} from "../src/lab2-access-control/TreasuryFixed.sol";

contract Lab2AccessControlTest is Test {
    Treasury treasury;
    address owner = makeAddr("owner");
    address attacker = makeAddr("attacker");

    function setUp() public {
        // owner tao kho bac va nap 10 ether
        vm.deal(owner, 10 ether);
        vm.prank(owner);
        treasury = new Treasury{value: 10 ether}();
    }

    function test_AttackWorksOnVulnerable() public {
        // withdrawAll khong co onlyOwner, nen attacker goi thang duoc,
        // tu rut toan bo tien ve dia chi cua chinh minh.
        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    function test_AttackFailsOnFixed() public {
        vm.deal(owner, 10 ether);
        vm.prank(owner);
        TreasuryFixed treasuryFixed = new TreasuryFixed{value: 10 ether}();

        // withdrawAll da co onlyOwner, attacker goi phai revert.
        vm.prank(attacker);
        vm.expectRevert("Not owner");
        treasuryFixed.withdrawAll(payable(attacker));

        assertEq(address(treasuryFixed).balance, 10 ether);
    }
}
