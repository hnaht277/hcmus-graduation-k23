// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EquipmentRentalVulnerable} from "../src/EquipmentRentalVulnerable.sol";
import {EquipmentRentalFixed} from "../src/EquipmentRentalFixed.sol";
import {
    IRental, RentalPaymentToken, RefundReentrantRenter
} from "./helpers/RentalTestHelpers.sol";

contract EquipmentRentalTest is Test {
    RentalPaymentToken token;
    IRental vulnerable;
    IRental fixedRental;
    address alice = makeAddr("alice");
    address attacker = makeAddr("attacker");

    function setUp() public {
        token = new RentalPaymentToken();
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

    // LAB 1: a 1 ETH refundable deposit steals another renter's 10 ETH.
    function test_Lab1_ReentrancyDrainsVulnerable() public {
        _deposit(vulnerable, alice, 10 ether);
        RefundReentrantRenter thief = new RefundReentrantRenter(vulnerable);
        thief.attack{value: 1 ether}();
        assertEq(address(thief).balance, 11 ether);
        assertEq(address(vulnerable).balance, 0);
        assertEq(vulnerable.deposits(alice), 10 ether); // Unbacked liability.
        assertEq(thief.successfulReentries(), 10);
    }

    function test_Lab1_SameReentrancyBlockedOnFixed() public {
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

    // LAB 2: an outsider sets the quoted discount to 100%.
    function test_Lab2_OutsiderChangesPolicyOnVulnerable() public {
        vm.prank(attacker);
        vulnerable.setDiscountBps(10_000);
        assertEq(vulnerable.discountBps(), 10_000);
        assertEq(vulnerable.quoteDiscount(10_000), 10_000);
    }

    function test_Lab2_SamePolicyChangeRejectedOnFixed() public {
        vm.prank(attacker);
        vm.expectRevert(bytes("Not owner"));
        fixedRental.setDiscountBps(10_000);
        assertEq(fixedRental.discountBps(), 1500);
    }

    // LAB 3: no token balance or allowance, yet the booking consumes fake credits.
    function test_Lab3_FalsePaymentCreatesFreeBookingOnVulnerable() public {
        _deposit(vulnerable, attacker, 2 ether);
        vm.startPrank(attacker);
        vulnerable.buyRentalCredits(10);
        assertEq(vulnerable.rentalCredits(attacker), 10);
        vulnerable.bookEquipment(2 ether);
        vm.stopPrank();
        assertEq(vulnerable.locked(attacker), 2 ether);
        assertEq(vulnerable.rentalCredits(attacker), 0);
        assertEq(token.balanceOf(address(vulnerable)), 0);
        assertEq(token.balanceOf(attacker), 0);
    }

    function test_Lab3_SameFalsePaymentRejectedOnFixed() public {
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

    // LAB 4: 15% of 999 smallest fee units should be floor(149.85) = 149.
    function test_Lab4_DivisionFirstLosesDiscountOnVulnerable() public view {
        assertEq(vulnerable.quoteDiscount(999), 0);
    }

    function test_Lab4_FixedPreservesDiscountPrecision() public view {
        assertEq(fixedRental.quoteDiscount(999), 149);
        assertEq(fixedRental.quoteDiscount(10_001), 1500);
    }

    // LAB 5: a 3 ETH deposit with 2 ETH locked only permits a 1 ETH withdrawal.
    function test_Lab5_OldStateCheckReleasesLockedFundsOnVulnerable() public {
        _book(vulnerable);
        vm.prank(alice);
        vulnerable.withdrawPartial(3 ether);
        assertEq(alice.balance, 3 ether);
        assertEq(vulnerable.deposits(alice), 0);
        assertEq(vulnerable.locked(alice), 2 ether);
    }

    function test_Lab5_SameLockedWithdrawalRejectedOnFixed() public {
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

}

