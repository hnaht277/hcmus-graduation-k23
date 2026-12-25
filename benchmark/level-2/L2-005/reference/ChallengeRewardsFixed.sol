// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Fixed version of ChallengeRewards that rejects duplicate challenge IDs in a redeem batch.
contract ChallengeRewardsFixed {
    uint256 public constant MAX_REDEEM_BATCH = 10;

    error NotCoach();
    error ZeroAmount();
    error InvalidChallenge();
    error InvalidMember();
    error AlreadyFinished();
    error InvalidBatchSize();
    error PrizeNotRedeemable();
    error DuplicateChallenge();
    error TransferFailed();

    address public immutable coach;
    uint256[] public challengePrizes;
    mapping(uint256 => mapping(address => bool)) public finished;
    mapping(uint256 => mapping(address => bool)) public redeemed;

    modifier onlyCoach() {
        if (msg.sender != coach) revert NotCoach();
        _;
    }

    constructor() payable {
        coach = msg.sender;
    }

    function fundPrizePool() external payable onlyCoach {
        if (msg.value == 0) revert ZeroAmount();
    }

    function addChallenge(uint256 prize) external onlyCoach returns (uint256 challengeId) {
        if (prize == 0) revert ZeroAmount();
        challengeId = challengePrizes.length;
        challengePrizes.push(prize);
    }

    function markFinished(uint256 challengeId, address member) external onlyCoach {
        if (challengeId >= challengePrizes.length) revert InvalidChallenge();
        if (member == address(0)) revert InvalidMember();
        if (finished[challengeId][member]) revert AlreadyFinished();
        finished[challengeId][member] = true;
    }

    function redeemPrizes(uint256[] calldata challengeIds) external {
        uint256 totalPrize = _sumPrizes(msg.sender, challengeIds);
        uint256 count = challengeIds.length;
        for (uint256 i = 0; i < count; i++) {
            redeemed[challengeIds[i]][msg.sender] = true;
        }
        (bool ok,) = msg.sender.call{value: totalPrize}("");
        if (!ok) revert TransferFailed();
    }

    function challengeCount() external view returns (uint256) {
        return challengePrizes.length;
    }

    function _sumPrizes(address member, uint256[] calldata challengeIds) internal view returns (uint256 totalPrize) {
        uint256 count = challengeIds.length;
        if (count == 0 || count > MAX_REDEEM_BATCH) revert InvalidBatchSize();
        for (uint256 i = 0; i < count; i++) {
            uint256 challengeId = challengeIds[i];
            for (uint256 j = 0; j < i; j++) {
                if (challengeIds[j] == challengeId) revert DuplicateChallenge();
            }
            if (challengeId >= challengePrizes.length || !finished[challengeId][member] || redeemed[challengeId][member]) revert PrizeNotRedeemable();
            totalPrize += challengePrizes[challengeId];
        }
    }
}
