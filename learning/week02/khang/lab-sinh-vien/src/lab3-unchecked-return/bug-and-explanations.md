# Lab 3 - Không kiểm tra giá trị trả về

## Vị trí lỗi

File `TokenVault.sol`, hàm `deposit()`:

```solidity
function deposit(uint256 amount) external {
    token.transferFrom(msg.sender, address(this), amount);   // dòng 18 - không kiểm tra kết quả
    deposits[msg.sender] += amount;
}
```

`token.transferFrom(...)` trả về `bool` để báo chuyển token thành công hay không, nhưng `TokenVault` không kiểm tra giá trị trả về này. Dù lệnh chuyển token thất bại (trả về `false`), `deposits[msg.sender]` vẫn tăng lên như thể tiền đã vào vault.

So sánh với `withdraw()` ngay bên dưới, hàm này kiểm tra đúng:

```solidity
require(token.transfer(msg.sender, amount), "Transfer failed");
```

## Vì sao đây là lỗi

`SilentToken` (token dùng trong lab này) mô phỏng đúng kiểu token ERC20 "im lặng": khi chuyển thất bại, nó trả về `false` thay vì revert (`SilentToken.transfer`/`transferFrom`, xem các dòng `if (...) return false;`). Đây là cách hành xử có thật ở một số token ngoài đời.

Vì `TokenVault.deposit()` không kiểm tra `transferFrom` trả về `true` hay `false`, vault vẫn ghi nhận `deposits[msg.sender] += amount` ngay cả khi không có token nào thực sự được chuyển vào vault. Kết quả là `deposits` không còn phản ánh đúng số token vault đang thực giữ.

## Cách khai thác (ý tưởng tấn công)

1. Attacker không có đủ token (hoặc không `approve` đủ allowance cho vault).
2. Attacker gọi `TokenVault.deposit(amount)` với `amount` lớn hơn số token/allowance thực có.
3. `token.transferFrom(...)` chạy vào nhánh `if (balanceOf[from] < amount || allowance[from][msg.sender] < amount) return false;` trong `SilentToken`, trả về `false`, không chuyển token nào, nhưng cũng không revert.
4. Vì `TokenVault` bỏ qua giá trị trả về, `deposits[attacker] += amount` vẫn chạy, tạo ra "số dư ảo" không có token thật đứng sau.
5. Attacker gọi `withdraw(amount)`, vault kiểm tra `deposits[attacker] >= amount` (đúng, vì số dư ảo đủ lớn), rồi chuyển token thật từ vault cho attacker, rút được token của người khác (những người đã deposit thật) mà bản thân chưa từng nộp token vào.

## Cách sửa

Thêm `require` để kiểm tra giá trị trả về của `transferFrom`, giống cách `withdraw()` đã làm với `transfer`:

```solidity
function deposit(uint256 amount) external {
    require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");
    deposits[msg.sender] += amount;
}
```

Khi đó, nếu `transferFrom` trả về `false` (chuyển token thất bại), giao dịch sẽ revert ngay, `deposits[msg.sender]` không bị tăng khống.
