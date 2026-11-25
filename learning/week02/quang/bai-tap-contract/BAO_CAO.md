# Báo cáo: Contract quỹ đặt cọc thuê thiết bị

## 1. Nội dung triển khai

Tham khảo các dạng lỗi trong lab1–lab5, bài làm xây dựng một contract mới tên `EquipmentRental`, mô phỏng quỹ đặt cọc thuê thiết bị. Bài không sử dụng lại các contract Bank, Treasury, TokenVault, RewardPool hay MiniLending của lab.

Có hai phiên bản cùng chức năng:

- `EquipmentRentalVulnerable.sol`: cố ý chứa 5 lỗi để thực hành.
- `EquipmentRentalFixed.sol`: sửa 5 lỗi tương ứng.

Luồng cơ bản: người thuê gửi ETH đặt cọc, trả token để mua lượt thuê, sau đó đặt thiết bị. Khi đặt thiết bị, một phần tiền cọc bị khóa; chủ quỹ xác nhận trả thiết bị để mở khóa. Người thuê được rút phần cọc chưa bị khóa. Chủ quỹ có thể cấu hình tỷ lệ giảm giá và xem số tiền giảm qua hàm `quoteDiscount`.

Để giữ bài đơn giản, giá một lượt thuê là **10 đơn vị token nhỏ nhất**; `quoteDiscount` chỉ minh họa phép tính báo giá, chưa áp dụng vào việc trừ lượt thuê. Token trong test là token giả lập, trả về `false` khi không đủ số dư hoặc allowance.

## 2. Các lỗi và cách sửa

| Tham khảo                    | Hàm                | Lỗi ở bản Vulnerable                                                        | Cách sửa ở bản Fixed                                                   |
| ---------------------------- | ------------------ | --------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| Lab1: Reentrancy             | `withdrawDeposit`  | Chuyển ETH trước khi cập nhật số dư; người nhận gọi lại để rút nhiều lần.   | Cập nhật số dư trước khi chuyển ETH, theo Checks–Effects–Interactions. |
| Lab2: Access control         | `setDiscountBps`   | Bất kỳ ai cũng thay đổi được mức giảm giá.                                  | Thêm `onlyOwner`.                                                      |
| Lab3: Unchecked return       | `buyRentalCredits` | Vẫn ghi nhận credit dù `transferFrom` trả về `false`.                       | Dùng `require` kiểm tra kết quả chuyển token.                          |
| Lab4: Divide before multiply | `quoteDiscount`    | Chia trước nhân làm mất phần lẻ, khiến mức giảm bị tính thiếu.              | Nhân trước rồi chia.                                                   |
| Lab5: Check order            | `withdrawPartial`  | Kiểm tra tiền cọc trước khi trừ tiền rút, nên có thể rút cả tiền đang khóa. | Tính số dư còn lại rồi kiểm tra `remaining >= locked`.                 |

Tỷ lệ giảm dùng basis points: `10_000` tương ứng 100%, `1500` tương ứng 15%. Ví dụ với phí 999 đơn vị:

```text
Bản lỗi: (999 / 10_000) * 1500 = 0
Bản sửa: (999 * 1500) / 10_000 = 149
```

Phép chia số nguyên vẫn làm tròn xuống; bản sửa giữ được độ chính xác tốt hơn nhờ đổi thứ tự tính.

## 3. Các bài test

Các test nằm trong `test/EquipmentRental.t.sol`. Mỗi test được tạo trạng thái mới qua `setUp`, không phụ thuộc kết quả test trước.

