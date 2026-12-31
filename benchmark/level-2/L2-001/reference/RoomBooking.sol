// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IPassToken} from "./IPassToken.sol";

/// Educational example: deliberately contains five vulnerabilities. Do not deploy.
contract RoomBooking {
    address public immutable manager;
    IPassToken public immutable passToken;
    uint256 public constant BOOKING_COST = 10; // Smallest token units, not whole tokens.
    uint256 public memberRateBps = 1500; // 15%, denominator = 10_000.
    mapping(address => uint256) public guarantees;
    mapping(address => uint256) public held;
    mapping(address => uint256) public passes;

    error ZeroAddress();
    error ZeroAmount();
    error NotManager();
    error NotEnoughPasses();
    error NotEnoughGuarantee();
    error InvalidRelease();
    error NothingToRefund();
    error InvalidAmount();
    error GuaranteeHeld();
    error RateTooHigh();
    error TransferFailed();

    constructor(IPassToken token) {
        if (address(token) == address(0)) revert ZeroAddress();
        manager = msg.sender;
        passToken = token;
    }

    function addGuarantee() external payable {
        if (msg.value == 0) revert ZeroAmount();
        guarantees[msg.sender] += msg.value;
    }

    function buyPasses(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        // BUG 3: false is treated as a successful payment.
        passToken.transferFrom(msg.sender, address(this), amount);
        passes[msg.sender] += amount;
    }

    function reserveRoom(uint256 holdAmount) external {
        if (holdAmount == 0) revert ZeroAmount();
        if (passes[msg.sender] < BOOKING_COST) revert NotEnoughPasses();
        if (guarantees[msg.sender] < held[msg.sender] + holdAmount) revert NotEnoughGuarantee();
        passes[msg.sender] -= BOOKING_COST;
        held[msg.sender] += holdAmount;
    }

    function checkOut(address member, uint256 holdAmount) external {
        if (msg.sender != manager) revert NotManager();
        if (holdAmount == 0 || held[member] < holdAmount) revert InvalidRelease();
        held[member] -= holdAmount;
    }

    function refundGuarantee() external {
        uint256 amount = guarantees[msg.sender] - held[msg.sender];
        if (amount == 0) revert NothingToRefund();
        // BUG 1: recipient can call back while the refundable balance is unchanged.
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();
        guarantees[msg.sender] = held[msg.sender];
    }

    function withdrawGuarantee(uint256 amount) external {
        if (amount == 0 || guarantees[msg.sender] < amount) revert InvalidAmount();
        // BUG 5: checks the old state, allowing withdrawal of held guarantee.
        if (guarantees[msg.sender] < held[msg.sender]) revert GuaranteeHeld();
        guarantees[msg.sender] -= amount;
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    function setMemberRateBps(uint256 newRateBps) external {
        // BUG 2: anyone can change the member discount policy.
        if (newRateBps > 10_000) revert RateTooHigh();
        memberRateBps = newRateBps;
    }

    function quoteMemberDiscount(uint256 fee) external view returns (uint256) {
        // BUG 4: dividing first truncates small fees to zero.
        return fee / 10_000 * memberRateBps;
    }
}
