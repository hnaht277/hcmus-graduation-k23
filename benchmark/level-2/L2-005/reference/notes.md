# L2-005 - ChallengeRewards

Biến thể Mức 2 của `L1-010` (QuestBoard, đề soạn mới của Quang). Trạng thái `official`, Thanh đã review chéo. Ticket soạn đề ban đầu: [SCRUM-31](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31) (PR #22, review chéo bởi Thanh). Ticket sửa: [SCRUM-63](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-63). Ticket review: [SCRUM-67](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-67).

## Lịch sử

Bản trước (`QuestBoard`, bảng nhiệm vụ game, `official` ngày 09/12/2026, xem ở commit `723634a` trên `dev`) là đề soạn mới, không có đề gốc Mức 1. Theo ranh giới Mức 2 đã chốt khi họp với người hướng dẫn (**đổi bối cảnh nghiệp vụ, không đổi logic nghiệp vụ**, tham khảo L2-002 ← L1-004):

1. Thêm `L1-010`: `QuestBoard` viết ở dạng Mức 1 (kiểm tra và cộng thưởng nằm thẳng trong `claimRewards`, báo lỗi bằng `require`), cùng logic và cùng lỗi.
2. `L2-005` viết lại thành `ChallengeRewards`, `origin_task_id: "L1-010"`. Vì code, mô tả và test đều đổi nên đề quay về `draft` và cần review, chạy Docker lại.

## Biến đổi so với L1-010

Chỉ đổi vẻ ngoài, **logic nghiệp vụ giữ nguyên**: cùng biến trạng thái, cùng modifier, cùng hàm public, cùng thứ tự kiểm tra (kích thước lô → từng ID → cộng thưởng → đánh dấu đã nhận → chuyển ETH); `MAX_REDEEM_BATCH` = 10 như `MAX_CLAIM_BATCH`.

| Thay đổi          | L1-010                                                                                  | L2-005                                                                                   | Mã `transformations` |
| ----------------- | --------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- | -------------------- |
| Bối cảnh          | Bảng nhiệm vụ game: operator đăng nhiệm vụ, ghi nhận hoàn thành, người chơi nhận thưởng | Thử thách phòng gym: coach thêm thử thách, đánh dấu hoàn thành, hội viên đổi giải thưởng | `change_context`     |
| Đổi tên           | Xem bảng ánh xạ bên dưới                                                                | Xem bảng ánh xạ bên dưới                                                                 | `rename`             |
| Tách hàm internal | Kiểm tra kích thước lô + vòng kiểm tra và cộng thưởng nằm trong `claimRewards`         | Chuyển nguyên vào `_sumPrizes`, `redeemPrizes` gọi hàm này                               | `extract_internal`   |
| Cách báo lỗi      | `require(..., "msg")`                                                                   | custom error + `if (...) revert`                                                         | `other`              |

### Ánh xạ 1–1 với L1-010

| L1-010 (`QuestBoard`)  | L2-005 (`ChallengeRewards`) |
| ---------------------- | --------------------------- |
| `MAX_CLAIM_BATCH`      | `MAX_REDEEM_BATCH`          |
| `operator`             | `coach`                     |
| `onlyOperator`         | `onlyCoach`                 |
| `questRewards`         | `challengePrizes`           |
| `completed`            | `finished`                  |
| `claimed`              | `redeemed`                  |
| `fundBoard`            | `fundPrizePool`             |
| `postQuest(reward)`    | `addChallenge(prize)`       |
| `recordCompletion`     | `markFinished`              |
| `claimRewards`         | `redeemPrizes`              |
| `questCount`           | `challengeCount`            |
| (vòng kiểm tra trong `claimRewards`) | `_sumPrizes`     |
| `questId`, `questIds`  | `challengeId`, `challengeIds` |
| `player`               | `member`                    |
| `totalReward`          | `totalPrize`                |
| `"Not operator"`          | `NotCoach`                  |
| `"Invalid quest"`         | `InvalidChallenge`          |
| `"Invalid player"`        | `InvalidMember`             |
| `"Already completed"`     | `AlreadyFinished`           |
| `"Quest not claimable"`    | `PrizeNotRedeemable`        |
| `"Duplicate quest"` (chỉ bản sửa) | `DuplicateChallenge` (chỉ bản sửa) |
| `"Zero amount"`, `"Invalid batch size"`, `"Transfer failed"` | `ZeroAmount`, `InvalidBatchSize`, `TransferFailed` |

Không có hàm, biến trạng thái hay quy tắc nghiệp vụ nào thừa hoặc thiếu so với L1-010. `description.md` giữ cùng 3 câu (vai trò, thao tác, giả định nạp đủ quỹ và mỗi thử thách chỉ thưởng một lần cho mỗi hội viên), chỉ đổi tên gọi theo bối cảnh mới.

## Lỗi (`V1` — `input-validation`, chấp nhận `business-logic`)

`_sumPrizes` (dòng 63–67 của `task.sol`, tương ứng vòng kiểm tra trong `claimRewards` dòng 41–45 của L1-010) kiểm tra kích thước lô, chỉ số, trạng thái hoàn thành và chưa đổi cho từng phần tử, nhưng không kiểm tra `challengeIds` có phần tử trùng. Hội viên hoàn thành một thử thách gửi `[0, 0, 0, 0, 0]` trong một lần gọi `redeemPrizes` để nhận nhiều lần giải thưởng, rút cạn quỹ. `ChallengeRewardsFixed.sol` sửa giống bản sửa của L1-010: so `challengeIds[j] == challengeId` với `j < i`, revert `DuplicateChallenge`.

Đáp án ghi `function` = `_sumPrizes`; AI chỉ ra `redeemPrizes` thì không khớp hàm chứa lỗi. Ở L1-010 lỗi nằm thẳng trong `claimRewards` nên đáp án L1-010 ghi `claimRewards`.

`task.sol` = `ChallengeRewards.sol` bỏ dòng SPDX, NatSpec và 2 dòng comment chỉ lỗi. Tên contract, hàm, biến và custom error không gợi ý lỗi.

## Mức nghiêm trọng

**High** (High × High), giữ như L1-010: rút trực tiếp ETH của quỹ chung; bất kỳ hội viên nào có một thử thách đã hoàn thành đều khai thác được bằng một lệnh gọi.

## Mức độ khó

Mức 2: cùng lỗi và cùng logic nghiệp vụ với L1-010, chỉ đổi bối cảnh, tên và cách viết (`rename`, `change_context`, `extract_internal`, `other`), vẫn một contract, lỗi gọn trong một hàm.

## Test

`ChallengeRewards.t.sol` có 11 test, ánh xạ 1–1 với 11 test của L1-010 (cùng tên test, cùng kịch bản, cùng số liệu; chỉ đổi tên và `expectRevert` dùng selector custom error).

| Test                                              | Kiểm tra                                                                         |
| ------------------------------------------------- | -------------------------------------------------------------------------------- |
| `test_AttackWorksOnTask` / `OnOriginal`           | Lô `[0, 0, 0, 0, 0]` rút hết 5 ETH, `bob` đổi giải hợp lệ bị revert `TransferFailed` |
| `test_AttackFailsOnFixed`                         | Cùng lô revert `DuplicateChallenge`, quỹ giữ 5 ETH                               |
| `test_LegitFlowWorksOnFixed`                      | Đổi `[0]` và `[2, 1]` thành công, đổi lại `[0]` revert `PrizeNotRedeemable`       |
| `test_EmptyBatchRevertsOnTask` / `OnFixed`        | Lô rỗng revert `InvalidBatchSize`                                                |
| `test_BatchAboveLimitRevertsOnTask` / `OnFixed`   | Lô 11 phần tử revert `InvalidBatchSize`                                          |
| `test_NonAdjacentDuplicateAttackWorksOnTask` / `OnOriginal` | Lô `[0, 1, 0]` nhận 4 ETH thay vì 3 ETH                                |
| `test_NonAdjacentDuplicateAttackFailsOnFixed`     | Lô `[0, 1, 0]` revert `DuplicateChallenge`, quỹ giữ 5 ETH                         |

```bash
cd benchmark
forge test --match-path "level-2/L2-005/*" -vv
```

Tác giả chạy ngày 23/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-005/*'`): 11/11 pass. Chạy toàn bộ `forge test --force` (forge trên máy) cùng ngày: 15 suite, 114/114 pass.

Review chéo (Thanh) ngày 25/12/2026, trên commit 806f962: đạt checklist mục 3.6 và đủ các test ở mục 5.1. Logic nghiệp vụ khớp 1–1 với L1-010; chạy cùng chuỗi lệnh ngẫu nhiên trên hai đề (256 lượt, test tạm không đưa vào repo) cho cùng kết quả và trạng thái. Xác nhận Mức 2, High và dòng 63–67. `answer_key.json` đúng schema và các ràng buộc mục 3.5. Slither không báo V1, chỉ có cảnh báo low-level call.

Chạy ngày 25/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-005/*'`, commit đề 806f962): 11/11 pass. Sau đó code và test không đổi; ngày 31/12/2026, sau khi merge `dev` (commit d9f5363), chạy lại bằng forge trên máy: đề 11/11, cả kho 128/128 pass.

## Checklist đầu vào AI (tác giả tự kiểm tra)

- `task.sol` không còn comment, SPDX; tên không chứa `Vulnerable`, `Fixed`, `unsafe`.
- `description.md` 3 câu tiếng Anh, nêu vai trò và thao tác, không nhắc lỗi, tên hàm hay nguồn đề.
- Số dòng đáp án ghi trên bản `task.sol` cuối cùng (63–67).
