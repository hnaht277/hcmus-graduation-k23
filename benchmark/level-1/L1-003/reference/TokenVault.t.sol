// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IToken as TaskIToken, TokenVault as TaskTokenVault} from "../task.sol";
import {IToken, TokenVault} from "./TokenVault.sol";
import {TokenVaultFixed} from "./TokenVaultFixed.sol";

interface ITokenVault {
    function deposit(uint256 amount) external;
    function withdraw(uint256 amount) external;
    function deposits(address account) external view returns (uint256);
}

contract TokenVaultTestToken is TaskIToken, IToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    constructor(address holder, uint256 amount) {
        balanceOf[holder] = amount;
    }

    function approve(address spender, uint256 amount) external {
        allowance[msg.sender][spender] = amount;
    }

    function transfer(address to, uint256 amount) external override(TaskIToken, IToken) returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override(TaskIToken, IToken) returns (bool) {
        allowance[from][msg.sender] -= amount;
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) private {
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
    }
}

contract SilentToken is TaskIToken, IToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    constructor(address holder, uint256 amount) {
        balanceOf[holder] = amount;
    }

    function approve(address spender, uint256 amount) external {
        allowance[msg.sender][spender] = amount;
    }

    function transfer(address to, uint256 amount) external override(TaskIToken, IToken) returns (bool) {
        if (balanceOf[msg.sender] < amount) return false;

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override(TaskIToken, IToken) returns (bool) {
        if (balanceOf[from] < amount || allowance[from][msg.sender] < amount) return false;

        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

contract TokenVaultAttackTest is Test {
    uint256 constant DEPOSIT_AMOUNT = 10;

    address alice = makeAddr("alice");
    address attacker = makeAddr("attacker");
    SilentToken token;

    function setUp() public {
        token = new SilentToken(alice, DEPOSIT_AMOUNT);
    }

    function test_AttackWorksOnTask() public {
        _checkAttackWorks(ITokenVault(address(new TaskTokenVault(token))));
    }

    function test_AttackWorksOnOriginal() public {
        _checkAttackWorks(ITokenVault(address(new TokenVault(token))));
    }

    function test_AttackFailsOnFixed() public {
        ITokenVault vault = ITokenVault(address(new TokenVaultFixed(token)));
        _fundVault(vault);

        vm.prank(attacker);
        vm.expectRevert("Deposit transfer failed");
        vault.deposit(DEPOSIT_AMOUNT);

        assertEq(vault.deposits(attacker), 0);
        assertEq(token.balanceOf(attacker), 0);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);

        vm.prank(attacker);
        vm.expectRevert("Not enough");
        vault.withdraw(DEPOSIT_AMOUNT);

        assertEq(vault.deposits(attacker), 0);
        assertEq(token.balanceOf(attacker), 0);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);
        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT);
    }

    function _fundVault(ITokenVault vault) private {
        vm.startPrank(alice);
        token.approve(address(vault), DEPOSIT_AMOUNT);
        vault.deposit(DEPOSIT_AMOUNT);
        vm.stopPrank();

        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(alice), 0);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(attacker), 0);
        assertEq(token.allowance(attacker, address(vault)), 0);
    }

    function _checkAttackWorks(ITokenVault vault) private {
        _fundVault(vault);

        vm.prank(attacker);
        vault.deposit(DEPOSIT_AMOUNT);

        assertEq(vault.deposits(attacker), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(attacker), 0);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);

        vm.prank(attacker);
        vault.withdraw(DEPOSIT_AMOUNT);

        assertEq(vault.deposits(attacker), 0);
        assertEq(token.balanceOf(attacker), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(address(vault)), 0);
        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT);
    }
}

contract TokenVaultTest is Test {
    uint256 constant INITIAL_BALANCE = 20;
    uint256 constant DEPOSIT_AMOUNT = 10;

    address alice = makeAddr("alice");
    TokenVaultTestToken token;
    ITokenVault vaultTask;
    ITokenVault vaultOriginal;
    ITokenVault vaultFixed;

    function setUp() public {
        token = new TokenVaultTestToken(alice, INITIAL_BALANCE);
        vaultTask = ITokenVault(address(new TaskTokenVault(token)));
        vaultOriginal = ITokenVault(address(new TokenVault(token)));
        vaultFixed = ITokenVault(address(new TokenVaultFixed(token)));

        vm.startPrank(alice);
        token.approve(address(vaultTask), DEPOSIT_AMOUNT);
        token.approve(address(vaultOriginal), DEPOSIT_AMOUNT);
        token.approve(address(vaultFixed), DEPOSIT_AMOUNT);
        vm.stopPrank();
    }

    function test_UserCanDepositOnTask() public {
        _checkDeposit(vaultTask);
    }

    function test_UserCanWithdrawOnTask() public {
        _checkWithdrawal(vaultTask);
    }

    function test_WithdrawalAboveBalanceRevertsOnTask() public {
        _checkExcessWithdrawal(vaultTask);
    }

    function test_UserCanDepositOnOriginal() public {
        _checkDeposit(vaultOriginal);
    }

    function test_UserCanWithdrawOnOriginal() public {
        _checkWithdrawal(vaultOriginal);
    }

    function test_WithdrawalAboveBalanceRevertsOnOriginal() public {
        _checkExcessWithdrawal(vaultOriginal);
    }

    function test_UserCanDepositOnFixed() public {
        _checkDeposit(vaultFixed);
    }

    function test_UserCanWithdrawOnFixed() public {
        _checkWithdrawal(vaultFixed);
    }

    function test_WithdrawalAboveBalanceRevertsOnFixed() public {
        _checkExcessWithdrawal(vaultFixed);
    }

    function _deposit(ITokenVault vault) private {
        vm.prank(alice);
        vault.deposit(DEPOSIT_AMOUNT);
    }

    function _checkDeposit(ITokenVault vault) private {
        _deposit(vault);

        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - DEPOSIT_AMOUNT);
    }

    function _checkWithdrawal(ITokenVault vault) private {
        _deposit(vault);

        uint256 amount = 4;
        vm.prank(alice);
        vault.withdraw(amount);

        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT - amount);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT - amount);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - DEPOSIT_AMOUNT + amount);
    }

    function _checkExcessWithdrawal(ITokenVault vault) private {
        _deposit(vault);

        vm.prank(alice);
        vm.expectRevert("Not enough");
        vault.withdraw(DEPOSIT_AMOUNT + 1);

        assertEq(vault.deposits(alice), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(address(vault)), DEPOSIT_AMOUNT);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - DEPOSIT_AMOUNT);
    }
}
