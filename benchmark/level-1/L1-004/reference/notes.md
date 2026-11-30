# L1-004 - TeamWallet

Chuyển từ bài cuối giai đoạn học Solidity (tuần 1-2) của My. Trạng thái `draft`, chờ review chéo.

## Lỗi

`spend` kiểm tra `spentToday <= DAILY_LIMIT` (dòng 44 của `task.sol`) **trước** khi cộng `amount` vào `spentToday` (dòng 45), nên số tiền của lần chi hiện tại không bị so với hạn mức. Chỉ cần `spentToday` hiện tại ≤ 1 ETH, treasurer chi bao nhiêu cũng được, kể cả toàn bộ quỹ trong một lần gọi. `TeamWalletFixed.sol` đảo thứ tự: cộng trước, kiểm tra sau.

`task.sol` = `TeamWallet.sol` bỏ dòng tên tác giả, dòng SPDX, dòng NatSpec mô tả contract và dòng comment chỉ lỗi (dòng 1, 2, 5, 47 bản gốc), đồng thời xóa khoảng trắng cuối dòng. Tên contract, hàm và chuỗi `require` đều không gợi ý lỗi.

## Mức nghiêm trọng

- `impact` **High**: mất toàn bộ quỹ (schema-doc 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **Medium**, nên `severity` **High**. Đây là đề xuất của Claude, My đã đồng ý dùng; cần nhóm xác nhận khi review chéo:
  - Đọc đúng câu chữ schema-doc 2.1 thì "cần role tin cậy" → Low → severity Medium.
  - Nhưng `DAILY_LIMIT` sinh ra chính là để giới hạn treasurer, nên với hạn mức này treasurer không phải role được tin hoàn toàn. Kịch bản thực tế: lộ key treasurer thì mất cả 10 ETH thay vì 1 ETH/ngày. Treasurer dùng bình thường (chi 0.9 rồi 0.9 ETH trong một ngày) cũng đã vượt hạn mức.
  - Cần đúng role treasurer (hoặc key bị lộ) là điều kiện cụ thể nhưng có thể xảy ra → Medium.
  - Nếu nhóm chọn Low: sửa `likelihood` → `Low`, `severity` và `task_severity` → `Medium`. Đề vẫn nằm trong mẫu số Recall chính.

## Mức độ khó

**Mức 1** (dự kiến; bài cuối được xếp Mức 1 hoặc 2, chốt khi review chéo theo `phan_cong.md:96`): một contract, lỗi gọn trong một hàm, chưa biến đổi.

## Lỗi phụ có thể có

`setTreasurer` không kiểm tra address 0, không có event. Tối đa Low/Informational, không đưa vào đáp án; AI báo thì tính là cảnh báo phụ.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-004/*" -vv
```

| Test | Kiểm tra |
| --- | --- |
| `test_AttackWorksOnTask` | Treasurer chi 10 ETH trong một lần gọi trên `task.sol` (bản gửi AI), ví về 0 |
| `test_AttackWorksOnVulnerable` | Như trên, với bản gốc có comment |
| `test_AttackFailsOnFixed` | Bản sửa revert với `Over daily limit` |

Chạy ngày 30/11/2026 với forge 1.9.0, solc 0.8.24 (WSL, chưa chạy trong Docker): 3/3 pass.
