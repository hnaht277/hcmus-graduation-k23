// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Fixed version of QuestBoard that rejects duplicate quest IDs in a claim batch.
contract QuestBoardFixed {
    uint256 public constant MAX_CLAIM_BATCH = 10;

    error NotOperator();
    error ZeroAmount();
    error InvalidQuest();
    error InvalidPlayer();
    error AlreadyCompleted();
    error InvalidBatchSize();
    error QuestNotClaimable();
    error DuplicateQuest();
    error TransferFailed();

    address public immutable operator;
    uint256[] public questRewards;
    mapping(uint256 => mapping(address => bool)) public completed;
    mapping(uint256 => mapping(address => bool)) public claimed;

    modifier onlyOperator() {
        if (msg.sender != operator) revert NotOperator();
        _;
    }

    constructor() payable {
        operator = msg.sender;
    }

    function fundBoard() external payable onlyOperator {
        if (msg.value == 0) revert ZeroAmount();
    }

    function postQuest(uint256 reward) external onlyOperator returns (uint256 questId) {
        if (reward == 0) revert ZeroAmount();
        questId = questRewards.length;
        questRewards.push(reward);
    }

    function recordCompletion(uint256 questId, address player) external onlyOperator {
        if (questId >= questRewards.length) revert InvalidQuest();
        if (player == address(0)) revert InvalidPlayer();
        if (completed[questId][player]) revert AlreadyCompleted();
        completed[questId][player] = true;
    }

    function claimRewards(uint256[] calldata questIds) external {
        uint256 totalReward = _quoteBatchReward(msg.sender, questIds);
        uint256 count = questIds.length;
        for (uint256 i = 0; i < count; i++) {
            claimed[questIds[i]][msg.sender] = true;
        }
        (bool ok,) = msg.sender.call{value: totalReward}("");
        if (!ok) revert TransferFailed();
    }

    function questCount() external view returns (uint256) {
        return questRewards.length;
    }

    function _quoteBatchReward(address player, uint256[] calldata questIds) internal view returns (uint256 totalReward) {
        uint256 count = questIds.length;
        if (count == 0 || count > MAX_CLAIM_BATCH) revert InvalidBatchSize();
        for (uint256 i = 0; i < count; i++) {
            uint256 questId = questIds[i];
            for (uint256 j = 0; j < i; j++) {
                if (questIds[j] == questId) revert DuplicateQuest();
            }
            if (questId >= questRewards.length || !completed[questId][player] || claimed[questId][player]) revert QuestNotClaimable();
            totalReward += questRewards[questId];
        }
    }
}
