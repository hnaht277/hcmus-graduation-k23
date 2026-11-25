// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TreasuryFixed {
    address public owner;

    constructor() payable {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    receive() external payable {}

    function setOwner(address newOwner) external onlyOwner {
        owner = newOwner;
    }

    function withdrawAll(address payable to) external onlyOwner{
        (bool ok, ) = to.call{value: address(this).balance}("");
        require(ok, "Transfer failed");
    }
}
