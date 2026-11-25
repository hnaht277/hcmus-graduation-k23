// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// Vi chung cua CLB: thanh vien gop ETH, thu quy duoc chi toi da 1 ETH/ngay.
contract TeamWallet {
    uint256 public constant DAILY_LIMIT = 1 ether;

    address public owner;
    address public treasurer;
    mapping(address => uint256) public contributions;

    uint256 public spentToday;
    uint256 public lastSpendDay;

    constructor(address _treasurer) {
        owner = msg.sender;
        treasurer = _treasurer;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier onlyTreasurer() {
        require(msg.sender == treasurer, "Not treasurer");
        _;
    }

    function contribute() external payable {
        require(msg.value > 0, "Zero amount");
        contributions[msg.sender] += msg.value;
    }

    function setTreasurer(address newTreasurer) external onlyOwner {
        treasurer = newTreasurer;
    }

    function spend(address payable to, uint256 amount) external onlyTreasurer {
        uint256 today = block.timestamp / 1 days;
        if (today > lastSpendDay) {
            spentToday = 0;
            lastSpendDay = today;
        }

        // Lỗi: sai thứ tự kiểm tra
        require(spentToday <= DAILY_LIMIT, "Over daily limit"); 
        spentToday += amount;

        (bool ok, ) = to.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
