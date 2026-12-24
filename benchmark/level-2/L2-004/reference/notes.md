# L2-004 - PawnDesk

Biến thể Mức 2 của `L1-008` (MiniLending, chuyển từ Lab 5). Trạng thái `official`: đề đã sửa ở [SCRUM-62](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-62), Quang đã review lại ở [SCRUM-66](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-66). Bản đầu soạn ở [SCRUM-29](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-29).

Đề gốc: [`benchmark/level-1/L1-008/task.sol`](../../../level-1/L1-008/task.sol), commit `f2b7fe5` ([SCRUM-24](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-24)).

## Biến đổi so với L1-008

Đề chỉ đổi bối cảnh, tên và cách viết code, **logic nghiệp vụ giữ nguyên** như L1-008. Cách làm theo `L2-002`.

| Thay đổi          | L1-008                                                 | L2-004                                                         | Mã `transformations` |
| ----------------- | ------------------------------------------------------ | -------------------------------------------------------------- | -------------------- |
| Bối cảnh          | Pool cho vay ETH có thế chấp                           | Tiệm cầm đồ ETH: cầm ETH, nhận tiền ứng, chuộc lại ETH đã cầm  | `change_context`     |
| Đổi tên           | Xem bảng ánh xạ bên dưới                               | Xem bảng ánh xạ bên dưới                                       | `rename`             |
| Tách hàm internal | Kiểm tra + trừ thế chấp nằm trong `withdrawCollateral` | Chuyển vào `_release`, `redeem` chỉ gọi `_release` rồi gửi ETH | `extract_internal`   |

### Ánh xạ 1-1 với L1-008

| L1-008 (`MiniLending`)       | L2-004 (`PawnDesk`)                             |
| ---------------------------- | ----------------------------------------------- |
| `COLLATERAL_RATIO` (150)     | `PLEDGE_RATIO` (150)                            |
| `collateral`                 | `pledged`                                       |
| `debt`                       | `advanced`                                      |
| `constructor` nạp quỹ        | `constructor` nạp quỹ                           |
| `depositCollateral`          | `pledge`                                        |
| `borrow(amount)`             | `takeAdvance(amount)`                           |
| `withdrawCollateral(amount)` | `redeem(amount)` + `_release(customer, amount)` |
| `_isHealthy`                 | `_isBacked`                                     |
| `"Not enough collateral"`    | `"Not enough pledged"`                          |
| `"Position not healthy"`     | `"Pledge too low"`                              |
| `"Transfer failed"`          | `"Transfer failed"`                             |

Không có hàm public, biến trạng thái hay quy tắc nghiệp vụ nào thừa hoặc thiếu so với L1-008. `description.md` nêu cùng quy tắc 150%, chỉ đổi tên gọi theo bối cảnh mới. Test `testFuzz_SameBehaviorAsL1008` chạy cùng một chuỗi thao tác trên hai file `task.sol` và so kết quả.

### Sửa ở SCRUM-62

- Bỏ hàm `repay`. L1-008 không có chức năng trả nợ, nên `repay` là quy tắc nghiệp vụ mới và vượt ranh giới Mức 2. Khoản ứng không đóng được là thiếu sót sẵn có của L1-008, đề giữ nguyên.
- `takeAdvance` báo `"Not enough pledged"` thay cho `"Pledge too low"`, để chuỗi `require` ghép 1-1 với L1-008.
- `description.md` bỏ phần trả tiền ứng và ghi rõ tiền ứng là ETH.
- Lỗi vẫn nằm trong `_release`, số dòng trong đáp án đổi từ 35-36 thành 30-31. Loại lỗi, mức nghiêm trọng và kịch bản khai thác không đổi.

