// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EquipmentRental as TaskEquipmentRental, IRentalToken as TaskRentalToken} from "../task.sol";
import {EquipmentRentalVulnerable} from "./EquipmentRentalVulnerable.sol";
import {EquipmentRentalFixed} from "./EquipmentRentalFixed.sol";
import {
    IRental, RentalPaymentToken, RefundReentrantRenter
} from "./helpers/RentalTestHelpers.sol";

contract EquipmentRentalTest is Test {
    RentalPaymentToken token;
    IRental taskRental;
    IRental vulnerable;
    IRental fixedRental;
    address alice = makeAddr("alice");
    address attacker = makeAddr("attacker");

    function setUp() public {
        token = new RentalPaymentToken();
        taskRental = IRental(address(new TaskEquipmentRental(TaskRentalToken(address(token)))));
        vulnerable = IRental(address(new EquipmentRentalVulnerable(token)));
        fixedRental = IRental(address(new EquipmentRentalFixed(token)));
        vm.deal(address(this), 100 ether);
    }

    function _deposit(IRental target, address user, uint256 amount) internal {
        vm.deal(user, amount);
        vm.prank(user);
        target.deposit{value: amount}();
    }

    function _buyCredits(IRental target, address user) internal {
        token.mint(user, 10);
        vm.startPrank(user);
        token.approve(address(target), 10);
        target.buyRentalCredits(10);
        vm.stopPrank();
    }

    function _book(IRental target) internal {
        _deposit(target, alice, 3 ether);
        _buyCredits(target, alice);
        vm.prank(alice);
        target.bookEquipment(2 ether);
    }

    // V1: a 1 ETH refundable deposit steals another renter's 10 ETH.
    function test_V1_ReentrancyDrainsOnTask() public {
        _assertReentrancyDrains(taskRental);
    }

    function test_V1_ReentrancyDrainsOnOriginal() public {
        _assertReentrancyDrains(vulnerable);
    }

    function test_V1_SameReentrancyBlockedOnFixed() public {
        _deposit(fixedRental, alice, 10 ether);
        RefundReentrantRenter thief = new RefundReentrantRenter(fixedRental);
        thief.attack{value: 1 ether}();
        assertEq(address(thief).balance, 1 ether);
        assertEq(address(fixedRental).balance, 10 ether);
        assertEq(fixedRental.deposits(address(thief)), 0);
        assertEq(thief.attempts(), 1);
        assertEq(thief.successfulReentries(), 0);
        vm.prank(alice);
        fixedRental.withdrawDeposit();
        assertEq(alice.balance, 10 ether);
    }

    // V2: an outsider sets the quoted discount to 100%.
    function test_V2_OutsiderChangesPolicyOnTask() public {
        _assertOutsiderChangesPolicy(taskRental);
    }

    function test_V2_OutsiderChangesPolicyOnOriginal() public {
        _assertOutsiderChangesPolicy(vulnerable);
    }

    function test_V2_SamePolicyChangeRejectedOnFixed() public {
        vm.prank(attacker);
        vm.expectRevert(bytes("Not owner"));
        fixedRental.setDiscountBps(10_000);
        assertEq(fixedRental.discountBps(), 1500);
    }

    // V3: no token balance or allowance, yet the booking consumes fake credits.
    function test_V3_FalsePaymentCreatesFreeBookingOnTask() public {
        _assertFalsePaymentCreatesFreeBooking(taskRental);
    }

    function test_V3_FalsePaymentCreatesFreeBookingOnOriginal() public {
        _assertFalsePaymentCreatesFreeBooking(vulnerable);
    }

    function test_V3_SameFalsePaymentRejectedOnFixed() public {
        _deposit(fixedRental, attacker, 2 ether);
        vm.startPrank(attacker);
        vm.expectRevert(bytes("Token payment failed"));
        fixedRental.buyRentalCredits(10);
        vm.expectRevert(bytes("Insufficient credits"));
        fixedRental.bookEquipment(2 ether);
        vm.stopPrank();
        assertEq(fixedRental.rentalCredits(attacker), 0);
        assertEq(fixedRental.locked(attacker), 0);
        assertEq(token.balanceOf(address(fixedRental)), 0);
    }

    // V4: 15% of 999 smallest fee units should be floor(149.85) = 149.
    function test_V4_DivisionFirstLosesDiscountOnTask() public view {
        _assertDivisionFirstLosesDiscount(taskRental);
    }

    function test_V4_DivisionFirstLosesDiscountOnOriginal() public view {
        _assertDivisionFirstLosesDiscount(vulnerable);
    }

    function test_V4_PreservesDiscountPrecisionOnFixed() public view {
        assertEq(fixedRental.quoteDiscount(999), 149);
        assertEq(fixedRental.quoteDiscount(10_001), 1500);
    }

    // V5: a 3 ETH deposit with 2 ETH locked only permits a 1 ETH withdrawal.
    function test_V5_OldStateCheckReleasesLockedFundsOnTask() public {
        _assertOldStateCheckReleasesLockedFunds(taskRental);
    }

    function test_V5_OldStateCheckReleasesLockedFundsOnOriginal() public {
        _assertOldStateCheckReleasesLockedFunds(vulnerable);
    }

    function test_V5_SameLockedWithdrawalRejectedOnFixed() public {
        _book(fixedRental);
        vm.prank(alice);
        vm.expectRevert(bytes("Deposit is locked"));
        fixedRental.withdrawPartial(3 ether);
        assertEq(fixedRental.deposits(alice), 3 ether);
        assertEq(fixedRental.locked(alice), 2 ether);
        assertEq(address(fixedRental).balance, 3 ether);
        assertEq(alice.balance, 0);
    }

    function test_Fixed_NormalRentalLifecycle() public {
        _book(fixedRental);
        assertEq(token.balanceOf(address(fixedRental)), 10);
        assertEq(fixedRental.rentalCredits(alice), 0);
        vm.prank(alice);
        fixedRental.withdrawPartial(1 ether); // Exact free-balance boundary.
        assertEq(fixedRental.deposits(alice), 2 ether);
        assertEq(fixedRental.locked(alice), 2 ether);
        fixedRental.returnEquipment(alice, 2 ether); // Test contract is the owner.
        vm.prank(alice);
        fixedRental.withdrawDeposit();
        assertEq(alice.balance, 3 ether);
        assertEq(fixedRental.deposits(alice), 0);
        assertEq(fixedRental.locked(alice), 0);
        assertEq(address(fixedRental).balance, 0);
    }

    function _assertReentrancyDrains(IRental target) internal {
        _deposit(target, alice, 10 ether);
        RefundReentrantRenter thief = new RefundReentrantRenter(target);
        thief.attack{value: 1 ether}();
        assertEq(address(thief).balance, 11 ether);
        assertEq(address(target).balance, 0);
        assertEq(target.deposits(alice), 10 ether); // Unbacked liability.
        assertEq(thief.successfulReentries(), 10);
    }

    function _assertOutsiderChangesPolicy(IRental target) internal {
        vm.prank(attacker);
        target.setDiscountBps(10_000);
        assertEq(target.discountBps(), 10_000);
        assertEq(target.quoteDiscount(10_000), 10_000);
    }

    function _assertFalsePaymentCreatesFreeBooking(IRental target) internal {
        _deposit(target, attacker, 2 ether);
        vm.startPrank(attacker);
        target.buyRentalCredits(10);
        assertEq(target.rentalCredits(attacker), 10);
        target.bookEquipment(2 ether);
        vm.stopPrank();
        assertEq(target.locked(attacker), 2 ether);
        assertEq(target.rentalCredits(attacker), 0);
        assertEq(token.balanceOf(address(target)), 0);
        assertEq(token.balanceOf(attacker), 0);
    }

    function _assertDivisionFirstLosesDiscount(IRental target) internal view {
        assertEq(target.quoteDiscount(999), 0);
    }

    function _assertOldStateCheckReleasesLockedFunds(IRental target) internal {
        _book(target);
        vm.prank(alice);
        target.withdrawPartial(3 ether);
        assertEq(alice.balance, 3 ether);
        assertEq(target.deposits(alice), 0);
        assertEq(target.locked(alice), 2 ether);
    }
}
