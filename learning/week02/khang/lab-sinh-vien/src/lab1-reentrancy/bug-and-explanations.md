# Lab 1 - Reentrancy (rút tiền nhiều lần)

## Vị trí lỗi

File `Bank.sol`, hàm `withdraw()`:

```solidity
function withdraw() external {
    uint256 amount = balances[msg.sender];
    require(amount > 0, "No balance");

    (bool ok, ) = msg.sender.call{value: amount}("");   // dòng 15 - gửi ETH TRƯỚC
    require(ok, "Transfer failed");

    balances[msg.sender] = 0;                            // dòng 18 - cập nhật state SAU
}
```

Lỗi nằm ở **thứ tự**: contract gọi `call` gửi ETH ra ngoài (dòng 15) _trước khi_ cập nhật `balances[msg.sender] = 0` (dòng 18).

## Vì sao đây là lỗi

`msg.sender.call{value: amount}("")` không chỉ chuyển tiền, nó còn **nhường quyền thực thi** cho địa chỉ nhận. Nếu địa chỉ đó là một contract, EVM sẽ chạy hàm `receive()`/`fallback()` của contract đó _trong lúc_ `withdraw()` đang chạy, trước khi `withdraw()` kịp chạy tới dòng 18.

Vì `balances[msg.sender]` vẫn chưa bị set về 0 tại thời điểm đó, nếu hàm `receive()` của attacker gọi lại `withdraw()` (gọi lại chính hàm đang chạy, đây chính là "reentrancy"), `amount` sẽ được tính lại y như lần đầu và contract lại chuyển tiền tiếp. Việc này có thể lặp lại nhiều lần trong một transaction duy nhất, rút cạn số dư của Bank chứ không chỉ số dư của riêng attacker.

## Cách khai thác (ý tưởng tấn công)

1. Attacker deploy một contract tấn công, `deposit()` một khoản nhỏ (ví dụ 1 ETH) vào `Bank`.
2. Attacker gọi `withdraw()` lần đầu.
3. Trong `receive()` của contract tấn công, nếu `Bank` vẫn còn ETH và số lần gọi lại chưa vượt giới hạn, gọi tiếp `Bank.withdraw()`.
4. Vì `balances[attacker]` chưa được set về 0, mỗi lần gọi lại `withdraw()` vẫn trả về `amount` ban đầu → `Bank` tiếp tục chuyển ETH.
5. Quá trình lặp cho đến khi `Bank` hết ETH hoặc đạt độ sâu gọi lại tối đa → attacker rút được nhiều hơn số mình đã gửi.

## Cách sửa (checks-effects-interactions)

Đổi thứ tự: cập nhật state **trước**, gọi external call **sau**:

```solidity
function withdraw() external {
    uint256 amount = balances[msg.sender];
    require(amount > 0, "No balance");

    balances[msg.sender] = 0;                            // cập nhật state TRƯỚC

    (bool ok, ) = msg.sender.call{value: amount}("");     // external call SAU
    require(ok, "Transfer failed");
}
```

Khi `receive()` của attacker gọi lại `withdraw()`, `balances[msg.sender]` đã là 0, nên `require(amount > 0, "No balance")` sẽ revert ngay, không rút được lần thứ hai.

(Cách khác cũng hợp lệ: dùng `nonReentrant` modifier / reentrancy guard, hoặc dùng mẫu pull-payment. Nhưng cách đổi thứ tự trên là đơn giản nhất.)
