// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

contract SimpleBank {
    mapping(address => uint) private balances;
    function deposit() public payable returns (uint) {
        balances[msg.sender] += msg.value;
        return balances[msg.sender];
    }

    function withdraw(uint withdrawAmount) public returns (uint remainingBalance) {
        require(balances[msg.sender] >= withdrawAmount, "Insufficient balance");
        
        balances[msg.sender] -= withdrawAmount;
        (bool success, ) = payable(msg.sender).call{value: withdrawAmount}("");
        require(success, "Withdrawal failed");
        
        return balances[msg.sender];
    }

    function getBalance() public view returns (uint) {
        return balances[msg.sender];
    }
}
