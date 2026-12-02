# L1-007 - Treasury

Chuyển từ Lab 2 trong bộ lab chung của nhóm. Trạng thái `official`, đã review chéo. Ticket [SCRUM-21](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-21).

## Lỗi

`withdrawAll` không có `onlyOwner`, trong khi `setOwner` thì có. Ai cũng gọi được `withdrawAll` với địa chỉ của mình để rút toàn bộ số dư. `TreasuryFixed.sol` chỉ thêm `onlyOwner` vào `withdrawAll`.

Trong `task.sol`, lỗi ở dòng 21-22. Số dòng lệch 1 so với `Treasury.sol` vì `task.sol` bỏ dòng SPDX. Ngoài dòng đó không sửa gì: tên contract, hàm và chuỗi `require` đều không gợi ý lỗi.

Đề này cùng dạng lỗi với `L1-001` (hàm chuyển ETH thiếu modifier phân quyền), chỉ khác bối cảnh.

## Mức nghiêm trọng và mức độ khó

- **High**: impact High vì mất toàn bộ ETH trong kho, likelihood High vì tài khoản bất kỳ gọi được mà không cần điều kiện gì. Khớp bảng 2.4 trong tài liệu schema.
- **Mức 1**: một contract, lỗi nằm gọn trong một hàm, đúng mẫu thiếu modifier quen thuộc và chưa biến đổi gì.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-007/*" -vv
```

| Test                           | Kiểm tra                                           |
| ------------------------------ | -------------------------------------------------- |
| `test_AttackWorksOnTask`       | Rút được hết số dư trên `task.sol` (bản gửi AI)    |
| `test_AttackWorksOnOriginal`   | Rút được hết số dư trên bản gốc trong `reference/` |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `Not owner`                     |
| `test_OwnerCanWithdrawOnFixed` | Bản sửa vẫn cho owner rút tiền                     |

Chạy ngày 01/12/2026 với forge 1.9.0, solc 0.8.24: 4/4 pass.

Chạy ngày 02/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 4/4 pass.

## Slither

`slither level-1/L1-007/task.sol` (chạy trong `benchmark/`) báo `arbitrary-send-eth` mức High ở `withdrawAll`, trúng lỗi. Các cảnh báo còn lại (`events-access`, `missing-zero-check`, `solc-version`, `low-level-calls`) đều Low hoặc Informational, không liên quan.
