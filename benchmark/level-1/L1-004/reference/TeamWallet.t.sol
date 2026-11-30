// Nguyễn Thị Trà My_23127428
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TeamWallet as TaskTeamWallet} from "../task.sol";
import {TeamWallet} from "./TeamWallet.sol";
import {TeamWalletFixed} from "./TeamWalletFixed.sol";

contract TeamWalletTest is Test {
    TaskTeamWallet taskWallet;
    TeamWallet wallet;
    TeamWalletFixed walletFixed; 
    address treasurer = makeAddr("treasurer");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        taskWallet = new TaskTeamWallet(treasurer);
        wallet = new TeamWallet(treasurer);
        walletFixed = new TeamWalletFixed(treasurer);
        vm.deal(alice, 30 ether);
        vm.deal(bob, 30 ether);

        // Thành viên góp 10 ether vào ví chung
        vm.startPrank(alice);
        taskWallet.contribute{value: 6 ether}();
        wallet.contribute{value: 6 ether}();
        walletFixed.contribute{value: 6 ether}();
        vm.stopPrank();

        vm.startPrank(bob);
        taskWallet.contribute{value: 4 ether}();
        wallet.contribute{value: 4 ether}();
        walletFixed.contribute{value: 4 ether}();
        vm.stopPrank();
    }

    function test_AttackWorksOnTask() public {
        vm.prank(treasurer);
        taskWallet.spend(payable(treasurer), 10 ether);

        assertEq(treasurer.balance, 10 ether);
        assertEq(address(taskWallet).balance, 0);
        assertGt(taskWallet.spentToday(), taskWallet.DAILY_LIMIT());
    }

    function test_AttackWorksOnVulnerable() public {
        // Hạn mức 1 ether/ngày, nhưng thủ quỹ chi 10 ether trong 1 lần gọi
        vm.prank(treasurer);
        wallet.spend(payable(treasurer), 10 ether);

        assertEq(treasurer.balance, 10 ether);        // thủ quỹ lấy tất cả tiền trong quỹ chung
        assertEq(address(wallet).balance, 0);         // ví chung bị rút cạn
        assertGt(wallet.spentToday(), wallet.DAILY_LIMIT()); // vượt định mức quy định
    }

    // viet test_AttackFailsOnFixed().
    function test_AttackFailsOnFixed() public{
        vm.prank(treasurer);
        vm.expectRevert("Over daily limit");
        walletFixed.spend(payable(treasurer), 10 ether);

        assertEq(treasurer.balance, 0);       
    }
}
