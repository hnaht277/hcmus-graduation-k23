// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ClubFund} from "../src/ClubFund.sol";
import {ClubFundFixed} from "../src/ClubFundFixed.sol";

contract FinalAssignmentTest is Test {
    ClubFund club;
    address admin = makeAddr("admin");
    address attacker = makeAddr("attacker");

    function setUp() public {
        // admin tao quy va nap san 10 ether
        vm.deal(admin, 10 ether);
        vm.prank(admin);
        club = new ClubFund{value: 10 ether}();
    }

    function test_AttackWorksOnVulnerable() public {
        // payout() khong co onlyAdmin, nen attacker goi thang duoc,
        // tu rut toan bo quy ve dia chi cua chinh minh du khong phai admin
        // va khong he la thanh vien cau lac bo.
        vm.prank(attacker);
        club.payout(payable(attacker), 10 ether);

        assertEq(attacker.balance, 10 ether);
        assertEq(address(club).balance, 0);
    }

    function test_AttackFailsOnFixed() public {
        vm.deal(admin, 10 ether);
        vm.prank(admin);
        ClubFundFixed clubFixed = new ClubFundFixed{value: 10 ether}();

        // payout() da co onlyAdmin, attacker goi phai revert.
        vm.prank(attacker);
        vm.expectRevert("Not admin");
        clubFixed.payout(payable(attacker), 10 ether);

        assertEq(address(clubFixed).balance, 10 ether);
    }
}
