// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Treasury} from "./Treasury.sol";
import {TreasuryFixed} from "./TreasuryFixed.sol";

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
        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    function test_AttackFailsOnFixed() public {
        vm.deal(owner, 10 ether);
        vm.prank(owner);
        TreasuryFixed fixedTreasury = new TreasuryFixed{value: 10 ether}();

        vm.expectRevert(bytes("Not owner"));
        vm.prank(attacker);
        fixedTreasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, 0);
        assertEq(address(fixedTreasury).balance, 10 ether);
    }
}
