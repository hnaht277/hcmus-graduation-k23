# Lab 4 - Chia trước nhân

## Vị trí lỗi

File `RewardPool.sol`, hàm `distribute()`:

```solidity
function distribute() external payable {
    require(msg.sender == owner, "Not owner");
    for (uint256 i = 0; i < stakers.length; i++) {
        address user = stakers[i];
        rewards[user] += stakes[user] / totalStaked * msg.value;   // dòng 26 - chia trước, nhân sau
    }
}
```

Biểu thức tính theo thứ tự `(stakes[user] / totalStaked) * msg.value`, tức là chia trước rồi mới nhân.

## Vì sao đây là lỗi

Solidity dùng số nguyên (`uint256`), phép chia số nguyên luôn làm tròn xuống (bỏ phần dư). Vì `stakes[user]` luôn nhỏ hơn hoặc bằng `totalStaked` (tổng stake của mọi người), nên hầu hết các trường hợp `stakes[user] / totalStaked` sẽ cho kết quả **bằng 0** (trừ khi chỉ có đúng 1 staker, lúc đó `stakes[user] == totalStaked`).

Kết quả là `rewards[user] += 0 * msg.value = 0` cho gần như mọi staker, dù họ thực sự có stake trong pool. Phần thưởng (`msg.value` do owner gửi vào) bị tính sai, hầu như không ai nhận được gì thay vì được chia theo đúng tỷ lệ stake.

## Cách khai thác hoặc hệ quả

Đây không cần một "kẻ tấn công" chủ động, lỗi tự gây thiệt hại ngay cả trong trường hợp dùng bình thường:

1. Hai người cùng stake vào pool: A stake 1 ETH, B stake 2 ETH, `totalStaked = 3 ETH`.
2. Owner gọi `distribute()` kèm `msg.value = 9 ETH` để chia thưởng.
3. Với A: `stakes[A] / totalStaked = 1 / 3 = 0` (chia số nguyên) → `rewards[A] += 0 * 9 = 0`.
4. Với B: `stakes[B] / totalStaked = 2 / 3 = 0` (chia số nguyên) → `rewards[B] += 0 * 9 = 0`.
5. Cả hai đều nhận `rewards = 0`, trong khi đáng lẽ A phải nhận 3 ETH và B phải nhận 6 ETH. Toàn bộ 9 ETH `owner` vừa gửi vào coi như bị "kẹt" trong contract, không ai claim được.

## Cách sửa

Đổi thứ tự: nhân trước, chia sau, để giữ lại phần dư trước khi làm tròn:

```solidity
rewards[user] += stakes[user] * msg.value / totalStaked;
```

Với ví dụ trên: `stakes[A] * msg.value / totalStaked = 1 * 9 / 3 = 3`, `stakes[B] * msg.value / totalStaked = 2 * 9 / 3 = 6`, đúng như kỳ vọng. Vẫn cần lưu ý nguy cơ tràn số khi `stakes[user] * msg.value` quá lớn, nhưng với `uint256` và solidity 0.8 thì phép nhân sẽ tự revert khi tràn, nên vẫn an toàn hơn so với chia trước làm mất hết giá trị.
