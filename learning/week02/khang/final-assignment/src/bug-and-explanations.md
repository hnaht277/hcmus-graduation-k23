# Bài cuối - ClubFund: thiếu kiểm tra quyền (access control)

## Bối cảnh

`ClubFund` là quỹ chung của 1 câu lạc bộ. Ai cũng có thể đóng phí để trở thành thành viên qua `joinClub()`. `admin` là người quản lý quỹ, có quyền đổi admin qua `setAdmin()` và được kỳ vọng là người duy nhất được chi tiền quỹ ra ngoài (ví dụ trả cho nhà cung cấp dịch vụ của câu lạc bộ) qua `payout()`.

## Vị trí lỗi

File `ClubFund.sol`, hàm `payout()`:

```solidity
function payout(address payable to, uint256 amount) external {
    (bool ok, ) = to.call{value: amount}("");
    require(ok, "Transfer failed");
}
```

Hàm này gửi `amount` ETH từ quỹ chung tới địa chỉ `to` do người gọi tự truyền vào, nhưng không có modifier `onlyAdmin` và cũng không có bất kỳ điều kiện kiểm tra `msg.sender` nào.

So sánh với `setAdmin()` ngay phía trên, hàm đó có `onlyAdmin` đàng hoàng:

```solidity
function setAdmin(address newAdmin) external onlyAdmin {
    admin = newAdmin;
}
```

## Vì sao đây là lỗi

Contract đã có sẵn khái niệm `admin` và modifier `onlyAdmin` (được định nghĩa và dùng đúng ở `setAdmin()`), cho thấy người viết có ý định giới hạn các hành động quản trị quỹ chỉ cho `admin`. Nhưng `payout()`, hàm nhạy cảm nhất vì trực tiếp chuyển ETH ra khỏi quỹ, lại quên gắn modifier đó.

Vì `payout` là `external` và không kiểm tra `msg.sender`, bất kỳ ai, kể cả người không phải thành viên (`isMember[msg.sender] == false`), cũng gọi được hàm này với `to` là địa chỉ của chính họ, rút sạch quỹ chung của câu lạc bộ.

## Cách khai thác (ý tưởng tấn công)

1. Quỹ `ClubFund` đang giữ một số ETH (do admin nạp lúc deploy, hoặc do các thành viên đóng phí qua `joinClub()`).
2. Attacker không cần là admin, không cần là thành viên, không cần gọi `joinClub()` hay `setAdmin()` trước.
3. Attacker gọi thẳng `ClubFund.payout(attackerAddress, soDuQuy)`.
4. Vì không có kiểm tra quyền, lệnh gọi thành công, toàn bộ ETH trong quỹ chuyển về `attackerAddress`.

## Cách sửa

Thêm modifier `onlyAdmin` vào `payout()`, giống như `setAdmin()` đã làm:

```solidity
function payout(address payable to, uint256 amount) external onlyAdmin {
    (bool ok, ) = to.call{value: amount}("");
    require(ok, "Transfer failed");
}
```

Khi đó, chỉ `admin` mới gọi được `payout()`. Nếu attacker không phải admin mà gọi hàm này, `require(msg.sender == admin, "Not admin")` trong modifier sẽ revert ngay, không rút được quỹ.
