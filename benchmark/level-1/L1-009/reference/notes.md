# L1-009 - EquipmentRental

Đề gốc Mức 1, chuyển từ [bài cuối tuần 2 của Quang](https://github.com/hnaht277/hcmus-graduation-k23/tree/09788617e6cb682946ab7007633392c54e1f5b94/learning/week02/quang/bai-tap-contract) (commit `0978861`). Trạng thái `official`, Khang đã review chéo ở [SCRUM-64](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-64). Ticket: [SCRUM-60](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-60).

## Lịch sử

Package này trước đây được đăng ký là `L2-001` (commit `5260a31`, review chéo và lên `official` ở SCRUM-33, commit `53dd0c6`). Nhưng `L2-001` khi đó là code gốc của bài tập, `origin_task_id: null`, `transformations: []`, tức là chưa biến đổi gì để thành Mức 2. Khi sửa `L2-001` theo ranh giới Mức 2 đã chốt với người hướng dẫn (đổi bối cảnh nghiệp vụ, giữ nguyên logic nghiệp vụ, tham khảo L2-002), code gốc được tách thành đề `L1-009` để `L2-001` có `origin_task_id` trỏ về một đề gốc có thật (`answer-schema-and-severity-matrix.md` mục 3.5).

So với `L2-001` cũ: code, đáp án (5 lỗi, số dòng), mô tả và 16 test giữ nguyên; chỉ đổi `task_id`, `difficulty` = 1, `status` = `draft`, bỏ `reviewer` chờ người review mới. `created_at` giữ 2026-12-01 vì code đã có từ commit `5260a31`.

Nguồn ở commit `0978861`: `src/EquipmentRentalVulnerable.sol`, `src/EquipmentRentalFixed.sol`, `src/IRentalToken.sol`, `test/EquipmentRental.t.sol`, `test/helpers/RentalTestHelpers.sol`. `task.sol` gộp interface và contract vào một file, bỏ comment và SPDX, dùng tên `EquipmentRental`. Số dòng đáp án tính trên `task.sol`.

## Mức độ khó

Mức 1: code gốc của bài tập, mỗi lỗi nằm gọn trong một hàm; các lời gọi khác trong kịch bản V1, V5 chỉ dựng trạng thái (cùng lý do Khang đã ghi khi review ngày 05/12/2026).

## Mức nghiêm trọng

Giữ như kết luận review ngày 05/12/2026: V1 High (High × High), V3 và V5 Medium, V2 và V4 Low vì `quoteDiscount` chỉ là view tham khảo, không booking nào dùng. `task_severity` = High.

## Test

`EquipmentRental.t.sol` có 16 test: mỗi lỗi có một test trên `../task.sol`, một trên `EquipmentRentalVulnerable.sol`, một trên `EquipmentRentalFixed.sol`, thêm `test_Fixed_NormalRentalLifecycle` cho luồng hợp lệ của bản sửa.

| Lỗi | Bản task và bản gốc                                           | Bản sửa                                                  |
| --- | ------------------------------------------------------------- | -------------------------------------------------------- |
| V1  | Callback của người nhận rút sạch 11 ETH, cọc của Alice mất bảo chứng | Cùng callback chỉ nhận lại 1 ETH, Alice rút đủ 10 ETH    |
| V2  | Người ngoài đặt giảm giá 100%                                 | Revert `Not owner`, giảm giá giữ 15%                     |
| V3  | Token trả `false` vẫn sinh credit, đặt thiết bị không trả tiền | Revert `Token payment failed`, không đặt được            |
| V4  | Báo giá phí 999 với 15% ra 0                                  | Ra 149                                                   |
| V5  | Rút 3 ETH khi đang khóa 2 ETH                                  | Revert `Deposit is locked`, số dư giữ nguyên             |

```bash
cd benchmark
forge test --match-path "level-1/L1-009/*" -vv
```

Kết quả đã chạy trên package cũ: ngày 05/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 16/16 pass (khi còn là `L2-001`).

Tác giả chạy lại ngày 23/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-1/L1-009/*'`) sau khi chuyển mã: 16/16 pass.

Review chéo (Khang) ngày 24/12/2026, trên commit a806484: đạt checklist mục 3.6 và đủ các test ở mục 5.1. `task.sol` và `description.md` giống hệt bản `L2-001` cũ đã `official` ngày 05/12/2026. `answer_key.json` pass JSON Schema và các ràng buộc mục 3.5. Slither báo V1, V3 (High) và V4 (Medium), không báo V2, V5; ngoài 5 lỗi trong đáp án chỉ có cảnh báo Low/Informational.

Chạy ngày 24/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-1/L1-009/*'`, commit đề a806484): 16/16 pass.
