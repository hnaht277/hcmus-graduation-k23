// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Treasury} from "../src/lab2-access-control/Treasury.sol";
import {TreasuryFixed} from "../src/lab2-access-control/TreasuryFixed.sol";

contract Lab2AccessControlTest is Test {
    Treasury treasury;
    TreasuryFixed treasuryFixed;
    address owner = makeAddr("owner");
    address attacker = makeAddr("attacker");

    function setUp() public {
        // owner tao kho bac va nap 10 ether
        vm.deal(owner, 20 ether);
        
        vm.startPrank(owner);
        treasury = new Treasury{value: 10 ether}();
        treasuryFixed = new TreasuryFixed{value: 10 ether}();
        vm.stopPrank();
    }

    function test_AttackWorksOnVulnerable() public {
        // TODO: dong vai attacker (goi y: vm.prank) va lay tien trong kho bac
        vm.prank(attacker);
        treasury.withdrawAll(payable(attacker));
        
        // TODO: kiem tra attacker nhan duoc 10 ether
        assertEq(address(attacker).balance, 10 ether);
        assertEq(address(treasury).balance, 0);
    }

    // TODO: viet test_AttackFailsOnFixed() (goi y: vm.expectRevert).
    function test_AttackFailsOnFixed() public{
        vm.expectRevert(bytes("Not owner"));
        vm.prank(attacker);
        treasuryFixed.withdrawAll(payable(attacker));

        assertEq(address(attacker).balance, 0 ether); 
        assertEq(address(treasuryFixed).balance, 10 ether);
    }
}
