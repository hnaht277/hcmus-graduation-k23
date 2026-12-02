# L1-001 - ClubFund

Chuyển từ bài cuối giai đoạn học Solidity (tuần 1-2) của Khang. Trạng thái `official`, đã review chéo. Ticket [SCRUM-25](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-25).

## Lỗi

`payout` không có `onlyAdmin`, trong khi `setAdmin` ngay phía trên thì có. Ai cũng gọi được `payout` với địa chỉ của mình và số dư quỹ để rút hết tiền, không cần là admin hay thành viên. `ClubFundFixed.sol` chỉ thêm `onlyAdmin` vào `payout`.

Trong `task.sol`, lỗi ở dòng 29-30. Số dòng lệch 1 so với `ClubFund.sol` vì `task.sol` bỏ dòng SPDX. Ngoài dòng đó không sửa gì: tên contract, hàm và chuỗi `require` đều không gợi ý lỗi.

## Mức nghiêm trọng và mức độ khó

- **High**: impact High vì mất toàn bộ quỹ, likelihood High vì tài khoản bất kỳ gọi được mà không cần điều kiện gì.
- **Mức 1**: một contract, lỗi nằm gọn trong một hàm, đúng mẫu thiếu modifier quen thuộc và chưa biến đổi gì.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-001/*" -vv
```

| Test                         | Kiểm tra                                      |
| ---------------------------- | --------------------------------------------- |
| `test_AttackWorksOnTask`     | Rút được hết quỹ trên `task.sol` (bản gửi AI) |
| `test_AttackWorksOnOriginal` | Rút được hết quỹ trên bản gốc có comment      |
| `test_AttackFailsOnFixed`    | Bản sửa revert với `Not admin`                |
| `test_AdminCanPayoutOnFixed` | Bản sửa vẫn cho admin chi quỹ                 |

Chạy ngày 27/11/2026 với forge 1.9.0, solc 0.8.24: 4/4 pass.

Chạy ngày 02/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 4/4 pass.

## Slither

`slither level-1/L1-001/task.sol` (chạy trong `benchmark/`) báo `arbitrary-send-eth` mức High ở `payout`, trúng lỗi. Các cảnh báo còn lại (`events-access`, `missing-zero-check`, `solc-version`) đều Low hoặc Informational, không liên quan.
