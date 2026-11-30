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
    uint256 internal constant DISTRIBUTION_GAS = 5_000_000;
    uint256 internal constant LARGE_LIST = 2_000;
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
    function test_DistributionExceedsGasBudgetOnTask() public {
        _assertDistributionGasFailure(IRewardPool(address(new TaskRewardPool())));
    }

    function test_DistributionExceedsGasBudgetOnOriginal() public {
        _assertDistributionGasFailure(IRewardPool(address(new RewardPool())));
    }

    function test_StakerGrowthBlockedAndDistributionWorksOnFixed() public {
        RewardPoolFixed fixedPool = new RewardPoolFixed();
        IRewardPool pool = IRewardPool(address(fixedPool));
        uint256 limit = fixedPool.MAX_STAKERS();
        _seedDistinctStakers(pool, limit);

        address extra = address(uint160(limit + 1));
        vm.deal(extra, 1);
        vm.expectRevert(RewardPoolFixed.StakerLimitReached.selector);
        vm.prank(extra);
        pool.stake{value: 1}();
        assertEq(pool.stakes(extra), 0);
        assertEq(extra.balance, 1);
        assertEq(pool.totalStaked(), limit);

        vm.cool(address(pool));
        (bool ok, bytes memory data) =
            address(pool).call{gas: DISTRIBUTION_GAS, value: limit}(abi.encodeCall(IRewardPool.distribute, ()));
        assertTrue(ok, "Bounded distribution must fit the same gas budget");
        assertEq(data.length, 0);
        uint256 totalRewards;
        for (uint256 i = 1; i <= limit; i++) {
            assertEq(pool.rewards(address(uint160(i))), 1);
            totalRewards += pool.rewards(address(uint160(i)));
        }
        assertEq(totalRewards, limit);

        address existing = address(uint160(1));
        vm.deal(existing, 1);
        vm.prank(existing);
        pool.stake{value: 1}();
        assertEq(pool.stakes(existing), 2, "Existing stakers may top up at the cap");
        assertEq(pool.totalStaked(), limit + 1);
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
        for (uint256 i = 1; i <= count; i++) {
            address staker = address(uint160(i));
            vm.deal(staker, 1);
            vm.prank(staker);
            pool.stake{value: 1}();
        }
    }

    function _assertDistributionGasFailure(IRewardPool pool) internal {
        _seedDistinctStakers(pool, LARGE_LIST);
        uint256 balanceBefore = address(pool).balance;
        vm.cool(address(pool));
        (bool ok, bytes memory data) =
            address(pool).call{gas: DISTRIBUTION_GAS, value: LARGE_LIST}(abi.encodeCall(IRewardPool.distribute, ()));
        assertFalse(ok, "Unbounded distribution should exhaust the gas budget");
        assertEq(data.length, 0, "No require/revert reason: inspect -vvvv for OutOfGas");
        assertEq(address(pool).balance, balanceBefore, "Failed call rolls back the incoming ETH");
        assertEq(pool.rewards(address(uint160(1))), 0);

        // Control: same caller, value and state; only the forwarded gas changes.
        vm.cool(address(pool));
        (bool succeedsWithMoreGas,) =
            address(pool).call{gas: 30_000_000, value: LARGE_LIST}(abi.encodeCall(IRewardPool.distribute, ()));
        assertTrue(succeedsWithMoreGas, "Caller authorization and funding must be valid");
        assertEq(address(pool).balance, balanceBefore + LARGE_LIST);
    }
}