| Nhóm test | Tình huống                                                                      | Kết quả ở bản lỗi                                 | Kết quả ở bản sửa                                             |
| --------- | ------------------------------------------------------------------------------- | ------------------------------------------------- | ------------------------------------------------------------- |
| Lab1      | Quỹ có 10 ETH của Alice; contract tấn công gửi 1 ETH rồi gọi lại khi nhận tiền. | Lấy tổng cộng 11 ETH, quỹ còn 0.                  | Chỉ nhận lại 1 ETH; 10 ETH của Alice vẫn rút được.            |
| Lab2      | Người ngoài đổi mức giảm thành 100%.                                            | Thay đổi thành công.                              | Revert `Not owner`, mức giảm vẫn là 15%.                      |
| Lab3      | Người không có token mua 10 credit rồi đặt thiết bị với 2 ETH cọc.              | Có credit và đặt được thiết bị dù chưa trả token. | Mua credit bị revert; không đặt được thiết bị.                |
| Lab4      | Tính mức giảm 15% trên phí 999 đơn vị.                                          | Trả về 0.                                         | Trả về 149.                                                   |
| Lab5      | Có 3 ETH cọc, trong đó 2 ETH đang khóa; yêu cầu rút 3 ETH.                      | Rút được hết dù vẫn đang thuê.                    | Revert `Deposit is locked`; tiền cọc và tiền khóa giữ nguyên. |

Có thêm một test luồng bình thường trên bản sửa: gửi 3 ETH, mua credit, khóa 2 ETH để thuê, rút 1 ETH còn trống, trả thiết bị rồi rút 2 ETH còn lại.

Tổng cộng **11 hàm test**: 5 test chứng minh lỗi, 5 test kiểm tra bản sửa và 1 test luồng bình thường. Test bản lỗi được viết để **PASS khi chứng minh được lỗi**, không phải cố ý để FAIL.

## 4. Cách chạy

Tại thư mục `bai-tap-contract`:

```bash
forge build
forge test -vv
```

Chạy riêng một nhóm, ví dụ Lab1:

```bash
forge test --match-test test_Lab1 -vvv
```

## 5. Kết quả thực hiện

**Cả 11 test đều PASS, không có test thất bại hoặc bị bỏ qua**. Các kết quả trong bảng ở mục 3 đã được kiểm tra bằng các assertion của những test này.

```text
No files changed, compilation skipped

Ran 11 tests for test/EquipmentRental.t.sol:EquipmentRentalTest
[PASS] test_Fixed_NormalRentalLifecycle() (gas: 440603)
[PASS] test_Lab1_ReentrancyDrainsVulnerable() (gas: 685586)
[PASS] test_Lab1_SameReentrancyBlockedOnFixed() (gas: 616634)
[PASS] test_Lab2_OutsiderChangesPolicyOnVulnerable() (gas: 49138)
[PASS] test_Lab2_SamePolicyChangeRejectedOnFixed() (gas: 36666)
[PASS] test_Lab3_FalsePaymentCreatesFreeBookingOnVulnerable() (gas: 210005)
[PASS] test_Lab3_SameFalsePaymentRejectedOnFixed() (gas: 143152)
[PASS] test_Lab4_DivisionFirstLosesDiscountOnVulnerable() (gas: 8880)
[PASS] test_Lab4_FixedPreservesDiscountPrecision() (gas: 17502)
[PASS] test_Lab5_OldStateCheckReleasesLockedFundsOnVulnerable() (gas: 328087)
[PASS] test_Lab5_SameLockedWithdrawalRejectedOnFixed() (gas: 333121)
Suite result: ok. 11 passed; 0 failed; 0 skipped; finished in 10.35ms (3.18ms CPU time)

Ran 1 test suite in 870.66ms (10.35ms CPU time): 11 tests passed, 0 failed, 0 skipped (11 total tests)
```

Kết quả cho thấy 5 lỗi được tái hiện trên bản Vulnerable; bản Fixed ngăn được các tình huống tương ứng và thực hiện đúng luồng thuê, trả thiết bị, hoàn tiền cọc trong phạm vi các test đã viết. Dòng `compilation skipped` nghĩa là Foundry dùng lại kết quả biên dịch trước đó vì mã nguồn không thay đổi.
