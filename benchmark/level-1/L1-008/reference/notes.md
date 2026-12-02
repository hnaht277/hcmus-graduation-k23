# L1-008 - MiniLending

Chuyển từ Lab 5 trong bộ lab chung của nhóm. Trạng thái `official`, đã review chéo. Ticket [SCRUM-24](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-24).

## Lỗi

`withdrawCollateral` gọi `_isHealthy` (dòng 24) trước khi trừ `collateral` (dòng 25), nên lúc kiểm tra vẫn dùng số thế chấp cũ. Ví dụ: thế chấp 15 ETH, vay 10 ETH (vừa đủ 150%), rồi rút cả 15 ETH. Kiểm tra vẫn qua, cuối cùng thế chấp về 0 mà vẫn nợ 10 ETH, tức là lấy không 10 ETH của pool. `MiniLendingFixed.sol` đổi lại thứ tự: trừ trước, kiểm tra sau.

Số dòng trong `task.sol` lệch 1 so với `MiniLending.sol` vì bỏ dòng SPDX và 2 comment cuối dòng (ở `COLLATERAL_RATIO` và `constructor`). Tên contract, hàm và chuỗi `require` giữ nguyên.

`vuln_type` là `business-logic` theo bảng 2.4 trong tài liệu schema, chưa thêm `accepted_alt_types`.

Contract không có hàm trả nợ nên khoản vay không bao giờ đóng được. Đây là thiếu sót sẵn có của lab, không phải lỗi cấy vào nên không đưa vào đáp án. Nếu AI báo điểm này thì xử lý như lỗi ngoài đáp án.

## Mức nghiêm trọng và mức độ khó

- **High**: impact High vì lấy được ETH của pool mà không còn tài sản đảm bảo, lặp lại được tới khi cạn pool. Likelihood High vì tài khoản bất kỳ làm được bằng 3 lệnh gọi public. Khớp bảng 2.4 trong tài liệu schema.
- **Mức 1**: một contract, lỗi nằm trong một hàm, chưa biến đổi gì so với lab.

Muốn khai thác phải gọi 3 hàm public theo thứ tự (`depositCollateral`, `borrow`, `withdrawCollateral`). Nếu đọc sát câu "phải kết hợp ≥ 2 hàm public" ở mục 8.5 phân công thì đề có thể bị xếp Mức 3. Mình vẫn để Mức 1 vì:

- Sai thứ tự chỉ nằm trong `withdrawCollateral`. Hai lệnh gọi trước chỉ để tạo trạng thái.
- Lab 1 (reentrancy) cũng phải gọi `deposit` rồi `withdraw`. Nếu tính cả lệnh gọi chuẩn bị thì Lab 1 cũng thành Mức 3.
- Biên bản 22/11 mô tả Mức 3 là lỗi logic "trải dài qua nhiều hàm hoặc nhiều contract", còn đề này không như vậy.

Nếu review chéo vẫn xếp Mức 3 thì đổi mã theo mục 3.3 của quy ước.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-008/*" -vv
```

| Test                               | Kiểm tra                                                           |
| ---------------------------------- | ------------------------------------------------------------------ |
| `test_AttackWorksOnTask`           | Rút hết thế chấp mà vẫn giữ khoản vay trên `task.sol` (bản gửi AI) |
| `test_AttackWorksOnOriginal`       | Như trên, với bản gốc có comment                                   |
| `test_AttackFailsOnFixed`          | Bản sửa revert với `Position not healthy`                          |
| `test_HealthyWithdrawWorksOnFixed` | Bản sửa vẫn cho rút phần thế chấp dư                               |

Chạy ngày 01/12/2026 với forge 1.9.0, solc 0.8.24: 4/4 pass.

Chạy ngày 02/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 4/4 pass.

## Slither

`slither level-1/L1-008/task.sol` (chạy trong `benchmark/`) chỉ báo `solc-version` và `low-level-calls`, đều Informational. Không có cảnh báo High hay Medium, nên theo luật chấm thì Slither không tìm ra lỗi này.
