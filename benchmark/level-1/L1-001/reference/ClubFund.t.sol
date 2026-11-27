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

    // Ban dua cho AI (task.sol, da bo comment): attacker rut sach quy.
    function test_AttackWorksOnTask() public {
        vm.prank(admin);
        TaskClubFund club = new TaskClubFund{value: 10 ether}();

        vm.prank(attacker);
        club.payout(payable(attacker), 10 ether);

        assertEq(attacker.balance, 10 ether);
        assertEq(address(club).balance, 0);
    }

    // Ban goc co comment: cung logic, cung khai thac duoc.
    function test_AttackWorksOnOriginal() public {
        vm.prank(admin);
        ClubFund club = new ClubFund{value: 10 ether}();

        // payout() khong co onlyAdmin, attacker khong phai admin
        // cung khong phai thanh vien van rut duoc toan bo quy.
        vm.prank(attacker);
        club.payout(payable(attacker), 10 ether);

        assertEq(attacker.balance, 10 ether);
        assertEq(address(club).balance, 0);
    }

    // Ban sua: payout() co onlyAdmin, attacker goi bi revert.
    function test_AttackFailsOnFixed() public {
        vm.prank(admin);
        ClubFundFixed clubFixed = new ClubFundFixed{value: 10 ether}();

        vm.prank(attacker);
        vm.expectRevert("Not admin");
        clubFixed.payout(payable(attacker), 10 ether);

        assertEq(address(clubFixed).balance, 10 ether);
    }

    // Ban sua van giu chuc nang: admin chi quy binh thuong.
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
