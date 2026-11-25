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
        uint256 balanceBefore = attacker.balance;

        assertEq(treasury.owner(), owner);
        assertTrue(attacker != owner);
        assertEq(address(treasury).balance, 10 ether);

        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));

        assertEq(attacker.balance, balanceBefore + 10 ether);
        assertEq(address(treasury).balance, 0);
        assertEq(treasury.owner(), owner);
    }

    // Buoc 2: tao src/lab2-access-control/TreasuryFixed.sol da sua loi,
    // roi viet test_AttackFailsOnFixed() (goi y: vm.expectRevert).

    function test_AttackFailsOnFixed() public {
        vm.deal(owner, 10 ether);

        vm.prank(owner);
        TreasuryFixed fixedTreasury =
            new TreasuryFixed{value: 10 ether}();

        uint256 balanceBefore = attacker.balance;

        vm.expectRevert(bytes("Not owner"));
        vm.prank(attacker);
        fixedTreasury.withdrawAll(payable(attacker));

        assertEq(address(fixedTreasury).balance, 10 ether);
        assertEq(attacker.balance, balanceBefore);
        assertEq(fixedTreasury.owner(), owner);
    }
}

