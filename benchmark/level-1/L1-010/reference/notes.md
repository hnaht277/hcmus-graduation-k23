# L1-010 - QuestBoard

Đề gốc Mức 1 soạn mới (`source: "new_task"`, `origin_task_id: null`, `transformations: []`). Tác giả: Quang. Trạng thái `official`, Thanh đã review chéo. Ticket: [SCRUM-63](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-63). Ticket review: [SCRUM-67](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-67).

## Lịch sử

`L2-005` ban đầu (`QuestBoard`, ticket [SCRUM-31](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31), PR #22, Thanh review, xem ở commit `723634a` trên `dev`) là đề soạn mới, không có đề gốc Mức 1. Khi sửa `L2-005` theo ranh giới Mức 2 đã chốt với người hướng dẫn (đổi bối cảnh nghiệp vụ, giữ nguyên logic nghiệp vụ, tham khảo L2-002 ← L1-004), đề này được thêm làm đề gốc để `L2-005` có `origin_task_id` trỏ về một đề có thật (`answer-schema-and-severity-matrix.md` mục 3.5).

`L1-010` viết lại `QuestBoard` cũ ở dạng Mức 1, giữ nguyên logic nghiệp vụ và lỗi:

- Bước kiểm tra kích thước lô, vòng kiểm tra từng ID và cộng thưởng nằm thẳng trong `claimRewards` (bản cũ tách sang hàm internal `_quoteBatchReward`).
- Báo lỗi bằng `require(..., "msg")` thay cho custom error.
- Giữ bối cảnh game, tên hàm và biến trạng thái, modifier `onlyOperator`, `MAX_CLAIM_BATCH = 10` và thứ tự câu lệnh.

## Lỗi (`V1` — `input-validation`, chấp nhận `business-logic`)

`claimRewards` (dòng 41–45 của `task.sol`) kiểm tra từng `questId` còn trong phạm vi, đã hoàn thành và chưa nhận, rồi cộng `questRewards[questId]`, nhưng **không kiểm tra `questIds` có phần tử trùng**. Vì `claimed` chỉ được ghi sau vòng cộng, người chơi hoàn thành 1 nhiệm vụ gửi `[0, 0, 0, 0, 0]` để nhận 5 lần thưởng, rút cạn quỹ của người chơi khác. `QuestBoardFixed.sol` thêm vòng so `questIds[j] != questId` với `j < i`, revert `"Duplicate quest"`.

`task.sol` = `QuestBoard.sol` bỏ dòng SPDX, NatSpec và 2 dòng comment chỉ lỗi. Tên contract, hàm, biến và chuỗi `require` không gợi ý lỗi.

## Mức nghiêm trọng

**High** (High × High), giữ như kết luận review `L2-005` cũ: rút trực tiếp ETH của quỹ chung; bất kỳ người chơi nào có một nhiệm vụ đã hoàn thành đều khai thác được bằng một lệnh gọi `claimRewards`.

## Mức độ khó

Mức 1: lỗi nằm thẳng trong hàm public `claimRewards`, một contract, không tách hàm internal, khai thác bằng một lệnh gọi; các lệnh của `operator` chỉ dựng trạng thái.

## Lỗi phụ có thể có

Giữ như `L2-005` cũ: không event, operator không rút lại được ETH, giả định operator nạp đủ quỹ. Tối đa Low/Informational, không đưa vào đáp án.

## Test

`QuestBoard.t.sol` có 11 test, cùng tên, kịch bản và số liệu với 11 test của `L2-005` cũ; chỉ đổi `expectRevert` từ selector custom error sang chuỗi `require`.

| Test | Kiểm tra |
| --- | --- |
| `test_AttackWorksOnTask` / `OnOriginal` | Lô `[0, 0, 0, 0, 0]` rút hết 5 ETH, `bob` nhận thưởng hợp lệ bị revert `"Transfer failed"` |
| `test_AttackFailsOnFixed` | Cùng lô revert `"Duplicate quest"`, quỹ giữ 5 ETH |
| `test_LegitFlowWorksOnFixed` | Nhận `[0]` và `[2, 1]` thành công, nhận lại `[0]` revert `"Quest not claimable"` |
| `test_EmptyBatchRevertsOnTask` / `OnFixed` | Lô rỗng revert `"Invalid batch size"` |
| `test_BatchAboveLimitRevertsOnTask` / `OnFixed` | Lô 11 phần tử revert `"Invalid batch size"` |
| `test_NonAdjacentDuplicateAttackWorksOnTask` / `OnOriginal` | Lô `[0, 1, 0]` nhận 4 ETH thay vì 3 ETH |
| `test_NonAdjacentDuplicateAttackFailsOnFixed` | Lô `[0, 1, 0]` revert `"Duplicate quest"`, quỹ giữ 5 ETH |

```bash
cd benchmark
forge test --match-path "level-1/L1-010/*" -vv
```

Tác giả chạy ngày 23/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-1/L1-010/*'`): 11/11 pass. Chạy toàn bộ `forge test --force` (forge trên máy) cùng ngày: 15 suite, 114/114 pass.

Review chéo (Thanh) ngày 25/12/2026, trên commit 806f962: đạt checklist mục 3.6 và đủ các test ở mục 5.1. Xác nhận Mức 1, High và dòng 41–45. `answer_key.json` đúng schema và các ràng buộc mục 3.5. Slither không báo V1, chỉ có cảnh báo low-level call và biến `totalReward` chưa khởi tạo (báo nhầm, mặc định là 0).

Chạy ngày 25/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-1/L1-010/*'`, commit đề 806f962): 11/11 pass. Sau đó code và test không đổi; ngày 31/12/2026, sau khi merge `dev` (commit d9f5363), chạy lại bằng forge trên máy: đề 11/11, cả kho 128/128 pass.
