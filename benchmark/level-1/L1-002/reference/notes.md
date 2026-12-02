# L1-002 - Bank

Chuyển từ Lab 1 (reentrancy) giai đoạn học Solidity tuần 2 của My. Trạng thái `draft`, chờ review chéo.

## Nguồn

| File            | Lấy từ                                                                                                                   |
| --------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `Bank.sol`      | `src/lab1-reentrancy/Bank.sol` trong project lab tuần 2 của My (bản lab gốc, không có trong `learning/week02/my/lab 1/`) |
| `BankFixed.sol` | `learning/week02/my/lab 1/BankFixed.sol` (branch `documentation`)                                                        |
| `Bank.t.sol`    | `learning/week02/my/lab 1/Lab1Reentrancy.t.sol`, đổi tên theo quy ước `<Contract>.t.sol`                                 |

## Lỗi

`withdraw` chuyển ETH bằng `call` (dòng 14 của `task.sol`) rồi mới đặt `balances[msg.sender] = 0` (dòng 17). Contract tấn công gọi lại `withdraw` trong `receive` khi số dư chưa bị trừ, nên rút lặp đến khi cạn quỹ. `BankFixed.sol` chuyển việc đặt số dư về 0 lên trước `call` (checks-effects-interactions).

`task.sol` = `Bank.sol` bỏ dòng SPDX, nên số dòng lệch 1. Không đổi gì khác: tên `Bank`, `deposit`, `withdraw` và các chuỗi `require` đều không gợi ý lỗi.

## Mức nghiêm trọng và mức độ khó

- **High** (High × High), theo dòng Lab 1 ở schema-doc mục 2.4: ai cũng triển khai được contract tấn công để rút cạn quỹ.
- **Mức 1**: một contract, lỗi nằm gọn trong một hàm, đúng mẫu reentrancy kinh điển, chưa biến đổi. Chốt khi review chéo.

## Test

```bash
cd benchmark
forge test --match-path "level-1/L1-002/*" -vv
```

| Test                           | Kiểm tra                                                            |
| ------------------------------ | ------------------------------------------------------------------- |
| `test_AttackWorksOnTask`       | Tấn công rút hết 10 ETH của người khác trên `task.sol` (bản gửi AI) |
| `test_AttackWorksOnVulnerable` | Như trên, với bản gốc có comment                                    |
| `test_AttackFailsOnFixed`      | Bản sửa revert với `Transfer failed`, quỹ còn nguyên 10 ETH         |

Chạy ngày 30/11/2026 với forge 1.9.0, solc 0.8.24: 3/3 pass.
