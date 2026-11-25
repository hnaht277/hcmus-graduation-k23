# Lab 5 - Kết quả Slither

## Lệnh chạy

```bash
cd lab-sinh-vien
slither . --filter-paths "lib"
```

## Output liên quan đến lab này

Slither **không báo gì** cho `MiniLending.sol` liên quan đến lỗi sai thứ tự kiểm tra ở `withdrawCollateral()`. Trong toàn bộ output chỉ thấy `MiniLending`/`MiniLendingFixed` xuất hiện ở 2 cảnh báo không liên quan đến lỗi này:

```
Detector: low-level-calls
Low level call in MiniLending.borrow(uint256) (src/lab5-check-order/MiniLending.sol#16-21):
	- (ok,None) = msg.sender.call{value: amount}() (src/lab5-check-order/MiniLending.sol#19)
Low level call in MiniLending.withdrawCollateral(uint256) (src/lab5-check-order/MiniLending.sol#23-29):
	- (ok,None) = msg.sender.call{value: amount}() (src/lab5-check-order/MiniLending.sol#27)
```

(cộng với cảnh báo `solc-version` chung cho toàn bộ project, không riêng lab này.)

## Kết luận

**Slither không báo đúng lỗi.** Không có detector nào của Slither chỉ ra việc `_isHealthy(msg.sender)` được gọi trước khi `collateral[msg.sender]` bị trừ ở dòng 25-26.

Lý do: đây là lỗi **logic nghiệp vụ** (business logic), phụ thuộc vào việc hiểu đúng ý nghĩa của `_isHealthy()` và thứ tự các phép toán trên state tự định nghĩa (`collateral`, `debt`), không phải một pattern cú pháp cố định như reentrancy, unchecked return hay chia trước nhân. Slither hoạt động dựa trên các mẫu phát hiện (detector) được viết sẵn cho từng loại lỗi phổ biến có cấu trúc rõ ràng, còn lỗi kiểu "check dùng sai thời điểm/sai giá trị state" cần hiểu ngữ nghĩa cụ thể của từng contract, nằm ngoài khả năng của các detector tổng quát.

Đây cũng là lý do lỗi này chỉ được phát hiện bằng cách đọc code thủ công và viết test mô phỏng tấn công (`test_AttackWorksOnVulnerable` trong `test/Lab5CheckOrder.t.sol`), minh chứng rằng công cụ phân tích tĩnh như Slither không thể thay thế hoàn toàn việc audit thủ công.
