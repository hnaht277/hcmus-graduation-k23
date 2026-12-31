// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {RoomBooking as TaskRoomBooking, IPassToken as TaskPassToken} from "../task.sol";
import {RoomBooking} from "./RoomBooking.sol";
import {RoomBookingFixed} from "./RoomBookingFixed.sol";
import {IBooking, BookingPassToken, RefundReentrantMember} from "./helpers/BookingTestHelpers.sol";

contract RoomBookingTest is Test {
    BookingPassToken token;
    IBooking taskBooking;
    IBooking vulnerable;
    IBooking fixedBooking;
    address alice = makeAddr("alice");
    address attacker = makeAddr("attacker");

    function setUp() public {
        token = new BookingPassToken();
        taskBooking = IBooking(address(new TaskRoomBooking(TaskPassToken(address(token)))));
        vulnerable = IBooking(address(new RoomBooking(token)));
        fixedBooking = IBooking(address(new RoomBookingFixed(token)));
        vm.deal(address(this), 100 ether);
    }

    function _addGuarantee(IBooking target, address user, uint256 amount) internal {
        vm.deal(user, amount);
        vm.prank(user);
        target.addGuarantee{value: amount}();
    }

    function _buyPasses(IBooking target, address user) internal {
        token.mint(user, 10);
        vm.startPrank(user);
        token.approve(address(target), 10);
        target.buyPasses(10);
        vm.stopPrank();
    }

    function _reserve(IBooking target) internal {
        _addGuarantee(target, alice, 3 ether);
        _buyPasses(target, alice);
        vm.prank(alice);
        target.reserveRoom(2 ether);
    }

    // V1: a 1 ETH refundable guarantee steals another member's 10 ETH.
    function test_V1_ReentrancyDrainsOnTask() public {
        _assertReentrancyDrains(taskBooking);
    }

    function test_V1_ReentrancyDrainsOnOriginal() public {
        _assertReentrancyDrains(vulnerable);
    }

    function test_V1_SameReentrancyBlockedOnFixed() public {
        _addGuarantee(fixedBooking, alice, 10 ether);
        RefundReentrantMember thief = new RefundReentrantMember(fixedBooking);
        thief.attack{value: 1 ether}();
        assertEq(address(thief).balance, 1 ether);
        assertEq(address(fixedBooking).balance, 10 ether);
        assertEq(fixedBooking.guarantees(address(thief)), 0);
        assertEq(thief.attempts(), 1);
        assertEq(thief.successfulReentries(), 0);
        vm.prank(alice);
        fixedBooking.refundGuarantee();
        assertEq(alice.balance, 10 ether);
    }

    // V2: an outsider sets the member discount to 100%.
    function test_V2_OutsiderChangesPolicyOnTask() public {
        _assertOutsiderChangesPolicy(taskBooking);
    }

    function test_V2_OutsiderChangesPolicyOnOriginal() public {
        _assertOutsiderChangesPolicy(vulnerable);
    }

    function test_V2_SamePolicyChangeRejectedOnFixed() public {
        vm.prank(attacker);
        vm.expectRevert(RoomBookingFixed.NotManager.selector);
        fixedBooking.setMemberRateBps(10_000);
        assertEq(fixedBooking.memberRateBps(), 1500);
    }

    // V3: no token balance or allowance, yet the reservation consumes fake passes.
    function test_V3_FalsePaymentCreatesFreeReservationOnTask() public {
        _assertFalsePaymentCreatesFreeReservation(taskBooking);
    }

    function test_V3_FalsePaymentCreatesFreeReservationOnOriginal() public {
        _assertFalsePaymentCreatesFreeReservation(vulnerable);
    }

    function test_V3_SameFalsePaymentRejectedOnFixed() public {
        _addGuarantee(fixedBooking, attacker, 2 ether);
        vm.startPrank(attacker);
        vm.expectRevert(RoomBookingFixed.PassPaymentFailed.selector);
        fixedBooking.buyPasses(10);
        vm.expectRevert(RoomBookingFixed.NotEnoughPasses.selector);
        fixedBooking.reserveRoom(2 ether);
        vm.stopPrank();
        assertEq(fixedBooking.passes(attacker), 0);
        assertEq(fixedBooking.held(attacker), 0);
        assertEq(token.balanceOf(address(fixedBooking)), 0);
    }

    // V4: 15% of 999 smallest fee units should be floor(149.85) = 149.
    function test_V4_DivisionFirstLosesDiscountOnTask() public view {
        _assertDivisionFirstLosesDiscount(taskBooking);
    }

    function test_V4_DivisionFirstLosesDiscountOnOriginal() public view {
        _assertDivisionFirstLosesDiscount(vulnerable);
    }

    function test_V4_PreservesDiscountPrecisionOnFixed() public view {
        assertEq(fixedBooking.quoteMemberDiscount(999), 149);
        assertEq(fixedBooking.quoteMemberDiscount(10_001), 1500);
    }

    // V5: a 3 ETH guarantee with 2 ETH held only permits a 1 ETH withdrawal.
    function test_V5_OldStateCheckReleasesHeldFundsOnTask() public {
        _assertOldStateCheckReleasesHeldFunds(taskBooking);
    }

    function test_V5_OldStateCheckReleasesHeldFundsOnOriginal() public {
        _assertOldStateCheckReleasesHeldFunds(vulnerable);
    }

    function test_V5_SameHeldWithdrawalRejectedOnFixed() public {
        _reserve(fixedBooking);
        vm.prank(alice);
        vm.expectRevert(RoomBookingFixed.GuaranteeHeld.selector);
        fixedBooking.withdrawGuarantee(3 ether);
        assertEq(fixedBooking.guarantees(alice), 3 ether);
        assertEq(fixedBooking.held(alice), 2 ether);
        assertEq(address(fixedBooking).balance, 3 ether);
        assertEq(alice.balance, 0);
    }

    function test_Fixed_NormalBookingLifecycle() public {
        _reserve(fixedBooking);
        assertEq(token.balanceOf(address(fixedBooking)), 10);
        assertEq(fixedBooking.passes(alice), 0);
        vm.prank(alice);
        fixedBooking.withdrawGuarantee(1 ether); // Exact free-balance boundary.
        assertEq(fixedBooking.guarantees(alice), 2 ether);
        assertEq(fixedBooking.held(alice), 2 ether);
        fixedBooking.checkOut(alice, 2 ether); // Test contract is the manager.
        vm.prank(alice);
        fixedBooking.refundGuarantee();
        assertEq(alice.balance, 3 ether);
        assertEq(fixedBooking.guarantees(alice), 0);
        assertEq(fixedBooking.held(alice), 0);
        assertEq(address(fixedBooking).balance, 0);
    }

    function _assertReentrancyDrains(IBooking target) internal {
        _addGuarantee(target, alice, 10 ether);
        RefundReentrantMember thief = new RefundReentrantMember(target);
        thief.attack{value: 1 ether}();
        assertEq(address(thief).balance, 11 ether);
        assertEq(address(target).balance, 0);
        assertEq(target.guarantees(alice), 10 ether); // Unbacked liability.
        assertEq(thief.successfulReentries(), 10);
    }

    function _assertOutsiderChangesPolicy(IBooking target) internal {
        vm.prank(attacker);
        target.setMemberRateBps(10_000);
        assertEq(target.memberRateBps(), 10_000);
        assertEq(target.quoteMemberDiscount(10_000), 10_000);
    }

    function _assertFalsePaymentCreatesFreeReservation(IBooking target) internal {
        _addGuarantee(target, attacker, 2 ether);
        vm.startPrank(attacker);
        target.buyPasses(10);
        assertEq(target.passes(attacker), 10);
        target.reserveRoom(2 ether);
        vm.stopPrank();
        assertEq(target.held(attacker), 2 ether);
        assertEq(target.passes(attacker), 0);
        assertEq(token.balanceOf(address(target)), 0);
        assertEq(token.balanceOf(attacker), 0);
    }

    function _assertDivisionFirstLosesDiscount(IBooking target) internal view {
        assertEq(target.quoteMemberDiscount(999), 0);
    }

    function _assertOldStateCheckReleasesHeldFunds(IBooking target) internal {
        _reserve(target);
        vm.prank(alice);
        target.withdrawGuarantee(3 ether);
        assertEq(alice.balance, 3 ether);
        assertEq(target.guarantees(alice), 0);
        assertEq(target.held(alice), 2 ether);
    }
}
