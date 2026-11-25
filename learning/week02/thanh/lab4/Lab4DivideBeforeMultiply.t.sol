// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {RewardPool} from "./RewardPool.sol";
import {RewardPoolFixed} from "./RewardPoolFixed.sol";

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

        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);
        assertEq(address(pool).balance, 11 ether);
    }

    function test_CorrectOnFixed() public {
        RewardPoolFixed fixedPool = new RewardPoolFixed();
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.prank(alice);
        fixedPool.stake{value: 6 ether}();
        vm.prank(bob);
        fixedPool.stake{value: 4 ether}();

        fixedPool.distribute{value: 1 ether}();
        assertEq(fixedPool.rewards(alice), 0.6 ether);
        assertEq(fixedPool.rewards(bob), 0.4 ether);

        vm.prank(alice);
        fixedPool.claimReward();
        vm.prank(bob);
        fixedPool.claimReward();

        assertEq(alice.balance, 0.6 ether);
        assertEq(bob.balance, 0.4 ether);
        assertEq(address(fixedPool).balance, 10 ether);
    }
}
