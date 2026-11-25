# Lab 5 - Sai thứ tự kiểm tra

## Vị trí lỗi

File `MiniLending.sol`, hàm `withdrawCollateral()`:

```solidity
function withdrawCollateral(uint256 amount) external {
    require(collateral[msg.sender] >= amount, "Not enough collateral");
    require(_isHealthy(msg.sender), "Position not healthy");   // dòng 25 - kiểm tra TRƯỚC khi trừ collateral
    collateral[msg.sender] -= amount;                           // dòng 26 - trừ collateral SAU
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, "Transfer failed");
}
```

Hàm kiểm tra `_isHealthy(msg.sender)` ở dòng 25, nhưng tại thời điểm đó `collateral[msg.sender]` vẫn còn nguyên giá trị cũ, chưa trừ đi `amount` sắp rút. Việc trừ collateral chỉ xảy ra sau đó, ở dòng 26.

## Vì sao đây là lỗi

`_isHealthy()` tính tỷ lệ thế chấp dựa trên `collateral[user]` và `debt[user]` hiện tại:

```solidity
function _isHealthy(address user) internal view returns (bool) {
    return collateral[user] * 100 >= debt[user] * COLLATERAL_RATIO;
}
```

Hàm này đáng lẽ phải trả lời câu hỏi "nếu rút `amount` này ra thì vị thế có còn an toàn (đủ 150% thế chấp) không". Nhưng vì được gọi trước khi `collateral[msg.sender]` bị trừ, nó chỉ trả lời câu hỏi "vị thế hiện tại (chưa rút gì) có an toàn không", vốn luôn đúng với người dùng đang có khoản vay hợp lệ. Kết quả là check không hề ngăn được việc rút collateral xuống dưới mức an toàn.

So sánh với hàm `borrow()` ở trên, thứ tự ở đó lại đúng: `debt[msg.sender] += amount` được cộng **trước** khi gọi `_isHealthy()`, nên check vay mới phản ánh đúng trạng thái nợ sau khi vay.

## Cách khai thác (ý tưởng tấn công)

1. Attacker gọi `depositCollateral()` với 150 ETH.
2. Attacker gọi `borrow(100)`. Lúc này `_isHealthy`: `150 * 100 = 15000 >= 100 * 150 = 15000`, đúng (vừa đủ ngưỡng 150%), vay được 100 ETH.
3. Attacker gọi `withdrawCollateral(50)`.
   - Check 1: `collateral[attacker] >= 50` → `150 >= 50`, đúng.
   - Check 2: `_isHealthy(attacker)` được tính với `collateral` vẫn là 150 (chưa trừ): `150 * 100 = 15000 >= 100 * 150 = 15000`, đúng, cho qua.
   - `collateral[attacker] -= 50` → còn 100.
   - Chuyển 50 ETH collateral về cho attacker.
4. Trạng thái thật sau khi rút: `collateral = 100`, `debt = 100`. Tỷ lệ thế chấp thật: `100 * 100 = 10000 < 100 * 150 = 15000`, đã dưới ngưỡng 150% an toàn, nhưng hàm đã cho rút trót lọt. Attacker vừa rút được 50 ETH mà đáng lẽ không đủ điều kiện, để lại khoản vay thế chấp non ngưỡng.

## Cách sửa

Đưa việc trừ `collateral` lên trước, rồi mới kiểm tra `_isHealthy` trên trạng thái mới (đúng tinh thần checks dựa trên state sau khi đổi, trước khi gọi external call để chuyển tiền):

```solidity
function withdrawCollateral(uint256 amount) external {
    require(collateral[msg.sender] >= amount, "Not enough collateral");
    collateral[msg.sender] -= amount;
    require(_isHealthy(msg.sender), "Position not healthy");

    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, "Transfer failed");
}
```

Với ví dụ trên, sau khi trừ collateral còn 100, `_isHealthy` sẽ tính trên `collateral = 100`, `debt = 100`, cho ra `10000 < 15000`, revert ngay với "Position not healthy", không cho rút.
