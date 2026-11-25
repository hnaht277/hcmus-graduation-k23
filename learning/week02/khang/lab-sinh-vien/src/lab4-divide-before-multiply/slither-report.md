# Lab 4 - Kết quả Slither

## Lệnh chạy

```bash
cd lab-sinh-vien
slither . --filter-paths "lib"
```

## Output liên quan đến lab này

```
Detector: divide-before-multiply
RewardPool.distribute() (src/lab4-divide-before-multiply/RewardPool.sol#22-28) performs a multiplication on the result of a division:
	- rewards[user] += stakes[user] / totalStaked * msg.value (src/lab4-divide-before-multiply/RewardPool.sol#26)
```

## Kết luận

**Slither báo đúng lỗi.** Detector `divide-before-multiply` chỉ thẳng ra `RewardPool.distribute()`, đúng dòng 26, đúng biểu thức `stakes[user] / totalStaked * msg.value`, khớp chính xác với phân tích trong `bug-and-explanations.md`.

`RewardPoolFixed.sol` không xuất hiện trong danh sách `divide-before-multiply`, vì đã đổi thứ tự thành nhân trước chia sau (`stakes[user] * msg.value / totalStaked`).

(Slither cũng báo thêm `msg-value-loop` cho cả 2 bản, vì `distribute()` dùng `msg.value` bên trong vòng lặp `for`. Đây là 1 cảnh báo khác, không liên quan đến lỗi chia trước nhân đang xét, chỉ là thói quen code chưa tối ưu/không an toàn trong một số pattern khác.)
