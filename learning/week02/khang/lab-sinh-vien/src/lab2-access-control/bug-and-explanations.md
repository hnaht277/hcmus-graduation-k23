# Lab 2 - Thiếu kiểm tra quyền (access control)

## Vị trí lỗi

File `Treasury.sol`, hàm `withdrawAll()`:

```solidity
function withdrawAll(address payable to) external {
    (bool ok, ) = to.call{value: address(this).balance}("");
    require(ok, "Transfer failed");
}
```

Hàm này rút toàn bộ ETH của contract (`address(this).balance`) và chuyển tới địa chỉ `to` do người gọi tự truyền vào, nhưng không có modifier `onlyOwner` hay bất kỳ kiểm tra `msg.sender` nào.

So sánh với hàm `setOwner()` ở trên, hàm đó có `onlyOwner` đàng hoàng:

```solidity
function setOwner(address newOwner) external onlyOwner {
    owner = newOwner;
}
```

Điều này cho thấy `withdrawAll()` thiếu đúng chỗ cần bảo vệ nhất.

## Vì sao đây là lỗi

Contract đã có sẵn khái niệm `owner` và modifier `onlyOwner` (dòng 11-14), nghĩa là người viết contract có ý định giới hạn các hành động nhạy cảm chỉ cho owner. Nhưng `withdrawAll()`, hàm nhạy cảm nhất (rút hết tiền), lại quên gắn modifier đó.

Vì `withdrawAll` là `external` và không kiểm tra `msg.sender`, bất kỳ địa chỉ nào cũng gọi được hàm này với `to` là địa chỉ của chính họ, rút sạch số dư của Treasury về ví của mình.

## Cách khai thác (ý tưởng tấn công)

1. Treasury đang giữ một số ETH (ví dụ do owner hoặc người khác gửi vào qua `receive()`).
2. Attacker không cần là owner, không cần gọi `setOwner()` trước.
3. Attacker gọi thẳng `Treasury.withdrawAll(attackerAddress)`.
4. Vì không có kiểm tra quyền, lệnh gọi thành công và toàn bộ ETH trong Treasury chuyển về `attackerAddress`.

## Cách sửa

Thêm modifier `onlyOwner` vào `withdrawAll()`, giống như `setOwner()` đã làm:

```solidity
function withdrawAll(address payable to) external onlyOwner {
    (bool ok, ) = to.call{value: address(this).balance}("");
    require(ok, "Transfer failed");
}
```

Khi đó, chỉ `owner` mới gọi được `withdrawAll()`. Nếu attacker không phải owner mà gọi hàm này, `require(msg.sender == owner, "Not owner")` trong modifier sẽ revert ngay, không rút được tiền.
