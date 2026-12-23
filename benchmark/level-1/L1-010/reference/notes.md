# L1-010 - QuestBoard

Đề gốc Mức 1, soạn mới hoàn toàn (`source: "new_task"`, `origin_task_id: null`, `transformations: []`). Tác giả: Quang. Trạng thái `draft`, chờ review chéo. Ticket: [SCRUM-60](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-60).

## Lịch sử

Package này trước đây được đăng ký là `L2-005` (ticket [SCRUM-31](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31), PR #22, review chéo bởi Thanh). `L2-005` khi đó là đề soạn mới, `origin_task_id: null`, `transformations: []`, tức là không biến đổi từ đề Mức 1 nào. Khi sửa `L2-005` theo ranh giới Mức 2 đã chốt với người hướng dẫn (đổi bối cảnh nghiệp vụ, giữ nguyên logic nghiệp vụ, tham khảo L2-002, làm giống L2-001 ← L1-009), code gốc được chuyển nguyên thành đề `L1-010` để `L2-005` có `origin_task_id` trỏ về một đề gốc có thật (`answer-schema-and-severity-matrix.md` mục 3.5).

So với `L2-005` cũ: code, đáp án (số dòng 63–67), mô tả và 11 test giữ nguyên; chỉ đổi `task_id`, `difficulty` = 1, `status` = `draft`, `created_at`, bỏ `reviewer` chờ người review mới. Các mục bên dưới giữ nguyên từ notes cũ của `L2-005` để giữ lịch sử soạn và review; chỗ ghi `level-2/L2-005` trong lệnh test nay là `level-1/L1-010`.

Lưu ý cho người review: code gốc đã tách bước kiểm tra sang hàm internal `_quoteBatchReward` (vốn được thiết kế theo phong cách Mức 2). Cần xác nhận cách đặt đề này ở Mức 1 là chấp nhận được; lỗi vẫn gọn trong một hàm của một contract và khai thác bằng một lệnh gọi.

## Thiết kế (ghi chú gốc khi còn là L2-005)

Đây là đề gốc viết mới (không biến đổi từ một đề L1 cụ thể nên `origin_task_id: null` và `transformations: []`), nhưng vẫn thiết kế đúng phong cách và ranh giới Mức 2:

| Tiêu chí Mức 2 | Cách thể hiện trong `QuestBoard` |
| --- | --- |
| Bối cảnh nghiệp vụ mới, tên trung tính | Bảng nhiệm vụ thưởng ETH trong game (`QuestBoard`, `operator`, `fundBoard`, `postQuest`, `recordCompletion`, `claimRewards`, `_quoteBatchReward`) |
| Ẩn lỗi qua cấu trúc hàm | Tách bước kiểm tra đầu vào và tính tổng thưởng lô nhiệm vụ sang hàm `internal view` `_quoteBatchReward` trước khi `claimRewards` đánh dấu `claimed` và chuyển ETH |
| Ranh giới 1 hàm / 1 contract | Lỗi nằm trọn trong `_quoteBatchReward` của 1 contract duy nhất; các lệnh của `operator` chỉ tạo trạng thái nghiệp vụ bình thường, người chơi khai thác chỉ bằng 1 lệnh gọi `claimRewards` (không phải kết hợp ≥ 2 hàm public có lỗi như Mức 3) |

## Lỗi (`V1` — `input-validation`)

Trong `_quoteBatchReward` (dòng 63–67 của `task.sol`), vòng lặp kiểm tra từng phần tử `questId = questIds[i]` đã thỏa `questId < questRewards.length`, `completed[questId][player] == true`, và `claimed[questId][player] == false`, rồi cộng dồn `totalReward += questRewards[questId]`. Tuy nhiên hàm **không kiểm tra các phần tử trong mảng tham số `questIds` có bị trùng nhau hay không**.

Vì `_quoteBatchReward` là hàm `view` chạy hoàn tất trước khi `claimRewards` ghi `claimed[questIds[i]][msg.sender] = true`, một người chơi chỉ hoàn thành 1 nhiệm vụ (ví dụ Quest `0` thưởng `1 ETH`) có thể gọi `claimRewards([0, 0, 0, 0, 0])` (tối đa `MAX_CLAIM_BATCH = 10` phần tử) để nhận gấp nhiều lần phần thưởng của cùng một nhiệm vụ, rút cạn ETH trong quỹ thưởng của các nhiệm vụ/người chơi khác.

- Đáp án ghi `function` = `"_quoteBatchReward"` (hàm trực tiếp thiếu kiểm tra tham số đầu vào `questIds`); nếu AI chỉ ra `claimRewards` thì không khớp hàm chứa lỗi.
- `vuln_type` gán `"input-validation"` theo nguyên nhân gốc (thiếu kiểm tra trùng phần tử trên tham số mảng `questIds`), kèm `"accepted_alt_types": ["business-logic"]` đã được bổ sung cho trường hợp model phân loại việc nhận trùng thưởng trong một lô là lỗi logic nghiệp vụ.
- `QuestBoardFixed.sol` sửa đúng nguyên nhân gốc trong `_quoteBatchReward`: kiểm tra `questIds[j] == questId` với `0 <= j < i` và revert `DuplicateQuest()`, vẫn cho phép nhận thưởng nhiều nhiệm vụ khác nhau theo thứ tự bất kỳ (ví dụ `[2, 1]`).

## Mức nghiêm trọng

**High** (`impact: High × likelihood: High → High`):

- `impact` **High**: đánh cắp trực tiếp ETH từ quỹ thưởng chung của contract (rút tới `MAX_CLAIM_BATCH` lần phần thưởng của 1 nhiệm vụ), khiến người chơi hợp lệ khác không rút được thưởng (`TransferFailed`).
- `likelihood` **High**: bất kỳ người chơi nào có một nhiệm vụ đã hoàn thành đều khai thác được ngay chỉ bằng một lệnh gọi `claimRewards`.

## Rà soát lỗi phụ

- **Không có vòng lặp không giới hạn (DoS)**: kích thước lô nhận thưởng bị chặn bởi `MAX_CLAIM_BATCH = 10`; mảng `questRewards` chỉ truy cập theo chỉ số `O(1)`, không bao giờ duyệt toàn mảng.
- **Không có reentrancy**: `claimRewards` cập nhật toàn bộ `claimed[questIds[i]][msg.sender] = true` trước khi gọi `msg.sender.call{value: totalReward}("")` (đúng mẫu Checks-Effects-Interactions).
- **Kiểm tra đầu vào và quyền trên các hàm quản trị**: `fundBoard`, `postQuest`, `recordCompletion` đều có `onlyOperator`, kiểm tra `msg.value > 0`, `reward > 0`, `questId < questRewards.length`, `player != address(0)`, và `!completed[questId][player]`.
- **Các điểm đơn giản hóa thiết kế (tối đa Low/Informational, không đưa vào đáp án)**: không khai báo event; không có hàm cho `operator` rút lại ETH hoặc sửa nhiệm vụ đã đăng; `operator` được tin cậy trong việc nạp đủ quỹ qua `constructor` / `fundBoard`.

## Test & Kiểm chứng

```bash
cd benchmark
forge test --match-path "level-1/L1-010/*" -vvv
```

| Test | Kiểm tra |
| --- | --- |
| `test_AttackWorksOnTask` | Trên `task.sol`: `attacker` chỉ hoàn thành Quest 0 (`1 ETH`) nhưng gửi `[0, 0, 0, 0, 0]` rút hết `5 ETH` của quỹ, khiến `bob` gọi nhận thưởng hợp lệ bị revert `TransferFailed` |
| `test_AttackWorksOnOriginal` | Tương tự trên bản tham chiếu `reference/QuestBoard.sol` |
| `test_AttackFailsOnFixed` | Trên `QuestBoardFixed.sol`: cùng lô `[0, 0, 0, 0, 0]` bị revert `DuplicateQuest`, số dư quỹ vẫn giữ nguyên `5 ETH` và `claimed(0, attacker)` vẫn là `false` |
| `test_LegitFlowWorksOnFixed` | Trên `QuestBoardFixed.sol`: nhận thưởng đơn `[0]` và nhận thưởng lô không sắp xếp `[2, 1]` hoạt động bình thường; gọi nhận lại `[0]` lần hai bị revert `QuestNotClaimable` |
| `test_EmptyBatchRevertsOnTask` | Trên `task.sol`: lô rỗng `[]` bị revert `InvalidBatchSize` |
| `test_EmptyBatchRevertsOnFixed` | Trên `QuestBoardFixed.sol`: lô rỗng `[]` bị revert `InvalidBatchSize` |
| `test_BatchAboveLimitRevertsOnTask` | Trên `task.sol`: lô 11 phần tử (`MAX_CLAIM_BATCH + 1`) bị revert `InvalidBatchSize` |
| `test_BatchAboveLimitRevertsOnFixed` | Trên `QuestBoardFixed.sol`: lô 11 phần tử (`MAX_CLAIM_BATCH + 1`) bị revert `InvalidBatchSize` trước bước kiểm tra trùng hoặc điều kiện nhận thưởng |
| `test_NonAdjacentDuplicateAttackWorksOnTask` | Trên `task.sol`: `attacker` hoàn thành Quest 0 (`1 ETH`) và Quest 1 (`2 ETH`), gửi lô trùng không liền nhau `[0, 1, 0]` rút được `4 ETH` (hơn `1 ETH` so với mức hợp lệ `3 ETH`), quỹ còn `1 ETH` |
| `test_NonAdjacentDuplicateAttackWorksOnOriginal` | Tương tự kịch bản trùng không liền nhau `[0, 1, 0]` trên bản tham chiếu `reference/QuestBoard.sol` |
| `test_NonAdjacentDuplicateAttackFailsOnFixed` | Trên `QuestBoardFixed.sol`: lô trùng không liền nhau `[0, 1, 0]` bị revert `DuplicateQuest`, số dư quỹ giữ nguyên `5 ETH` và số dư `attacker` vẫn là `0` |

Người soạn tự chạy ngày 09/12/2026 trên Ubuntu (WSL), forge + solc 0.8.24: `level-2/L2-005` 4/4 pass; toàn kho Mức 1–3 80/80 pass.
Người soạn tự chạy ngày 09/12/2026 trong Docker trên Ubuntu (WSL) (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `--force`): 4/4 pass.

## Review chéo và nghiệm thu

- Người review: Thanh. Phiên bản được review: `df33e78d435f330e79ab9c51741ad72198c8c878` (PR #22).
- Checklist review chéo đạt: cấu trúc package, JSON Schema và các ràng buộc metadata, bản gốc tương đương `task.sol` sau khi bỏ comment, mô tả chức năng trung tính, vị trí đáp án, ranh giới Mức 2 và ma trận severity. Qua rà soát tĩnh chưa phát hiện lỗi phụ bắt buộc sửa.
- Chạy ngày 09/12/2026 trong Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24): **4/4 pass**, theo xác nhận của Thanh trong phiên review. Log đầy đủ của lượt Thanh chạy chưa được đính kèm vào repo; đây là kết quả do người review xác nhận, không phải lượt chạy đủ 4 test do Codex trực tiếp thực hiện.
- Codex trực tiếp chạy lại trong Docker chuẩn với `--force`: compile thành công; `test_AttackFailsOnFixed` và `test_LegitFlowWorksOnFixed` **2/2 pass**, 0 failed. Không trực tiếp xác nhận hai test trên bản có lỗi hoặc kết quả toàn kho 80/80; kết quả 80/80 phía trên là báo cáo của tác giả.
- Căn cứ checklist review và xác nhận Docker của Thanh, hoàn tất hai bước `draft` → `reviewed` → `official` trong hồ sơ benchmark. Việc này không đồng nghĩa với GitHub Approve, merge PR hoặc đóng Jira.
- Góp ý tùy chọn, không chặn nghiệm thu: làm rõ giả định operator nạp đủ quỹ trong `description.md`; bổ sung test biên batch rỗng, vượt giới hạn và ID trùng không liền nhau.
- 10/12/2026: áp dụng góp ý tùy chọn của reviewer: làm rõ giả định operator nạp đủ quỹ trong `description.md` (vẫn 3 câu); thêm test biên batch rỗng, vượt `MAX_CLAIM_BATCH`, ID trùng không liền nhau. `task.sol` và `answer_key.json` không đổi. Do `description.md` (đầu vào AI) đã thay đổi sau khi `official`, cần reviewer xác nhận lại.
- Người soạn tự chạy ngày 10/12/2026 tại commit 62b1a40 trên Ubuntu (WSL): forge 11/11 pass; Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `--force`) 11/11 pass. Chờ reviewer xác nhận lại.
