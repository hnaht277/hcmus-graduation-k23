// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ClubVault as TaskClubVault} from "../task.sol";
import {ClubVault} from "./ClubVault.sol";
import {ClubVaultFixed} from "./ClubVaultFixed.sol";

contract ClubVaultTest is Test {
    TaskClubVault taskVault;
    ClubVault vault;
    ClubVaultFixed vaultFixed;
    address operator = makeAddr("operator");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        taskVault = new TaskClubVault(operator);
        vault = new ClubVault(operator);
        vaultFixed = new ClubVaultFixed(operator);
        vm.deal(alice, 30 ether);
        vm.deal(bob, 30 ether);

        // Thành viên gửi tổng 10 ether vào quỹ
        vm.startPrank(alice);
        taskVault.deposit{value: 6 ether}();
        vault.deposit{value: 6 ether}();
        vaultFixed.deposit{value: 6 ether}();
        vm.stopPrank();

        vm.startPrank(bob);
        taskVault.deposit{value: 4 ether}();
        vault.deposit{value: 4 ether}();
        vaultFixed.deposit{value: 4 ether}();
        vm.stopPrank();
    }

    function test_AttackWorksOnTask() public {
        vm.prank(operator);
        taskVault.disburse(payable(operator), 10 ether);

        uint256 period = block.timestamp / taskVault.PERIOD();
        assertEq(operator.balance, 10 ether);
        assertEq(address(taskVault).balance, 0);
        assertGt(taskVault.usagePerPeriod(period), taskVault.PERIOD_CAP());
    }

    function test_AttackWorksOnVulnerable() public {
        vm.prank(operator);
        vault.disburse(payable(operator), 10 ether);

        uint256 period = block.timestamp / vault.PERIOD();
        assertEq(operator.balance, 10 ether);
        assertEq(address(vault).balance, 0);
        assertGt(vault.usagePerPeriod(period), vault.PERIOD_CAP());    // vượt hạn mức quy định
    }

    function test_AttackFailsOnFixed() public {
        vm.prank(operator);
        vm.expectRevert(ClubVaultFixed.QuotaExceeded.selector);
        vaultFixed.disburse(payable(operator), 10 ether);

        assertEq(operator.balance, 0);
        assertEq(address(vaultFixed).balance, 10 ether);
    }
}
