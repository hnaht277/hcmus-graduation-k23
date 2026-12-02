# L1-004 - TeamWallet

Chuyển từ bài cuối giai đoạn học Solidity (tuần 1-2) của My. Trạng thái `draft`, chờ review chéo.

## Lỗi

`spend` kiểm tra `spentToday <= DAILY_LIMIT` (dòng 44 của `task.sol`) **trước** khi cộng `amount` vào `spentToday` (dòng 45), nên số tiền của lần chi hiện tại không bị so với hạn mức. Chỉ cần `spentToday` hiện tại ≤ 1 ETH, treasurer chi bao nhiêu cũng được, kể cả toàn bộ quỹ trong một lần gọi. `TeamWalletFixed.sol` đảo thứ tự: cộng trước, kiểm tra sau.

`task.sol` = `TeamWallet.sol` bỏ dòng tên tác giả, dòng SPDX, dòng NatSpec mô tả contract và dòng comment chỉ lỗi (dòng 1, 2, 5, 47 bản gốc), đồng thời xóa khoảng trắng cuối dòng. Tên contract, hàm và chuỗi `require` đều không gợi ý lỗi.

## Mức nghiêm trọng

**Medium** (High × Low), theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: treasurer rút được toàn bộ quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **Low**: chỉ treasurer gọi được `spend`, và chỉ owner đổi được treasurer, tức là cần role tin cậy (mục 2.1).
- Ma trận mục 2.2: Low × High = Medium; `task_severity` = Medium (mục 2.3). Đề vẫn nằm trong mẫu số Recall chính.

## Mức độ khó

**Mức 1** (dự kiến; bài cuối được xếp Mức 1 hoặc 2, chốt khi review chéo theo `phan_cong.md:96`): một contract, lỗi gọn trong một hàm, chưa biến đổi.

## Lỗi phụ có thể có

`setTreasurer` không kiểm tra address 0, không có event. Tối đa Low/Informational, không đưa vào đáp án; AI báo thì tính là cảnh báo phụ.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-004/*" -vv
```

| Test                           | Kiểm tra                                                                     |
| ------------------------------ | ---------------------------------------------------------------------------- |
| `test_AttackWorksOnTask`       | Treasurer chi 10 ETH trong một lần gọi trên `task.sol` (bản gửi AI), ví về 0 |
| `test_AttackWorksOnVulnerable` | Như trên, với bản gốc có comment                                             |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `Over daily limit`                                        |

Chạy ngày 30/11/2026 với forge 1.9.0, solc 0.8.24: 3/3 pass.
