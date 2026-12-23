// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Only tokens returning a boolean are supported in this exercise.
interface IRentalToken {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}
