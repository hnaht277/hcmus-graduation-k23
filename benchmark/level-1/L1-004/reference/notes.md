# L1-004 - TeamWallet

Chuyển từ bài cuối giai đoạn học Solidity (tuần 1-2) của My. Trạng thái `official`, Thanh review chéo và kiểm chứng bằng Docker image chuẩn ngày 06/12/2026.

## Lỗi

`spend` kiểm tra `spentToday <= DAILY_LIMIT` (dòng 44 của `task.sol`) **trước** khi cộng `amount` vào `spentToday` (dòng 45), nên số tiền của lần chi hiện tại không bị so với hạn mức. Chỉ cần `spentToday` hiện tại ≤ 1 ETH, treasurer chi bao nhiêu cũng được, kể cả toàn bộ quỹ trong một lần gọi. `TeamWalletFixed.sol` đảo thứ tự: cộng trước, kiểm tra sau.

`task.sol` = `TeamWallet.sol` bỏ dòng tên tác giả, dòng SPDX, dòng NatSpec mô tả contract và dòng comment chỉ lỗi (dòng 1, 2, 5, 47 bản gốc), đồng thời xóa khoảng trắng cuối dòng. Tên contract, hàm và chuỗi `require` đều không gợi ý lỗi.

## Mức nghiêm trọng

**Medium** (High × Low), theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: treasurer rút được toàn bộ quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **Low**: chỉ treasurer gọi được `spend`, và chỉ owner đổi được treasurer, tức là cần role tin cậy (mục 2.1).
- Ma trận mục 2.2: Low × High = Medium; `task_severity` = Medium (mục 2.3). Đề vẫn nằm trong mẫu số Recall chính.

## Mức độ khó

**Mức 1** (Thanh xác nhận khi review chéo ngày 06/12/2026, theo ranh giới các mức tại mục 8.5 của `phan_cong.md`): một contract, lỗi gọn trong một hàm, chưa biến đổi.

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

## Review chéo

- **Reviewer:** Thanh. **Ngày:** 06/12/2026. **Ticket:** [SCRUM-26](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-26).
- **Bản được review:** `dev` tại commit `94fbc0c24b39b1ca7a324f045917acd49801d0cf`.
- `task.sol` giữ nguyên logic bản gốc sau khi bỏ comment; tên trung tính. Mô tả gồm 3 câu tiếng Anh, đúng nghiệp vụ; hạn mức 1 ETH/ngày là quy tắc nghiệp vụ, không tiết lộ lỗi.
- Đáp án pass JSON Schema v1.0 và kiểm tra vị trí: `business-logic`, `TeamWallet.spend`, dòng 44–45. Mức 1 và severity Medium (High × Low, cần role treasurer) phù hợp quy định. Các cảnh báo phụ đã nêu ở trên không tạo yêu cầu sửa trong lần review này.
- Chạy lại ngày 06/12/2026 bằng Forge 1.9.0, solc 0.8.24 trên máy: **3/3 pass**. Test chứng minh cùng kịch bản chi 10 ETH vượt hạn mức thành công trên task/bản gốc và bị chặn trên bản sửa, đủ mục 5.1 của quy ước kho đề.
- **Kết luận:** đạt review nội dung và kiểm chứng Docker, không yêu cầu sửa; cập nhật `reviewer` thành `Thanh`, `status` thành `official`.
- Chạy ngày 06/12/2026 trong Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, Forge 1.9.0, solc 0.8.24): **3/3 pass, 0 failed, 0 skipped**. Dùng `--force` để biên dịch lại trong container; bản sao chạy test khớp toàn bộ mã Solidity và `foundry.toml` của commit được review, với forge-std đúng commit submodule `f3dae6e6ee381f25eb6a246f7da9b85c91a68219`.
- Image digest: `sha256:3a392c18f9b16e665e932de159fb6fa9ed972c4b4352f2f76a1a8c7ca9b57d39`.
