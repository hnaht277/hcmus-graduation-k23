// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {RewardPool} from "../src/lab4-divide-before-multiply/RewardPool.sol";
import {RewardPoolFixed} from "../src/lab4-divide-before-multiply/RewardPoolFixed.sol";

contract Lab4DivideBeforeMultiplyTest is Test {
    RewardPool pool; 
    RewardPoolFixed poolFixed; 
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        pool = new RewardPool();
        poolFixed = new RewardPoolFixed();
        vm.deal(alice, 12 ether);
        vm.deal(bob, 8 ether);

        vm.startPrank(alice);
        pool.stake{value: 6 ether}(); // Alice gop 60%
        poolFixed.stake{value: 6 ether}(); // Alice gop 60%
        vm.stopPrank();

        vm.startPrank(bob);
        pool.stake{value: 4 ether}(); // Bob gop 40%
        poolFixed.stake{value: 4 ether}(); // Bob gop 40%
        vm.stopPrank();

    }

    function test_BugOnVulnerable() public {
        pool.distribute{value: 1 ether}(); // chia thuong 1 ether

        // Dung ra: Alice nhan 0.6 ether, Bob nhan 0.4 ether.
        // TODO: kiem tra thuc te moi nguoi nhan bao nhieu (pool.rewards(...))
        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);
        /*
        Giải thích:
        - TotalStaked = 6 (alice) + 4 (bob) = 10 
        - rewards[user] += stakes[user] / totalStaked * msg.value. rewards[user] của mỗi người bắt đầu = 0. 
        - Chỗ stakes[user] / totalStaked = 6/10 = 0 và 0 * msg.value = 0 (Tương tự với bob) 
        => không ai nhận được reward cả
        */
    }

    // TODO: viet test_CorrectOnFixed(): Alice nhan 0.6 ether, Bob nhan 0.4 ether.
    function test_CorrectOnFixed() public{
        poolFixed.distribute{value: 1 ether}(); // chia thuong 1 ether

        assertEq(poolFixed.rewards(alice), 0.6 ether);
        assertEq(poolFixed.rewards(bob), 0.4 ether);
    }
}
