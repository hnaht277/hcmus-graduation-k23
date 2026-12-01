pragma solidity ^0.8.24;

interface IRentalToken {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

contract EquipmentRental {
    address public immutable owner;
    IRentalToken public immutable paymentToken;
    uint256 public constant RENTAL_FEE = 10;
    uint256 public discountBps = 1500;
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
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "ETH transfer failed");
        deposits[msg.sender] = locked[msg.sender];
    }

    function withdrawPartial(uint256 amount) external {
        require(amount > 0 && deposits[msg.sender] >= amount, "Invalid amount");
        require(deposits[msg.sender] >= locked[msg.sender], "Deposit is locked");
        deposits[msg.sender] -= amount;
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "ETH transfer failed");
    }

    function setDiscountBps(uint256 newDiscountBps) external {
        require(newDiscountBps <= 10_000, "Discount too high");
        discountBps = newDiscountBps;
    }

    function quoteDiscount(uint256 fee) external view returns (uint256) {
        return fee / 10_000 * discountBps;
    }
}
