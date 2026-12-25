# L2-001 - RoomBooking

Biến thể Mức 2 của `L1-009` (EquipmentRental, [bài cuối tuần 2 của Quang](https://github.com/hnaht277/hcmus-graduation-k23/tree/09788617e6cb682946ab7007633392c54e1f5b94/learning/week02/quang/bai-tap-contract), commit `0978861`). Trạng thái `official`, Khang đã review chéo ở [SCRUM-64](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-64). Ticket soạn đề ban đầu: commit `5260a31`, review ở SCRUM-33 (commit `53dd0c6`). Ticket sửa: [SCRUM-60](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-60).

## Lịch sử

Bản `L2-001` cũ (`EquipmentRental`, `official` ngày 05/12/2026) chính là code gốc của bài tập, `origin_task_id: null`, `transformations: []`, nên chưa phải biến thể Mức 2. Theo ranh giới Mức 2 đã chốt khi họp với người hướng dẫn (**đổi bối cảnh nghiệp vụ, không đổi logic nghiệp vụ**, tham khảo L2-002):

1. Code gốc được giữ nguyên thành đề `L1-009`.
2. `L2-001` viết lại thành `RoomBooking` trỏ về `L1-009`. Vì code, đáp án và test đều đổi nên đề quay về `draft` và cần review, chạy Docker lại.

## Biến đổi so với L1-009

Chỉ đổi vẻ ngoài (tên, bối cảnh, cách báo lỗi), **logic nghiệp vụ giữ nguyên**: cùng biến trạng thái, cùng hàm public theo cùng thứ tự, cùng thứ tự câu lệnh trong từng hàm, cùng hằng số (phí 10 đơn vị token, giảm giá 1500 bps, mẫu số 10_000) và cùng 5 lỗi.

| Thay đổi       | L1-009                                                   | L2-001                                                                    | Mã `transformations` |
| -------------- | -------------------------------------------------------- | ------------------------------------------------------------------------- | -------------------- |
| Bối cảnh       | Cho thuê thiết bị: người thuê đặt cọc, mua credit thuê   | Co-working cho thuê phòng họp: thành viên nộp tiền bảo đảm, mua lượt đặt  | `change_context`     |
| Đổi tên        | Xem bảng ánh xạ bên dưới                                 | Xem bảng ánh xạ bên dưới                                                  | `rename`             |
| Cách báo lỗi   | `require(..., "msg")`                                    | custom error + `if (...) revert` (điều kiện đảo tương đương)              | `other`              |

Không dùng `extract_internal` như L2-002: giữ mỗi lỗi ở đúng hàm public tương ứng để không làm thay đổi cấu trúc.

### Ánh xạ 1–1 với L1-009

| L1-009 (`EquipmentRental`)                 | L2-001 (`RoomBooking`)                  |
| ------------------------------------------ | --------------------------------------- |
| `IRentalToken`                             | `IPassToken`                            |
| `owner`                                    | `manager`                               |
| `paymentToken`                             | `passToken`                             |
| `RENTAL_FEE`                               | `BOOKING_COST`                          |
| `discountBps`                              | `memberRateBps`                         |
| `deposits`                                 | `guarantees`                            |
| `locked`                                   | `held`                                  |
| `rentalCredits`                            | `passes`                                |
| `deposit()`                                | `addGuarantee()`                        |
| `buyRentalCredits(amount)`                 | `buyPasses(amount)`                     |
| `bookEquipment(securityDeposit)`           | `reserveRoom(holdAmount)`               |
| `returnEquipment(renter, securityDeposit)` | `checkOut(member, holdAmount)`          |
| `withdrawDeposit()`                        | `refundGuarantee()`                     |
| `withdrawPartial(amount)`                  | `withdrawGuarantee(amount)`             |
| `setDiscountBps(bps)`                      | `setMemberRateBps(bps)`                 |
| `quoteDiscount(fee)`                       | `quoteMemberDiscount(fee)`              |

| Chuỗi `require` L1-009                                         | Custom error L2-001     |
| -------------------------------------------------------------- | ----------------------- |
| `Zero token`                                                   | `ZeroAddress`           |
| `Zero deposit`, `Zero credits`, `Zero security deposit`        | `ZeroAmount`            |
| `Not owner`                                                    | `NotManager`            |
| `Insufficient credits`                                         | `NotEnoughPasses`       |
| `Insufficient deposit`                                         | `NotEnoughGuarantee`    |
| `Invalid release`                                              | `InvalidRelease`        |
| `No refundable deposit`                                        | `NothingToRefund`       |
| `Invalid amount`                                               | `InvalidAmount`         |
| `Deposit is locked`                                            | `GuaranteeHeld`         |
| `Discount too high`                                            | `RateTooHigh`           |
| `ETH transfer failed`                                          | `TransferFailed`        |
| `Token payment failed` (chỉ bản sửa)                           | `PassPaymentFailed` (chỉ bản sửa) |

Không có hàm, biến trạng thái hay quy tắc nghiệp vụ nào thừa hoặc thiếu so với L1-009. `description.md` nêu cùng các vai trò và thao tác, chỉ đổi tên gọi theo bối cảnh mới.

## Lỗi

Số dòng tính trên `task.sol`. `task.sol` = `RoomBooking.sol` gộp `IPassToken` vào cùng file, bỏ SPDX và mọi comment (gồm 5 dòng `BUG`). Tên contract, hàm, biến và custom error không gợi ý lỗi.

| Lỗi | Hàm                   | Dòng  | L1-009 tương ứng              | Mức                    |
| --- | --------------------- | ----- | ----------------------------- | ---------------------- |
| V1  | `refundGuarantee`     | 62–64 | `withdrawDeposit` 50–52       | High (High × High)     |
| V2  | `setMemberRateBps`    | 75–77 | `setDiscountBps` 63–65        | Low (Low × High)       |
| V3  | `buyPasses`           | 41–42 | `buyRentalCredits` 29–30      | Medium (Medium × Medium) |
| V4  | `quoteMemberDiscount` | 81    | `quoteDiscount` 69            | Low (Low × High)       |
| V5  | `withdrawGuarantee`   | 69–70 | `withdrawPartial` 57–58       | Medium (Medium × Medium) |

`impact`, `likelihood`, `severity` và `task_severity` (High) giữ nguyên như L1-009, theo kết luận review ngày 05/12/2026: V2 và V4 Low vì `quoteMemberDiscount` chỉ là view tham khảo, không lượt đặt nào dùng.

## Mức độ khó

Mức 2: cùng lỗi và cùng logic nghiệp vụ với L1-009, chỉ đổi bối cảnh, tên và cách báo lỗi (`rename`, `change_context`, `other`), vẫn một contract, mỗi lỗi gọn trong một hàm.

## Test

`RoomBooking.t.sol` có 16 test, ánh xạ 1–1 với 16 test của L1-009 (cùng kịch bản, cùng số liệu; chỉ đổi tên và `expectRevert` dùng selector custom error). Mỗi lỗi có một test trên `../task.sol`, một trên `RoomBooking.sol`, một trên `RoomBookingFixed.sol`; thêm `test_Fixed_NormalBookingLifecycle` cho luồng hợp lệ của bản sửa. Helper: `helpers/BookingTestHelpers.sol` (interface `IBooking`, token giả `BookingPassToken` có thể trả `false`, contract tấn công `RefundReentrantMember`).

| Lỗi | Bản task và bản gốc                                                     | Bản sửa                                                        |
| --- | ----------------------------------------------------------------------- | -------------------------------------------------------------- |
| V1  | Callback của người nhận rút sạch 11 ETH, tiền bảo đảm của Alice mất bảo chứng | Cùng callback chỉ nhận lại 1 ETH, Alice rút đủ 10 ETH          |
| V2  | Người ngoài đặt giảm giá 100%                                           | Revert `NotManager`, giảm giá giữ 15%                          |
| V3  | Token trả `false` vẫn sinh lượt đặt, đặt phòng không trả tiền           | Revert `PassPaymentFailed`, rồi `NotEnoughPasses` khi đặt      |
| V4  | Báo giá phí 999 với 15% ra 0                                            | Ra 149                                                         |
| V5  | Rút 3 ETH khi đang giữ 2 ETH                                            | Revert `GuaranteeHeld`, số dư giữ nguyên                       |

```bash
cd benchmark
forge test --match-path "level-2/L2-001/*" -vv
```

Tác giả chạy ngày 23/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-001/*'`): 16/16 pass. Chạy toàn bộ `forge test --force` cùng ngày: 15 suite, 119/119 pass, không trùng tên giữa các đề.

Review chéo (Khang) ngày 24/12/2026, trên commit a806484: đạt checklist mục 3.6 và đủ các test ở mục 5.1. Sau khi quy đổi tên và custom error theo bảng ánh xạ, `task.sol` trùng từng dòng với `task.sol` của L1-009. `answer_key.json` pass JSON Schema và các ràng buộc mục 3.5. Slither báo V1, V3 (High) và V4 (Medium), không báo V2, V5; ngoài 5 lỗi trong đáp án chỉ có cảnh báo Low/Informational.

Chạy ngày 24/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-001/*'`, commit đề a806484): 16/16 pass.

## Checklist đầu vào AI (tác giả tự kiểm tra)

- `task.sol` không còn comment, SPDX; tên không chứa `Vulnerable`, `Fixed`, `unsafe`.
- `description.md` 3 câu tiếng Anh, nêu vai trò và thao tác, không nhắc lỗi, tên hàm hay nguồn bài tập.
- Số dòng đáp án ghi trên bản `task.sol` cuối cùng.
