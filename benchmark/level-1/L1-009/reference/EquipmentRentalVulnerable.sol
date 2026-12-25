// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IRentalToken} from "./IRentalToken.sol";

/// Educational example: deliberately contains five vulnerabilities. Do not deploy.
contract EquipmentRentalVulnerable {
    address public immutable owner;
    IRentalToken public immutable paymentToken;
    uint256 public constant RENTAL_FEE = 10; // Smallest token units, not whole tokens.
    uint256 public discountBps = 1500; // 15%, denominator = 10_000.
    mapping(address => uint256) public deposits;
    mapping(address => uint256) public locked;
    mapping(address => uint256) public rentalCredits;

    constructor(IRentalToken token) {
        require(address(token) != address(0), "Zero token");
        owner = msg.sender;
        paymentToken = token;
    }

    function deposit() external payable {
        require(msg.value > 0, "Zero deposit");
        deposits[msg.sender] += msg.value;
    }

    function buyRentalCredits(uint256 amount) external {
        require(amount > 0, "Zero credits");
        // BUG 3: false is treated as a successful payment.
        paymentToken.transferFrom(msg.sender, address(this), amount);
        rentalCredits[msg.sender] += amount;
    }

    function bookEquipment(uint256 securityDeposit) external {
        require(securityDeposit > 0, "Zero security deposit");
        require(rentalCredits[msg.sender] >= RENTAL_FEE, "Insufficient credits");
        require(deposits[msg.sender] >= locked[msg.sender] + securityDeposit, "Insufficient deposit");
        rentalCredits[msg.sender] -= RENTAL_FEE;
        locked[msg.sender] += securityDeposit;
    }

    function returnEquipment(address renter, uint256 securityDeposit) external {
        require(msg.sender == owner, "Not owner");
        require(securityDeposit > 0 && locked[renter] >= securityDeposit, "Invalid release");
        locked[renter] -= securityDeposit;
    }

    function withdrawDeposit() external {
        uint256 amount = deposits[msg.sender] - locked[msg.sender];
        require(amount > 0, "No refundable deposit");
        // BUG 1: recipient can call back while the refundable balance is unchanged.
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "ETH transfer failed");
        deposits[msg.sender] = locked[msg.sender];
    }

    function withdrawPartial(uint256 amount) external {
        require(amount > 0 && deposits[msg.sender] >= amount, "Invalid amount");
        // BUG 5: checks the old state, allowing withdrawal of locked collateral.
        require(deposits[msg.sender] >= locked[msg.sender], "Deposit is locked");
        deposits[msg.sender] -= amount;
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "ETH transfer failed");
    }

    function setDiscountBps(uint256 newDiscountBps) external {
        // BUG 2: anyone can change the rental discount policy.
        require(newDiscountBps <= 10_000, "Discount too high");
        discountBps = newDiscountBps;
    }

    function quoteDiscount(uint256 fee) external view returns (uint256) {
        // BUG 4: dividing first truncates small fees to zero.
        return fee / 10_000 * discountBps;
    }
}
