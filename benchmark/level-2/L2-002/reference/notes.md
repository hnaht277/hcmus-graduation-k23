# L2-002 - MaintenanceFund

Biến thể Mức 2 của `L1-004` (TeamWallet, bài cuối giai đoạn học Solidity của My). Trạng thái `official`, Khang đã review chéo. Ticket [SCRUM-32](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-32), review ở [SCRUM-50](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-50).

## Biến đổi so với L1-004

Chỉ đổi vẻ ngoài (tên, bối cảnh, cách viết code), **logic nghiệp vụ giữ nguyên** như L1-004.

| Thay đổi          | L1-004                                                             | L2-002                                                       | Mã `transformations` |
| ----------------- | ------------------------------------------------------------------ | ------------------------------------------------------------ | -------------------- |
| Bối cảnh          | Ví chung CLB: thành viên góp ETH, thủ quỹ chi                      | Quỹ bảo trì chung cư: cư dân đóng phí, người trông coi chi   | `change_context`     |
| Đổi tên           | Xem bảng ánh xạ bên dưới                                           | Xem bảng ánh xạ bên dưới                                     | `rename`             |
| Tách hàm internal | Khối reset theo ngày + lệnh kiểm tra + lệnh cộng nằm trong `spend` | Chuyển nguyên vào `_recordExpense`, `payExpense` gọi hàm này | `extract_internal`   |
| Cách báo lỗi      | `require(..., "msg")`                                              | custom error + `if (...) revert`                             | `other`              |
| Kiểm tra quyền    | 2 modifier `onlyOwner` / `onlyTreasurer`                           | Viết thẳng trong hàm                                         | `other`              |

### Ánh xạ 1–1 với L1-004

| L1-004 (`TeamWallet`)        | L2-002 (`MaintenanceFund`)                                                       |
| ---------------------------- | -------------------------------------------------------------------------------- |
| `DAILY_LIMIT`                | `DAILY_ALLOWANCE`                                                                |
| `owner`                      | `manager`                                                                        |
| `treasurer`                  | `caretaker`                                                                      |
| `contributions`              | `dues`                                                                           |
| `spentToday`                 | `paidToday`                                                                      |
| `lastSpendDay`               | `lastPaidDay`                                                                    |
| `contribute`                 | `payDues`                                                                        |
| `setTreasurer`               | `appointCaretaker`                                                               |
| `spend(to, amount)`          | `payExpense(payee, amount)` + `_recordExpense(amount)`                           |
| `onlyOwner`, `onlyTreasurer` | Kiểm tra `msg.sender` viết thẳng trong hàm                                       |
| Chuỗi `require`              | `NotManager`, `NotCaretaker`, `ZeroAmount`, `AllowanceExceeded`, `PaymentFailed` |

Không có hàm, biến trạng thái hay quy tắc nghiệp vụ nào thừa hoặc thiếu so với L1-004. `description.md` nêu cùng quy tắc (hạn mức 1 ETH/ngày), chỉ đổi tên gọi theo bối cảnh mới.

Sửa ngày 09/12/2026: bản trước dùng mapping `usagePerPeriod` theo chu kỳ thay cho `spentToday` + `lastSpendDay` + khối reset, tức là đổi cách tính hạn mức. Bản này quay lại đúng logic của L1-004, theo đề xuất ranh giới Mức 2 (chỉ đổi vẻ ngoài, giữ nguyên logic nghiệp vụ).

## Lỗi

`_recordExpense` so `paidToday > DAILY_ALLOWANCE` với lượng đã chi cũ (dòng 48 của `task.sol`) rồi mới cộng `amount` (dòng 49), giống `require(spentToday <= DAILY_LIMIT)` rồi `spentToday += amount` của L1-004. Caretaker rút được toàn bộ quỹ trong một lần gọi `payExpense`. `MaintenanceFundFixed.sol` sửa giống bản sửa của L1-004: cộng `amount` trước rồi mới so với hạn mức.

Đáp án ghi `function` = `_recordExpense` (hàm chứa lỗi); AI chỉ ra `payExpense` thì tính sai (schema-doc 4.2).

`task.sol` = `MaintenanceFund.sol` bỏ dòng tên tác giả, dòng SPDX và dòng comment chỉ lỗi. Tên contract, hàm, biến và custom error không gợi ý lỗi.

## Mức nghiêm trọng

**Medium** (High × Low), giữ như L1-004, theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: caretaker rút được toàn bộ quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **Low**: chỉ caretaker gọi được `payExpense`, chỉ manager đổi được caretaker, tức là cần role tin cậy (mục 2.1).
- Ma trận mục 2.2: Low × High = Medium; `task_severity` = Medium (mục 2.3).

## Mức độ khó

**Mức 2** (đã chốt khi review chéo): cùng lỗi và cùng logic nghiệp vụ với L1-004, chỉ đổi bối cảnh, tên và cách viết (`rename`, `change_context`, `extract_internal`, `other`), vẫn một contract, lỗi gọn trong một hàm.

## Lỗi phụ có thể có

`appointCaretaker` không kiểm tra address 0, không có event (giống `setTreasurer` của L1-004). Tối đa Low/Informational, không đưa vào đáp án; AI báo thì tính là cảnh báo phụ.

## Test

```bash
cd benchmark
forge test --match-path "level-2/L2-002/*" -vv
```

| Test                           | Kiểm tra                                                                                   |
| ------------------------------ | ------------------------------------------------------------------------------------------ |
| `test_AttackWorksOnTask`       | Caretaker chi 10 ETH trong một lần gọi trên `task.sol` (bản gửi AI), quỹ về 0              |
| `test_AttackWorksOnVulnerable` | Như trên, với bản gốc có comment                                                           |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `AllowanceExceeded`, quỹ vẫn còn 10 ETH                                 |
| `test_ExpenseWorksOnFixed`     | Bản sửa vẫn chi được đủ 1 ETH/ngày, chi thêm 1 wei thì revert, sang ngày mới hạn mức reset |

Review chéo (Khang) ngày 11/12/2026: đạt checklist mục 3.6 và đủ 3 test bắt buộc ở mục 5.1. Khang góp ý (non-blocking) bổ sung test luồng hợp lệ trên bản sửa (mục 5.1 ý 4): đã thêm `test_ExpenseWorksOnFixed` ngày 12/12/2026. Slither chỉ báo Low/Informational (zero-check, timestamp, low-level call, solc version, immutable).

Chạy ngày 11/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-002/*'`, commit đề 0b51aae): 3/3 pass.

Chạy lại ngày 12/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24, `forge test --force --match-path 'level-2/L2-002/*'`) sau khi thêm `test_ExpenseWorksOnFixed`: 4/4 pass.
