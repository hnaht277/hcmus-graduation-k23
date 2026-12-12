// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MaintenanceFund {
    uint256 public constant DAILY_ALLOWANCE = 1 ether;

    address public manager;
    address public caretaker;
    mapping(address => uint256) public dues;

    uint256 public paidToday;
    uint256 public lastPaidDay;

    error NotManager();
    error NotCaretaker();
    error ZeroAmount();
    error AllowanceExceeded();
    error PaymentFailed();

    constructor(address initialCaretaker) {
        manager = msg.sender;
        caretaker = initialCaretaker;
    }

    function payDues() external payable {
        if (msg.value == 0) revert ZeroAmount();
        dues[msg.sender] += msg.value;
    }

    function appointCaretaker(address newCaretaker) external {
        if (msg.sender != manager) revert NotManager();
        caretaker = newCaretaker;
    }

    function payExpense(address payable payee, uint256 amount) external {
        if (msg.sender != caretaker) revert NotCaretaker();
        _recordExpense(amount);
        (bool sent, ) = payee.call{value: amount}("");
        if (!sent) revert PaymentFailed();
    }

    function _recordExpense(uint256 amount) internal {
        uint256 today = block.timestamp / 1 days;
        if (today > lastPaidDay) {
            paidToday = 0;
            lastPaidDay = today;
        }

        // Lỗi: so lượng đã chi cũ với hạn mức rồi mới cộng amount
        if (paidToday > DAILY_ALLOWANCE) revert AllowanceExceeded();
        paidToday += amount;
    }
}
