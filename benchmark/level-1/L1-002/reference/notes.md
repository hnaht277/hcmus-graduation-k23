# L1-002 - Bank

Chuyển từ Lab 1 (reentrancy) giai đoạn học Solidity tuần 2 của My. Trạng thái `official`, Thanh review chéo và kiểm chứng bằng Docker image chuẩn ngày 06/12/2026.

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
- **Mức 1**: một contract, lỗi nằm gọn trong một hàm, đúng mẫu reentrancy kinh điển, chưa biến đổi. Thanh xác nhận khi review chéo ngày 06/12/2026.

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

## Review chéo

- **Reviewer:** Thanh. **Ngày:** 06/12/2026. **Ticket:** [SCRUM-20](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-20).
- **Bản được review:** `dev` tại commit `94fbc0c24b39b1ca7a324f045917acd49801d0cf`.
- `task.sol` giữ nguyên logic bản gốc sau khi bỏ comment; tên trung tính. Mô tả gồm 2 câu tiếng Anh, đúng nghiệp vụ và không gợi ý lỗi.
- Đáp án pass JSON Schema v1.0 và kiểm tra vị trí: `reentrancy`, `Bank.withdraw`, dòng 14–17. Mức 1 và severity High (High × High) phù hợp quy định. Không phát hiện lỗi phụ cần bổ sung đáp án.
- Chạy lại ngày 06/12/2026 bằng Forge 1.9.0, solc 0.8.24 trên máy: **3/3 pass**. Test chứng minh cùng kịch bản tấn công thành công trên task/bản gốc và thất bại trên bản sửa, đủ mục 5.1 của quy ước kho đề.
- **Kết luận:** đạt review nội dung và kiểm chứng Docker, không yêu cầu sửa; cập nhật `reviewer` thành `Thanh`, `status` thành `official`.
- Chạy ngày 06/12/2026 trong Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, Forge 1.9.0, solc 0.8.24): **3/3 pass, 0 failed, 0 skipped**. Dùng `--force` để biên dịch lại trong container; bản sao chạy test khớp toàn bộ mã Solidity và `foundry.toml` của commit được review, với forge-std đúng commit submodule `f3dae6e6ee381f25eb6a246f7da9b85c91a68219`.
- Image digest: `sha256:3a392c18f9b16e665e932de159fb6fa9ed972c4b4352f2f76a1a8c7ca9b57d39`.
