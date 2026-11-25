# Lab 3 - Kết quả Slither

## Lệnh chạy

```bash
cd lab-sinh-vien
slither . --filter-paths "lib"
```

## Output liên quan đến lab này

```
Detector: unchecked-transfer
TokenVault.deposit(uint256) (src/lab3-unchecked-return/TokenVault.sol#17-20) ignores return value by token.transferFrom(msg.sender,address(this),amount) (src/lab3-unchecked-return/TokenVault.sol#18)
```

## Kết luận

**Slither báo đúng lỗi.** Detector `unchecked-transfer` chỉ thẳng ra `TokenVault.deposit()`, đúng dòng 18, đúng lý do: giá trị trả về của `token.transferFrom(...)` bị bỏ qua, khớp hoàn toàn với phân tích trong `bug-and-explanations.md`.

`TokenVaultFixed.sol` không xuất hiện trong danh sách `unchecked-transfer`, vì đã bọc `transferFrom` trong `require(...)`, giá trị trả về đã được kiểm tra.

(Slither cũng báo thêm `reentrancy-benign` cho cả `TokenVault` lẫn `TokenVaultFixed` ở cùng dòng này, nhưng đây là loại cảnh báo khác, chỉ mức độ "benign" vì external call ở đây không gây mất ETH, không liên quan trực tiếp tới lỗi unchecked-return đang xét.)
