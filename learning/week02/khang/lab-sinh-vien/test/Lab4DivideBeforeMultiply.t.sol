// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {RewardPool} from "../src/lab4-divide-before-multiply/RewardPool.sol";
import {RewardPoolFixed} from "../src/lab4-divide-before-multiply/RewardPoolFixed.sol";

contract Lab4DivideBeforeMultiplyTest is Test {
    RewardPool pool; // contract test nay la owner cua pool
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        pool = new RewardPool();
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.prank(alice);
        pool.stake{value: 6 ether}(); // Alice gop 60%
        vm.prank(bob);
        pool.stake{value: 4 ether}(); // Bob gop 40%
    }

    function test_BugOnVulnerable() public {
        pool.distribute{value: 1 ether}(); // chia thuong 1 ether

        // Dung ra: Alice nhan 0.6 ether, Bob nhan 0.4 ether.
        // Nhung vi chia truoc nhan sau, stakes[user] / totalStaked bi lam tron
        // ve 0 (6e18/10e18 = 0 va 4e18/10e18 = 0 trong so nguyen), nen ca hai
        // deu nhan duoc 0, toan bo 1 ether bi "ket" trong contract.
        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);
    }

    function test_CorrectOnFixed() public {
        RewardPoolFixed poolFixed = new RewardPoolFixed();
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.prank(alice);
        poolFixed.stake{value: 6 ether}();
        vm.prank(bob);
        poolFixed.stake{value: 4 ether}();

        poolFixed.distribute{value: 1 ether}();

        // Nhan truoc chia sau nen giu duoc dung ty le: Alice 60%, Bob 40%.
        assertEq(poolFixed.rewards(alice), 0.6 ether);
        assertEq(poolFixed.rewards(bob), 0.4 ether);
    }
}
