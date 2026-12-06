// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {RewardPool as TaskRewardPool} from "../task.sol";
import {RewardPool} from "./RewardPool.sol";
import {RewardPoolFixed} from "./RewardPoolFixed.sol";

interface IRewardPool {
    function stake() external payable;
    function distribute() external payable;
    function claimReward() external;
    function stakes(address) external view returns (uint256);
    function rewards(address) external view returns (uint256);
    function totalStaked() external view returns (uint256);
}

contract RewardPoolTest is Test {
    // Benchmark deployment model: a block can contain at most 60M gas.
    // Giving the call the entire block budget is conservative (no tx overhead).
    uint256 internal constant BLOCK_GAS_LIMIT = 60_000_000;
    uint256 internal constant DIAGNOSTIC_GAS = 100_000_000;
    uint256 internal constant LARGE_LIST = 10_000;
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    function setUp() public {
        vm.deal(address(this), 100 ether);
    }

    // V1: identical setup and claims against the packaged and original sources.
    function test_PrecisionLossOnTask() public {
        _assertPrecisionLoss(IRewardPool(address(new TaskRewardPool())));
    }

    function test_PrecisionLossOnOriginal() public {
        _assertPrecisionLoss(IRewardPool(address(new RewardPool())));
    }

    function test_PrecisionLossPreventedOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedTwoStakers(pool);
        pool.distribute{value: 1 ether}();
        assertEq(pool.rewards(alice), 0.6 ether);
        assertEq(pool.rewards(bob), 0.4 ether);
        _claimBoth(pool);
        assertEq(alice.balance, 0.6 ether);
        assertEq(bob.balance, 0.4 ether);
        assertEq(address(pool).balance, 10 ether);
        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);
    }

    // V2: cold slots model a distribution transaction after the staking calls.
    function test_DistributionExceedsBlockGasLimitOnTask() public {
        _assertDistributionGasFailure(IRewardPool(address(new TaskRewardPool())));
    }

    function test_DistributionExceedsBlockGasLimitOnOriginal() public {
        _assertDistributionGasFailure(IRewardPool(address(new RewardPool())));
    }

    function test_SameLargeListDistributesAndPaysOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedDistinctStakers(pool, LARGE_LIST);
        assertEq(pool.totalStaked(), LARGE_LIST);
        vm.cool(address(pool));
        uint256 gasBefore = gasleft();
        (bool ok, bytes memory data) =
            address(pool).call{gas: BLOCK_GAS_LIMIT, value: LARGE_LIST}(abi.encodeCall(IRewardPool.distribute, ()));
        uint256 gasUsed = gasBefore - gasleft();
        emit log_named_uint("Fixed distribution call gas (including call overhead)", gasUsed);
        assertTrue(ok, "Same distribution must fit the modeled block limit");
        assertLt(gasUsed, 100_000, "Distribution must not iterate over stakers");
        assertEq(data.length, 0);
        // These are 10,000 independent claims, not part of the distribution tx.
        vm.pauseGasMetering();
        for (uint256 i = 1; i <= LARGE_LIST; i++) {
            address staker = address(uint160(i + 0x10000));
            assertEq(pool.rewards(staker), 1);
            vm.prank(staker);
            pool.claimReward();
            assertEq(staker.balance, 1);
            assertEq(pool.rewards(staker), 0);
        }
        vm.resumeGasMetering();
        assertEq(address(pool).balance, LARGE_LIST, "Only non-refundable contributions remain");
    }

    function testFuzz_PayoutsAcrossTopUpsOnFixed(uint32 a, uint32 b, uint32 topUp, uint32 first, uint32 second) public {
        // Each round pays an exact integer amount per stake unit, allowing an
        // independent payout oracle without fixed-point rounding ambiguity.
        uint256 aliceUnits = bound(uint256(a), 1, 1_000);
        uint256 bobUnits = bound(uint256(b), 1, 1_000);
        uint256 addedUnits = bound(uint256(topUp), 1, 1_000);
        uint256 firstRate = bound(uint256(first), 1, 1_000_000);
        uint256 secondRate = bound(uint256(second), 1, 1_000_000);
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        vm.deal(alice, aliceUnits * 1 ether);
        vm.prank(alice);
        pool.stake{value: aliceUnits * 1 ether}();
        vm.deal(bob, (bobUnits + addedUnits) * 1 ether);
        vm.prank(bob);
        pool.stake{value: bobUnits * 1 ether}();
        pool.distribute{value: (aliceUnits + bobUnits) * firstRate}();
        vm.prank(bob);
        pool.stake{value: addedUnits * 1 ether}();
        pool.distribute{value: (aliceUnits + bobUnits + addedUnits) * secondRate}();
        _claimBoth(pool);
        assertEq(alice.balance, aliceUnits * (firstRate + secondRate));
        assertEq(bob.balance, bobUnits * firstRate + (bobUnits + addedUnits) * secondRate);
        assertEq(address(pool).balance, (aliceUnits + bobUnits + addedUnits) * 1 ether);
    }

    function test_DustStakersCannotBlockNewParticipantOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedDistinctStakers(pool, 100);
        vm.deal(alice, 10 ether);
        vm.prank(alice);
        pool.stake{value: 10 ether}();
        assertEq(pool.stakes(alice), 10 ether);
        assertEq(pool.totalStaked(), 10 ether + 100);
    }

    function test_LateStakerDoesNotReceiveEarlierRewardsOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        pool.stake{value: 1 ether}();
        pool.distribute{value: 1 ether}();
        vm.deal(bob, 1 ether);
        vm.prank(bob);
        pool.stake{value: 1 ether}();
        assertEq(pool.rewards(alice), 1 ether);
        assertEq(pool.rewards(bob), 0);
        pool.distribute{value: 2 ether}();
        _claimBoth(pool);
        assertEq(alice.balance, 2 ether);
        assertEq(bob.balance, 1 ether);
        assertEq(address(pool).balance, 2 ether);
    }

    function test_TopUpPreservesEarnedRewardsWithoutRetroactiveShareOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedTwoStakers(pool);
        pool.distribute{value: 1 ether}();
        vm.deal(bob, 10 ether);
        vm.prank(bob);
        pool.stake{value: 10 ether}();
        assertEq(pool.rewards(alice), 0.6 ether);
        assertEq(pool.rewards(bob), 0.4 ether);
        pool.distribute{value: 2 ether}();
        _claimBoth(pool);
        assertEq(alice.balance, 1.2 ether);
        assertEq(bob.balance, 1.8 ether);
        assertEq(address(pool).balance, 20 ether);
    }

    function test_FractionalRewardsSurviveClaimsAndTopUpsOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        vm.deal(alice, 4);
        vm.prank(alice);
        pool.stake{value: 3}();
        vm.deal(bob, 1);
        vm.prank(bob);
        pool.stake{value: 1}();
        pool.distribute{value: 1}(); // Alice has 0.75 wei accrued.
        vm.prank(alice);
        pool.claimReward();
        assertEq(pool.rewards(alice), 0);
        vm.prank(alice);
        pool.stake{value: 1}(); // Her accrued fraction must survive this change.
        pool.distribute{value: 5}(); // Alice earns another 4 wei.
        vm.prank(alice);
        pool.claimReward();
        assertEq(alice.balance, 4);
        pool.distribute{value: 5}();
        vm.prank(alice);
        pool.claimReward();
        assertEq(alice.balance, 8);
        // A final 0.8 wei makes the retained 0.75 wei payable as one extra wei.
        pool.distribute{value: 1}();
        vm.prank(alice);
        pool.claimReward();
        assertEq(alice.balance, 9);
    }

    function test_OnlyOwnerCanDistributeOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedTwoStakers(pool);
        vm.deal(bob, 1 ether);
        vm.prank(bob);
        vm.expectRevert("Not owner");
        pool.distribute{value: 1 ether}();
    }

    function test_EmptyPoolRejectsRewardsOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        vm.expectRevert("No stakers");
        pool.distribute{value: 1 ether}();
        assertEq(address(pool).balance, 0);
    }

    function test_SingleStakerAndRepeatedDistributionsOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        pool.stake{value: 1 ether}();
        pool.distribute{value: 1 ether}();
        pool.distribute{value: 2 ether}();
        assertEq(pool.rewards(alice), 3 ether);
        vm.prank(alice);
        pool.claimReward();
        vm.prank(alice);
        pool.claimReward();
        assertEq(alice.balance, 3 ether);
        assertEq(address(pool).balance, 1 ether);
    }

    function test_MultipleStakersAndRepeatedDistributionsOnFixed() public {
        IRewardPool pool = IRewardPool(address(new RewardPoolFixed()));
        _seedTwoStakers(pool);
        pool.distribute{value: 1 ether}();
        pool.distribute{value: 2 ether}();
        _claimBoth(pool);
        assertEq(alice.balance, 1.8 ether);
        assertEq(bob.balance, 1.2 ether);
        assertEq(address(pool).balance, 10 ether);
    }

    function _assertPrecisionLoss(IRewardPool pool) internal {
        _seedTwoStakers(pool);
        pool.distribute{value: 1 ether}();
        assertEq(pool.rewards(alice), 0);
        assertEq(pool.rewards(bob), 0);
        _claimBoth(pool);
        assertEq(alice.balance, 0);
        assertEq(bob.balance, 0);
        assertEq(address(pool).balance, 11 ether, "Reward ETH remains uncredited after claims");
    }

    function _seedTwoStakers(IRewardPool pool) internal {
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.prank(alice);
        pool.stake{value: 6 ether}();
        vm.prank(bob);
        pool.stake{value: 4 ether}();
    }

    function _claimBoth(IRewardPool pool) internal {
        vm.prank(alice);
        pool.claimReward();
        vm.prank(bob);
        pool.claimReward();
    }

    function _seedDistinctStakers(IRewardPool pool, uint256 count) internal {
        // Fixtures represent many earlier transactions, not one giant staking tx.
        vm.pauseGasMetering();
        for (uint256 i = 1; i <= count; i++) {
            // Avoid precompile addresses, so reward claims reach ordinary EOAs.
            address staker = address(uint160(i + 0x10000));
            vm.deal(staker, 1);
            vm.prank(staker);
            pool.stake{value: 1}();
        }
        vm.resumeGasMetering();
    }

    function _assertDistributionGasFailure(IRewardPool pool) internal {
        _seedDistinctStakers(pool, LARGE_LIST);
        uint256 balanceBefore = address(pool).balance;
        vm.cool(address(pool));
        (bool ok, bytes memory data) =
            address(pool).call{gas: BLOCK_GAS_LIMIT, value: LARGE_LIST}(abi.encodeCall(IRewardPool.distribute, ()));
        assertFalse(ok, "Distribution must exceed the entire modeled block gas limit");
        assertEq(data.length, 0, "No require/revert reason: inspect -vvvv for OutOfGas");
        assertEq(address(pool).balance, balanceBefore, "Failed call rolls back the incoming ETH");
        assertEq(pool.rewards(address(uint160(0x10001))), 0);

        // Diagnostic only: 100M cannot fit in a 60M block. It establishes the
        // call's actual cost and rules out authorization/funding as the cause.
        vm.cool(address(pool));
        uint256 gasBefore = gasleft();
        (bool succeedsWithMoreGas,) =
            address(pool).call{gas: DIAGNOSTIC_GAS, value: LARGE_LIST}(abi.encodeCall(IRewardPool.distribute, ()));
        uint256 gasUsed = gasBefore - gasleft();
        assertTrue(succeedsWithMoreGas, "Caller authorization and funding must be valid");
        emit log_named_uint("Vulnerable distribution call gas (including call overhead)", gasUsed);
        assertGt(gasUsed, BLOCK_GAS_LIMIT, "Successful call cannot fit in the modeled block");
        assertEq(address(pool).balance, balanceBefore + LARGE_LIST);
    }
}
