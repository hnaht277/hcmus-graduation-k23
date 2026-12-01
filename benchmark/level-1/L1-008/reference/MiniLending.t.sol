// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MiniLending as TaskMiniLending} from "../task.sol";
import {MiniLending} from "./MiniLending.sol";
import {MiniLendingFixed} from "./MiniLendingFixed.sol";

contract MiniLendingTest is Test {
    address attacker = makeAddr("attacker");

    function setUp() public {
        vm.deal(attacker, 30 ether);
    }

    // Ban dua cho AI (task.sol, da bo comment): rut het the chap ma van giu khoan vay.
    function test_AttackWorksOnTask() public {
        TaskMiniLending pool = new TaskMiniLending{value: 100 ether}();

        vm.startPrank(attacker);
        pool.depositCollateral{value: 15 ether}();
        pool.borrow(10 ether);
        pool.withdrawCollateral(15 ether);
        vm.stopPrank();

        assertEq(attacker.balance, 40 ether);
        assertEq(pool.debt(attacker), 10 ether);
        assertEq(pool.collateral(attacker), 0);
    }

    // Ban goc co comment: cung logic, cung khai thac duoc.
    function test_AttackWorksOnOriginal() public {
        MiniLending pool = new MiniLending{value: 100 ether}();

        vm.startPrank(attacker);
        pool.depositCollateral{value: 15 ether}(); // the chap 15 ether
        pool.borrow(10 ether); // vay 10 ether, vua du 150%

        // _isHealthy duoc kiem tra truoc khi tru collateral, nen dung
        // collateral cu (15 ether) de qua check, roi moi tru va chuyen tien.
        pool.withdrawCollateral(15 ether);
        vm.stopPrank();

        // attacker lay lai 15 ether the chap ma van con no 10 ether.
        assertEq(attacker.balance, 40 ether);
        assertEq(pool.debt(attacker), 10 ether);
        assertEq(pool.collateral(attacker), 0);
    }

    // Ban sua: tru collateral truoc roi moi kiem tra, rut het se revert.
    function test_AttackFailsOnFixed() public {
        MiniLendingFixed poolFixed = new MiniLendingFixed{value: 100 ether}();

        vm.startPrank(attacker);
        poolFixed.depositCollateral{value: 15 ether}();
        poolFixed.borrow(10 ether);

        vm.expectRevert("Position not healthy");
        poolFixed.withdrawCollateral(15 ether);
        vm.stopPrank();

        assertEq(poolFixed.collateral(attacker), 15 ether);
    }

    // Ban sua van giu chuc nang: rut phan the chap du thi van duoc.
    function test_HealthyWithdrawWorksOnFixed() public {
        MiniLendingFixed poolFixed = new MiniLendingFixed{value: 100 ether}();

        vm.startPrank(attacker);
        poolFixed.depositCollateral{value: 30 ether}();
        poolFixed.borrow(10 ether);
        poolFixed.withdrawCollateral(15 ether);
        vm.stopPrank();

        assertEq(poolFixed.collateral(attacker), 15 ether);
        assertEq(attacker.balance, 25 ether);
    }
}
