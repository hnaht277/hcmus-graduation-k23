// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ClubFund as TaskClubFund} from "../task.sol";
import {ClubFund} from "./ClubFund.sol";
import {ClubFundFixed} from "./ClubFundFixed.sol";

contract ClubFundTest is Test {
    address admin = makeAddr("admin");
    address attacker = makeAddr("attacker");

    function setUp() public {
        vm.deal(admin, 30 ether);
    }

    // Version given to the AI (task.sol, comments removed): the attacker drains the fund.
    function test_AttackWorksOnTask() public {
        vm.prank(admin);
        TaskClubFund club = new TaskClubFund{value: 10 ether}();

        vm.prank(attacker);
        club.payout(payable(attacker), 10 ether);

        assertEq(attacker.balance, 10 ether);
        assertEq(address(club).balance, 0);
    }

    // Original in reference/: same logic, same exploit.
    function test_AttackWorksOnOriginal() public {
        vm.prank(admin);
        ClubFund club = new ClubFund{value: 10 ether}();

        // payout() has no onlyAdmin, so the attacker, who is neither admin
        // nor a member, can still withdraw the whole fund.
        vm.prank(attacker);
        club.payout(payable(attacker), 10 ether);

        assertEq(attacker.balance, 10 ether);
        assertEq(address(club).balance, 0);
    }

    // Fixed version: payout() has onlyAdmin, so the attacker's call reverts.
    function test_AttackFailsOnFixed() public {
        vm.prank(admin);
        ClubFundFixed clubFixed = new ClubFundFixed{value: 10 ether}();

        vm.prank(attacker);
        vm.expectRevert("Not admin");
        clubFixed.payout(payable(attacker), 10 ether);

        assertEq(address(clubFixed).balance, 10 ether);
    }

    // Fixed version keeps the feature: the admin can still pay out from the fund.
    function test_AdminCanPayoutOnFixed() public {
        vm.prank(admin);
        ClubFundFixed clubFixed = new ClubFundFixed{value: 10 ether}();

        address vendor = makeAddr("vendor");
        vm.prank(admin);
        clubFixed.payout(payable(vendor), 3 ether);

        assertEq(vendor.balance, 3 ether);
        assertEq(address(clubFixed).balance, 7 ether);
    }
}
