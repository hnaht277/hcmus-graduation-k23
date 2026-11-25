//Nguyễn Thị Trà My
import {Test} from "forge-std/Test.sol";
import {SimpleBank} from "../src/SimpleBank.sol";

contract SimpleBankTest is Test {
    SimpleBank bank;
    address alice = makeAddr("alice");

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);

    function setUp() public {
        bank = new SimpleBank();
        vm.deal(alice, 10 ether); //cấp 10 ether
    }

    // MAIN TEST: gửi 1 ETH rồi rút 1 ETH
    function test_DepositThenWithdraw1ETH() public {
        uint256 walletBefore = alice.balance; //10 ether

        // B1: alice gửi 1 ETH
        vm.prank(alice);
        bank.deposit{value: 1 ether}();

        // KIỂM TRA SAU KHI GỬI 1 ETH
        //1. tk ngân hàng của alice 1 ether
        vm.prank(alice);
        assertEq(bank.getBalance(), 1 ether);

        //2. contract giữ 1 ether
        assertEq(address(bank).balance, 1 ether);

        //3. ví alice -1 ether
        assertEq(alice.balance, walletBefore - 1 ether);

        // B2: ALICE RÚT 1 ETH
        vm.prank(alice);
        bank.withdraw(1 ether);

        //KIỂM TRA SAU KHI RÚT
        //1. tài khoản ngân hàng của alice = 0
        vm.prank(alice);
        assertEq(bank.getBalance(), 0);

        //2. Contract hiện tại giữ 0 ETH
        assertEq(address(bank).balance, 0 ether);

        //3. ví alice + 1ETH
        assertEq(alice.balance, walletBefore);
    }

    // TEST REVERT
    function test_RevertWhen_DepositZero() public {
        vm.prank(alice);
        vm.expectRevert("So tien gui phai > 0");

        bank.deposit{value: 0}();
    }

    function test_RevertWhen_WithdrawZero() public {
        vm.prank(alice);
        vm.expectRevert("So tien rut phai > 0");
        bank.withdraw(0 ether);
    }

    function test_RevertWhen_WithdrawMoreThanBalance() public {
        vm.prank(alice);
        vm.expectRevert("So du khong du");
        bank.withdraw(1 ether);
    }
}