EquipmentRental (`L2-001`, chuyển thành `L1-009` ở PR #38) cũng có lỗi kiểm tra trước khi trừ ở `withdrawPartial` trong bối cảnh tiền cọc thuê thiết bị. Mình chọn bối cảnh cầm đồ để hai đề không trùng nhau.

## Lỗi

`_release` gọi `_isBacked` (dòng 30 của `task.sol`) trước khi trừ `pledged` (dòng 31), nên lúc kiểm tra vẫn dùng số ETH cầm cũ, giống `withdrawCollateral` của L1-008. Ví dụ: cầm 15 ETH, ứng 10 ETH (vừa đủ 150%), rồi `redeem(15 ether)`. Kiểm tra vẫn qua, số cầm về 0 mà vẫn nợ 10 ETH, tức là lấy không 10 ETH của tiệm. `PawnDeskFixed.sol` đổi lại thứ tự trong `_release`: trừ trước, kiểm tra sau.

Đáp án ghi `function` = `_release` (hàm chứa lỗi); AI chỉ ra `redeem` thì tính sai (schema-doc 4.2).

`task.sol` = `PawnDesk.sol` bỏ dòng SPDX và comment chỉ lỗi, nên số dòng lệch 1. Tên contract, hàm, biến và chuỗi `require` không gợi ý lỗi.

`vuln_type` giữ `business-logic` như L1-008.

## Mức nghiêm trọng

**High** (High × High), giữ như L1-008, theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: lấy được ETH của tiệm mà không còn tài sản cầm, lặp lại được tới khi cạn quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **High**: tài khoản bất kỳ làm được bằng 3 lệnh gọi public (`pledge`, `takeAdvance`, `redeem`).

## Mức độ khó

**Mức 2** (đã chốt lại khi review chéo bản sửa SCRUM-62): cùng lỗi và cùng logic nghiệp vụ với L1-008, chỉ đổi bối cảnh, đổi tên và tách hàm (`change_context`, `rename`, `extract_internal`), vẫn một contract, lỗi gọn trong một hàm. Hai lệnh gọi trước `redeem` chỉ để tạo trạng thái, lý do giống phần mức độ khó trong notes của L1-008.

## Lỗi phụ có thể có

- Không có hàm trả tiền ứng nên khoản ứng không bao giờ đóng được, giống L1-008.
- Không có hàm để chủ tiệm rút quỹ hay nạp thêm sau khi deploy; quỹ chỉ nạp qua `constructor`. Đây là thiết kế đơn giản hóa, không phải lỗi cấy vào.
- Không có event.

Đây là giả định thiết kế, không đưa vào đáp án. Nếu AI báo các điểm này, người chấm xét nội dung và tác động của từng cảnh báo theo `docs/evaluation/scoring-rules.md` trước khi gán kết quả.

Slither (chạy trên `task.sol` ngày 23/12/2026) không báo High/Medium nào; chỉ có `solc-version` và `low-level-calls` (Informational), không bắt được lỗi trong `_release`.

## Test

```bash
cd benchmark
forge test --match-path "level-2/L2-004/*" -vv
```

| Test                           | Kiểm tra                                                                                     |
| ------------------------------ | -------------------------------------------------------------------------------------------- |
| `test_AttackWorksOnTask`       | Trên `task.sol` (bản gửi AI): khách lấy lại cả 15 ETH đã cầm, vẫn nợ 10 ETH, tiệm mất 10 ETH |
| `test_AttackWorksOnOriginal`   | Như trên, với bản gốc có comment                                                             |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `Pledge too low`, số cầm vẫn 15 ETH                                       |
| `test_RedeemWorksOnFixed`      | Bản sửa vẫn cho chuộc phần vượt 150%                                                         |
| `testFuzz_SameBehaviorAsL1008` | Cùng chuỗi cầm, ứng, chuộc trên `task.sol` của L1-008 và L2-004 cho cùng kết quả và số dư    |

Bản sửa SCRUM-62, chạy ngày 23/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, forge 1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-004/*' -vv`): 5/5 pass. Đây là lần chạy của người soạn.

Review lại (Quang) ngày 24/12/2026: đạt checklist mục 3.6 và đủ các test ở mục 5.1. Chạy trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-004/*' -vv`, commit đề 1d7ff26): 5/5 pass. Forge local (1.9.0) cũng 5/5 pass.

`PawnDesk.t.sol` import `L1-008/task.sol` để so hành vi, nên khi L1-008 đổi code hoặc đổi mã thì phải chạy lại test của L2-004.

Kết quả của bản cũ (còn hàm `repay`), không còn hiệu lực cho bản hiện tại:

- Chạy ngày 09/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 4/4 pass.
- Review chéo (Quang) chạy ngày 11/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, forge 1.9.0 commit 6056c584, solc 0.8.24, `forge test --force --match-path 'level-2/L2-004/*' -vvv`, commit đề 33524eb): 4/4 pass. Forge local cũng 4/4 pass.
