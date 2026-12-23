# L2-005 - ChallengeRewards

Biến thể Mức 2 của `L1-010` (QuestBoard, đề soạn mới của Quang). Trạng thái `draft`, chờ review chéo. Ticket soạn đề ban đầu: [SCRUM-31](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31) (PR #22, review chéo bởi Thanh). Ticket sửa: [SCRUM-60](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-60).

## Lịch sử

Bản `L2-005` cũ (`QuestBoard`, `official` ngày 09/12/2026) là đề soạn mới, `origin_task_id: null`, `transformations: []`, nên không phải biến thể Mức 2 của đề nào. Theo ranh giới Mức 2 đã chốt khi họp với người hướng dẫn (**đổi bối cảnh nghiệp vụ, không đổi logic nghiệp vụ**, tham khảo L2-002), làm giống L2-001 ← L1-009:

1. Code gốc được giữ nguyên thành đề `L1-010`.
2. `L2-005` viết lại thành `ChallengeRewards` trỏ về `L1-010`. Vì code, mô tả và test đều đổi nên đề quay về `draft` và cần review, chạy Docker lại.

## Biến đổi so với L1-010

Chỉ đổi tên và bối cảnh, **logic nghiệp vụ giữ nguyên**: cùng biến trạng thái, cùng modifier, cùng hàm theo cùng thứ tự, cùng từng câu lệnh và cùng số dòng; `MAX_REDEEM_BATCH` = 10 như `MAX_CLAIM_BATCH`. Cách báo lỗi (custom error) và hàm internal đã có sẵn ở L1-010 nên không thêm `other` hay `extract_internal`.

| Thay đổi | L1-010                                                                  | L2-005                                                                          | Mã `transformations` |
| -------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------- | -------------------- |
| Bối cảnh | Bảng nhiệm vụ game: operator đăng nhiệm vụ, ghi nhận hoàn thành, người chơi nhận thưởng | Thử thách phòng gym: coach thêm thử thách, đánh dấu hoàn thành, hội viên đổi giải thưởng | `change_context`     |
| Đổi tên  | Xem bảng ánh xạ bên dưới                                                | Xem bảng ánh xạ bên dưới                                                        | `rename`             |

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
| `_quoteBatchReward`    | `_sumPrizes`                |
| `questId`, `questIds`  | `challengeId`, `challengeIds` |
| `player`               | `member`                    |
| `totalReward`          | `totalPrize`                |
| `NotOperator`          | `NotCoach`                  |
| `InvalidQuest`         | `InvalidChallenge`          |
| `InvalidPlayer`        | `InvalidMember`             |
| `AlreadyCompleted`     | `AlreadyFinished`           |
| `QuestNotClaimable`    | `PrizeNotRedeemable`        |
| `DuplicateQuest` (chỉ bản sửa) | `DuplicateChallenge` (chỉ bản sửa) |
| `ZeroAmount`, `InvalidBatchSize`, `TransferFailed` | giữ nguyên |

Không có hàm, biến trạng thái hay quy tắc nghiệp vụ nào thừa hoặc thiếu so với L1-010. `description.md` giữ cùng 3 câu (vai trò, thao tác, giả định nạp đủ quỹ và mỗi thử thách chỉ thưởng một lần cho mỗi hội viên), chỉ đổi tên gọi theo bối cảnh mới.

## Lỗi (`V1` — `input-validation`, chấp nhận `business-logic`)

`_sumPrizes` (dòng 63–67 của `task.sol`, giống `_quoteBatchReward` dòng 63–67 của L1-010) kiểm tra kích thước lô, chỉ số, trạng thái hoàn thành và chưa đổi cho từng phần tử, nhưng không kiểm tra `challengeIds` có phần tử trùng. Hội viên hoàn thành một thử thách gửi `[0, 0, 0, 0, 0]` trong một lần gọi `redeemPrizes` để nhận nhiều lần giải thưởng, rút cạn quỹ. `ChallengeRewardsFixed.sol` sửa giống bản sửa của L1-010: so `challengeIds[j] == challengeId` với `j < i`, revert `DuplicateChallenge`.

Đáp án ghi `function` = `_sumPrizes`; AI chỉ ra `redeemPrizes` thì không khớp hàm chứa lỗi (như L1-010).

`task.sol` = `ChallengeRewards.sol` bỏ dòng SPDX, NatSpec và 2 dòng comment chỉ lỗi. Tên contract, hàm, biến và custom error không gợi ý lỗi.

## Mức nghiêm trọng

**High** (High × High), giữ như L1-010: rút trực tiếp ETH của quỹ chung; bất kỳ hội viên nào có một thử thách đã hoàn thành đều khai thác được bằng một lệnh gọi.

## Mức độ khó

Mức 2: cùng lỗi và cùng logic nghiệp vụ với L1-010, chỉ đổi bối cảnh và tên (`rename`, `change_context`), vẫn một contract, lỗi gọn trong một hàm.

## Test

`ChallengeRewards.t.sol` có 11 test, ánh xạ 1–1 với 11 test của L1-010 (cùng tên test, cùng kịch bản, cùng số liệu; chỉ đổi tên contract, hàm và custom error).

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

Chưa chạy lại sau khi sửa. Ghi kết quả: `Chạy ngày <dd/mm/yyyy> trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 11/11 pass.`

## Checklist đầu vào AI (tác giả tự kiểm tra)

- `task.sol` không còn comment, SPDX; tên không chứa `Vulnerable`, `Fixed`, `unsafe`.
- `description.md` 3 câu tiếng Anh, nêu vai trò và thao tác, không nhắc lỗi, tên hàm hay nguồn đề.
- Số dòng đáp án ghi trên bản `task.sol` cuối cùng (63–67).
