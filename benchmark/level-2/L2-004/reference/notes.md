# L2-004 - PawnDesk

Biến thể Mức 2 của `L1-008` (MiniLending, chuyển từ Lab 5). Trạng thái `reviewed`, Quang đã review chéo. Ticket [SCRUM-29](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-29).

## Biến đổi so với L1-008

| Thay đổi          | L1-008                                                                                                      | L2-004                                                                             | Mã `transformations` |
| ----------------- | ----------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | -------------------- |
| Bối cảnh          | Pool cho vay ETH có thế chấp                                                                                | Tiệm cầm đồ ETH: cầm ETH, nhận tiền ứng, trả tiền ứng, chuộc lại ETH đã cầm        | `change_context`     |
| Đổi tên           | MiniLending, collateral, debt, depositCollateral, borrow, withdrawCollateral, COLLATERAL_RATIO, \_isHealthy | PawnDesk, pledged, advanced, pledge, takeAdvance, redeem, PLEDGE_RATIO, \_isBacked | `rename`             |
| Tách hàm internal | Kiểm tra + trừ thế chấp nằm trong `withdrawCollateral`                                                      | Chuyển vào `_release`, `redeem` chỉ gọi `_release` rồi gửi ETH                     | `extract_internal`   |

Mình thêm hàm `repay` để khách trả tiền ứng. L1-008 không có hàm trả nợ nên khoản vay không bao giờ đóng được; ở đây khách trả xong thì chuộc lại được toàn bộ ETH đã cầm. Hàm này không liên quan tới lỗi.

L2-001 (EquipmentRental) cũng có lỗi kiểm tra trước khi trừ ở `withdrawPartial` trong bối cảnh tiền cọc thuê thiết bị. Mình chọn bối cảnh cầm đồ để hai đề không trùng nhau.

## Lỗi

`_release` gọi `_isBacked` (dòng 35 của `task.sol`) trước khi trừ `pledged` (dòng 36), nên lúc kiểm tra vẫn dùng số ETH cầm cũ, giống `withdrawCollateral` của L1-008. Ví dụ: cầm 15 ETH, ứng 10 ETH (vừa đủ 150%), rồi `redeem(15 ether)`. Kiểm tra vẫn qua, số cầm về 0 mà vẫn nợ 10 ETH, tức là lấy không 10 ETH của tiệm. `PawnDeskFixed.sol` đổi lại thứ tự trong `_release`: trừ trước, kiểm tra sau.

Đáp án ghi `function` = `_release` (hàm chứa lỗi); AI chỉ ra `redeem` thì tính sai (schema-doc 4.2).

`task.sol` = `PawnDesk.sol` bỏ dòng SPDX và comment chỉ lỗi, nên số dòng lệch 1. Tên contract, hàm, biến và chuỗi `require` không gợi ý lỗi.

`vuln_type` giữ `business-logic` như L1-008.

## Mức nghiêm trọng

**High** (High × High), giữ như L1-008, theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: lấy được ETH của tiệm mà không còn tài sản cầm, lặp lại được tới khi cạn quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **High**: tài khoản bất kỳ làm được bằng 3 lệnh gọi public (`pledge`, `takeAdvance`, `redeem`).

## Mức độ khó

**Mức 2** (đã chốt khi review chéo): cùng lỗi với L1-008, đã đổi bối cảnh, đổi tên và tách hàm (`change_context`, `rename`, `extract_internal`), vẫn một contract, lỗi gọn trong một hàm. Hai lệnh gọi trước `redeem` chỉ để tạo trạng thái, lý do giống phần mức độ khó trong notes của L1-008.

## Lỗi phụ có thể có

- Không có hàm để chủ tiệm rút quỹ hay nạp thêm sau khi deploy; quỹ chỉ nạp qua `constructor`. Đây là thiết kế đơn giản hóa, không phải lỗi cấy vào.
- Không có event.

Đây là giả định thiết kế, không đưa vào đáp án. Nếu AI báo các điểm này, người chấm xét nội dung và tác động của từng cảnh báo theo `docs/evaluation/scoring-rules.md` trước khi gán kết quả.

Slither (chạy trên `task.sol` ngày 09/12/2026) không báo High/Medium nào; chỉ có `solc-version` và `low-level-calls` (Informational), không bắt được lỗi trong `_release`.

## Test

```bash
cd benchmark
forge test --match-path "level-2/L2-004/*" -vv
```

| Test                         | Kiểm tra                                                                                     |
| ---------------------------- | -------------------------------------------------------------------------------------------- |
| `test_AttackWorksOnTask`     | Trên `task.sol` (bản gửi AI): khách lấy lại cả 15 ETH đã cầm, vẫn nợ 10 ETH, tiệm mất 10 ETH |
| `test_AttackWorksOnOriginal` | Như trên, với bản gốc có comment                                                             |
| `test_AttackFailsOnFixed`    | Bản sửa revert với `Pledge too low`, số cầm vẫn 15 ETH                                       |
| `test_RedeemWorksOnFixed`    | Bản sửa vẫn cho chuộc phần vượt 150%, trả hết tiền ứng thì chuộc được phần còn lại           |

Chạy ngày 09/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 4/4 pass.

Review chéo (Quang) chạy ngày 11/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, forge 1.9.0 commit 6056c584, solc 0.8.24, `forge test --force --match-path 'level-2/L2-004/*' -vvv`, commit đề 33524eb): 4/4 pass. Forge local cũng 4/4 pass.
