// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Game quest reward board where an operator posts ETH-backed quests and records completions.
contract QuestBoard {
    uint256 public constant MAX_CLAIM_BATCH = 10;

    address public immutable operator;
    uint256[] public questRewards;
    mapping(uint256 => mapping(address => bool)) public completed;
    mapping(uint256 => mapping(address => bool)) public claimed;

    modifier onlyOperator() {
        require(msg.sender == operator, "Not operator");
        _;
    }

    constructor() payable {
        operator = msg.sender;
    }

    function fundBoard() external payable onlyOperator {
        require(msg.value > 0, "Zero amount");
    }

    function postQuest(uint256 reward) external onlyOperator returns (uint256 questId) {
        require(reward > 0, "Zero amount");
        questId = questRewards.length;
        questRewards.push(reward);
    }

    function recordCompletion(uint256 questId, address player) external onlyOperator {
        require(questId < questRewards.length, "Invalid quest");
        require(player != address(0), "Invalid player");
        require(!completed[questId][player], "Already completed");
        completed[questId][player] = true;
    }

    function claimRewards(uint256[] calldata questIds) external {
        uint256 count = questIds.length;
        require(count > 0 && count <= MAX_CLAIM_BATCH, "Invalid batch size");
        uint256 totalReward;
        // BUG: validates batch length, quest index bounds, completion, and prior claim status,
        // but omits duplicate-ID validation on questIds, summing the same quest reward multiple times.
        for (uint256 i = 0; i < count; i++) {
            uint256 questId = questIds[i];
            require(questId < questRewards.length && completed[questId][msg.sender] && !claimed[questId][msg.sender], "Quest not claimable");
            totalReward += questRewards[questId];
        }
        for (uint256 i = 0; i < count; i++) {
            claimed[questIds[i]][msg.sender] = true;
        }
        (bool ok,) = msg.sender.call{value: totalReward}("");
        require(ok, "Transfer failed");
    }

    function questCount() external view returns (uint256) {
        return questRewards.length;
    }
}
