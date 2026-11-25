// Nguyễn Thị Trà My
// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

contract SimpleBank {
    mapping(address => uint256) private balances;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);

    function deposit() public payable {
        require(msg.value > 0, "So tien gui phai > 0");
        balances[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) public {
        require(amount > 0, "So tien rut phai > 0");
        require(balances[msg.sender] >= amount, "So du khong du");
        
        balances[msg.sender] -= amount;
        emit Withdraw(msg.sender, amount);

        (bool send,) = payable(msg.sender).call{value: amount}("");
        require(send, "Rut tien that bai");

    }

    function getBalance() public view returns (uint256) {
        return balances[msg.sender];
    }
}

