// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MiniLending} from "../src/lab5-check-order/MiniLending.sol";
import {MiniLendingFixed} from "../src/lab5-check-order/MiniLendingFixed.sol";

contract Lab5CheckOrderTest is Test {
    MiniLending pool;
    address attacker = makeAddr("attacker");

    function setUp() public {
        pool = new MiniLending{value: 100 ether}(); // quy co san 100 ether de cho vay
        vm.deal(attacker, 15 ether);
    }

    function test_AttackWorksOnVulnerable() public {
        vm.startPrank(attacker);

        pool.depositCollateral{value: 15 ether}();
        pool.borrow(10 ether);
        pool.withdrawCollateral(15 ether);

        vm.stopPrank();

        assertEq(attacker.balance, 25 ether);
        assertEq(pool.collateral(attacker), 0);
        assertEq(pool.debt(attacker), 10 ether);
        assertEq(address(pool).balance, 90 ether);
    }

    // Buoc 2: tao src/lab5-check-order/MiniLendingFixed.sol da sua loi,
    // roi viet test_AttackFailsOnFixed().

    function test_AttackFailsOnFixed() public {
        MiniLendingFixed fixedPool = new MiniLendingFixed{value: 100 ether}();

        vm.startPrank(attacker);

        fixedPool.depositCollateral{value: 15 ether}();
        fixedPool.borrow(10 ether);

        vm.expectRevert(bytes("Position not healthy"));
        fixedPool.withdrawCollateral(15 ether);

        vm.stopPrank();

        assertEq(attacker.balance, 10 ether);
        assertEq(fixedPool.collateral(attacker), 15 ether);
        assertEq(fixedPool.debt(attacker), 10 ether);
        assertEq(address(fixedPool).balance, 105 ether);
    }
}
