// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ClubFundFixed {
    address public admin;
    mapping(address => bool) public isMember;
    uint256 public memberCount;

    constructor() payable {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }

    function joinClub() external payable {
        require(msg.value >= 1 ether, "Membership fee is at least 1 ether");
        if (!isMember[msg.sender]) {
            isMember[msg.sender] = true;
            memberCount++;
        }
    }

    function setAdmin(address newAdmin) external onlyAdmin {
        admin = newAdmin;
    }

    function payout(address payable to, uint256 amount) external onlyAdmin {
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
