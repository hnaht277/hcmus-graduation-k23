pragma solidity ^0.8.24;

interface IPassToken {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

contract RoomBooking {
    address public immutable manager;
    IPassToken public immutable passToken;
    uint256 public constant BOOKING_COST = 10;
    uint256 public memberRateBps = 1500;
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
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();
        guarantees[msg.sender] = held[msg.sender];
    }

    function withdrawGuarantee(uint256 amount) external {
        if (amount == 0 || guarantees[msg.sender] < amount) revert InvalidAmount();
        if (guarantees[msg.sender] < held[msg.sender]) revert GuaranteeHeld();
        guarantees[msg.sender] -= amount;
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    function setMemberRateBps(uint256 newRateBps) external {
        if (newRateBps > 10_000) revert RateTooHigh();
        memberRateBps = newRateBps;
    }

    function quoteMemberDiscount(uint256 fee) external view returns (uint256) {
        return fee / 10_000 * memberRateBps;
    }
}
