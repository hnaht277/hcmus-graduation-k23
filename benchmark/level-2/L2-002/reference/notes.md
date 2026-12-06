# L2-002 - ClubVault

Biến thể Mức 2 của `L1-004` (TeamWallet, bài cuối giai đoạn học Solidity của My). Trạng thái `draft`, chờ review chéo.

## Biến đổi so với L1-004

| Thay đổi          | L1-004                                                                     | L2-002                                                                             | Mã `transformations` |
| ----------------- | -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | -------------------- |
| Đổi tên           | TeamWallet, owner, treasurer, contribute, spend, setTreasurer, DAILY_LIMIT | ClubVault, admin, operator, deposit, disburse, assignOperator, PERIOD_CAP + PERIOD | `rename`             |
| Tách hàm internal | Lệnh kiểm tra + lệnh cộng nằm trong `spend`                                | Chuyển vào `_consumeQuota`                                                         | `extract_internal`   |
| Cấu trúc dữ liệu  | `spentToday` + `lastSpendDay` + khối reset                                 | mapping `usagePerPeriod`, key = chu kỳ hiện tại; bỏ khối reset                     | `other`              |
| Cách báo lỗi      | `require(..., "msg")`                                                      | custom error + `if (...) revert`                                                   | `other`              |
| Kiểm tra quyền    | 2 modifier `onlyOwner` / `onlyTreasurer`                                   | Viết thẳng trong hàm                                                               | `other`              |

## Lỗi

`_consumeQuota` so `usagePerPeriod[period] > PERIOD_CAP` với lượng đã dùng cũ (dòng 42 của `task.sol`) rồi mới cộng `amount` (dòng 43), tương đương `require(spentToday <= DAILY_LIMIT)` của L1-004. Operator vẫn rút được toàn bộ quỹ trong một lần gọi `disburse`. `ClubVaultFixed.sol` sửa dòng 42 thành `if (usagePerPeriod[period] + amount > PERIOD_CAP) revert QuotaExceeded();`.

Đáp án ghi `function` = `_consumeQuota` (hàm chứa lỗi); AI chỉ ra `disburse` thì tính sai (schema-doc 4.2).

`task.sol` = `ClubVault.sol` bỏ dòng tên tác giả, dòng SPDX và dòng comment chỉ lỗi. Tên contract, hàm, biến và custom error không gợi ý lỗi.

## Mức nghiêm trọng

**Medium** (High × Low), giữ như L1-004, theo `answer-schema-and-severity-matrix.md` mục 2:

- `impact` **High**: operator rút được toàn bộ quỹ (mục 2.1, "mất hoặc bị đánh cắp tài sản").
- `likelihood` **Low**: chỉ operator gọi được `disburse`, chỉ admin đổi được operator, tức là cần role tin cậy (mục 2.1).
- Ma trận mục 2.2: Low × High = Medium; `task_severity` = Medium (mục 2.3).

## Mức độ khó

**Mức 2** (dự kiến, chốt khi review chéo): cùng lỗi với L1-004, đã đổi tên và cách viết (`rename`, `extract_internal`, `other`), vẫn một contract, lỗi gọn trong một hàm.

## Lỗi phụ có thể có

`assignOperator` không kiểm tra address 0, không có event. Tối đa Low/Informational, không đưa vào đáp án; AI báo thì tính là cảnh báo phụ.

## Test

```bash
cd benchmark
forge test --match-path "level-2/L2-002/*" -vv
```

| Test                           | Kiểm tra                                                                     |
| ------------------------------ | ---------------------------------------------------------------------------- |
| `test_AttackWorksOnTask`       | Operator chi 10 ETH trong một lần gọi trên `task.sol` (bản gửi AI), quỹ về 0 |
| `test_AttackWorksOnVulnerable` | Như trên, với bản gốc có comment                                             |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `QuotaExceeded`, quỹ vẫn còn 10 ETH                       |

Chạy ngày 06/12/2026 trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 3/3 pass.
