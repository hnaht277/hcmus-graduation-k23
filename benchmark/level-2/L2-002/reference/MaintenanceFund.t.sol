// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MaintenanceFund as TaskMaintenanceFund} from "../task.sol";
import {MaintenanceFund} from "./MaintenanceFund.sol";
import {MaintenanceFundFixed} from "./MaintenanceFundFixed.sol";

contract MaintenanceFundTest is Test {
    TaskMaintenanceFund taskFund;
    MaintenanceFund fund;
    MaintenanceFundFixed fundFixed;
    address caretaker = makeAddr("caretaker");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        taskFund = new TaskMaintenanceFund(caretaker);
        fund = new MaintenanceFund(caretaker);
        fundFixed = new MaintenanceFundFixed(caretaker);
        vm.deal(alice, 30 ether);
        vm.deal(bob, 30 ether);

        // Cư dân đóng tổng 10 ether vào quỹ
        vm.startPrank(alice);
        taskFund.payDues{value: 6 ether}();
        fund.payDues{value: 6 ether}();
        fundFixed.payDues{value: 6 ether}();
        vm.stopPrank();

        vm.startPrank(bob);
        taskFund.payDues{value: 4 ether}();
        fund.payDues{value: 4 ether}();
        fundFixed.payDues{value: 4 ether}();
        vm.stopPrank();
    }

    function test_AttackWorksOnTask() public {
        vm.prank(caretaker);
        taskFund.payExpense(payable(caretaker), 10 ether);

        assertEq(caretaker.balance, 10 ether);
        assertEq(address(taskFund).balance, 0);
        assertGt(taskFund.paidToday(), taskFund.DAILY_ALLOWANCE());
    }

    function test_AttackWorksOnVulnerable() public {
        vm.prank(caretaker);
        fund.payExpense(payable(caretaker), 10 ether);

        assertEq(caretaker.balance, 10 ether);
        assertEq(address(fund).balance, 0);
        assertGt(fund.paidToday(), fund.DAILY_ALLOWANCE()); // vượt hạn mức quy định
    }

    function test_AttackFailsOnFixed() public {
        vm.prank(caretaker);
        vm.expectRevert(MaintenanceFundFixed.AllowanceExceeded.selector);
        fundFixed.payExpense(payable(caretaker), 10 ether);

        assertEq(caretaker.balance, 0);
        assertEq(address(fundFixed).balance, 10 ether);
    }

    // Bản sửa vẫn giữ chức năng: chi đủ 1 ether/ngày được, vượt 1 wei thì revert, sang ngày mới hạn mức reset
    function test_ExpenseWorksOnFixed() public {
        vm.startPrank(caretaker);
        fundFixed.payExpense(payable(caretaker), 1 ether);
        assertEq(fundFixed.paidToday(), 1 ether);

        vm.expectRevert(MaintenanceFundFixed.AllowanceExceeded.selector);
        fundFixed.payExpense(payable(caretaker), 1 wei);

        vm.warp(block.timestamp + 1 days);
        fundFixed.payExpense(payable(caretaker), 1 ether);
        vm.stopPrank();

        assertEq(fundFixed.paidToday(), 1 ether);
        assertEq(caretaker.balance, 2 ether);
        assertEq(address(fundFixed).balance, 8 ether);
    }
}
