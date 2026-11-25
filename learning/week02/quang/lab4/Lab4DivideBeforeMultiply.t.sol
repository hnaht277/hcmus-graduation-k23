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
        vm.deal(address(this), 1 ether);

        pool.distribute{value: 1 ether}();

        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);

        assertEq(address(pool).balance, 11 ether);
    }

    // Buoc 2: tao src/lab4-divide-before-multiply/RewardPoolFixed.sol da sua loi,
    // roi viet test_CorrectOnFixed(): Alice nhan 0.6 ether, Bob nhan 0.4 ether.

    function test_CorrectOnFixed() public {
        RewardPoolFixed fixedPool = new RewardPoolFixed();

        // setUp() đã dùng hết số dư ban đầu của Alice và Bob,
        // nên cấp lại tiền để stake vào pool mới.
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.deal(address(this), 1 ether);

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

        assertEq(fixedPool.rewards(alice), 0);
        assertEq(fixedPool.rewards(bob), 0);

        assertEq(address(fixedPool).balance, 10 ether);
    }
}
