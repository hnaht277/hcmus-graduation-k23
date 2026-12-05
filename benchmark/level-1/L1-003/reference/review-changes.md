# L1-003 – Danh sách điểm cần sửa sau review

| Mục                  | Giá trị                                                                                     |
| -------------------- | ------------------------------------------------------------------------------------------- |
| Đề                   | `L1-003` – `TokenVault` (Lab 3, `unchecked-call-return` ở `deposit`)                         |
| Người soạn           | Quang                                                                                       |
| Người review         | Khang                                                                                       |
| Trạng thái hiện tại  | `changes_requested` ([answer_key.json](../answer_key.json) dòng 11–12)                      |
| Bản được rà soát     | branch `dev`, commit `53dd0c6` (`chore(SCRUM-33): review L1-003 and L2-001 (#13)`)          |
| Quy ước đối chiếu    | `docs/benchmark-conventions/naming-and-folder-structure.md` mục 5.1 (branch `documentation`) |

> Rà soát bằng cách đọc code và lịch sử git. Chưa chạy `forge test` vì máy rà soát không cài Foundry. Mọi nhận định về hành vi của test bên dưới đều suy ra từ mã nguồn.

---

## A. Bắt buộc sửa

### A1. Thiếu test tấn công cho `V1` (mục 5.1)

**Yêu cầu của quy ước (mục 5.1):** mỗi lỗi trong `answer_key.json` cần đủ các test sau, **cùng một kịch bản tấn công**:

1. Tấn công thành công trên `task.sol` (import `../task.sol`).
2. Tấn công thành công trên bản gốc `TokenVault.sol`.
3. Tấn công thất bại trên `TokenVaultFixed.sol`.
4. (Nên có) Chức năng hợp lệ vẫn chạy trên bản sửa.

Quy ước ghi rõ: *"File chỉ có test cho bản sửa (thiếu test 1 hoặc 2) thì chưa đạt, kể cả khi `forge test` pass."*

**Hiện trạng của [TokenVault.t.sol](./TokenVault.t.sol):**

| Yêu cầu                                | Hiện trạng                                                                                                         | Đạt |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------ | --- |
| 1. Tấn công thành công trên `task.sol` | Chỉ có `test_UserCanDepositOnTask`, `test_UserCanWithdrawOnTask`, `test_WithdrawalAboveBalanceRevertsOnTask`       | ❌  |
| 2. Tấn công thành công trên bản gốc    | Chỉ có `test_UserCanDepositOnOriginal`, `test_UserCanWithdrawOnOriginal`, `test_WithdrawalAboveBalanceRevertsOnOriginal` | ❌  |
| 3. Tấn công thất bại trên bản sửa      | Không có                                                                                                           | ❌  |
| 4. Chức năng hợp lệ trên bản sửa       | Có: `test_UserCanDepositOnFixed`, `test_UserCanWithdrawOnFixed`, `test_WithdrawalAboveBalanceRevertsOnFixed`        | ✅  |

**Vì sao bộ test hiện tại không thể chứng minh lỗi:**

- Token giả lập duy nhất là `TokenVaultTestToken` (dòng 15–42). Hàm `transferFrom` (dòng 32–36) luôn `return true`. Khi thiếu allowance hoặc số dư, phép trừ `allowance[from][msg.sender] -= amount` / `balanceOf[from] -= amount` bị underflow, nên giao dịch **revert** (Solidity 0.8), chứ không trả về `false`.
- Lỗi ở [task.sol](../task.sol) dòng 17 (`token.transferFrom(...)` bỏ qua giá trị trả về) chỉ khai thác được khi token **trả `false` mà không revert**. Bộ test không có token nào như vậy, nên nhánh lỗi không bao giờ được chạy tới.
- Không có tài khoản attacker. Toàn bộ test chỉ dùng `alice`.
- [notes.md](./notes.md) dòng 7 tự ghi: *"Exploit coverage for `V1` is pending."*
- `exploit_test` trong [answer_key.json](../answer_key.json) dòng 27 trỏ tới `reference/TokenVault.t.sol`, nhưng file này chưa chứa exploit nào.

**Cần làm:**

1. **Thêm token trả `false` thay vì revert** vào file test.
   - `transferFrom` trả `false` (không revert, không đổi state) khi `balanceOf[from] < amount` hoặc `allowance[from][msg.sender] < amount`; `transfer` trả `false` khi `balanceOf[msg.sender] < amount`.
   - Có sẵn mẫu đúng hành vi này: `SilentToken` tại `learning/week02/thanh/lab3/SilentToken.sol` (commit `6984ebb`), hoặc `learning/week02/khang/lab-sinh-vien/src/lab3-unchecked-return/SilentToken.sol` (commit `0978861`).
   - Token phải implement **cả hai** interface `IToken` (của `../task.sol` và của `./TokenVault.sol`), giống cách `TokenVaultTestToken` hiện đang làm với `override(TaskIToken, IToken)`. Nếu không, không truyền được vào constructor của cả ba vault.
2. **Thêm 3 test cùng một kịch bản**, đặt tên theo gợi ý của quy ước:
   - `test_AttackWorksOnTask` – chạy trên vault tạo từ `../task.sol`.
   - `test_AttackWorksOnOriginal` – chạy trên `TokenVault.sol`.
   - `test_AttackFailsOnFixed` – chạy trên `TokenVaultFixed.sol`.
3. **Kịch bản** (theo review và dòng Lab 3 của ma trận nghiêm trọng: *"được ghi nhận tiền gửi khống rồi rút token của người khác"*):
   - Chuẩn bị: `alice` có X token, approve và `deposit(X)` vào vault. `attacker` có 0 token và không approve.
   - Bước 1: `attacker` gọi `deposit(X)`. `transferFrom` trả `false`.
   - Bước 2: `attacker` gọi `withdraw(X)`.
4. **Kết quả cần assert:**

   | Kiểm tra sau tấn công                   | `task.sol` / `TokenVault.sol` | `TokenVaultFixed.sol`                                       |
   | --------------------------------------- | ----------------------------- | ----------------------------------------------------------- |
   | `deposit(X)` của attacker               | Không revert                  | Revert `"Deposit transfer failed"` (dòng 15 của bản sửa)    |
   | `deposits(attacker)` ngay sau `deposit` | `X` (dù không chuyển token)   | `0`                                                         |
   | `withdraw(X)` của attacker              | Không revert                  | Revert `"Not enough"`                                       |
   | `token.balanceOf(attacker)` cuối cùng   | `X`                           | `0`                                                         |
   | `token.balanceOf(vault)` cuối cùng      | `0`                           | `X` (không đổi)                                             |
   | `deposits(alice)` cuối cùng             | Vẫn `X` (vault mất khả năng chi trả) | `X`                                                  |

5. **Giữ nguyên** các test chức năng hợp lệ hiện có (đáp ứng yêu cầu 4).

### A2. Cập nhật `notes.md` sau khi thêm test

[notes.md](./notes.md) dòng 7 hiện mô tả test chỉ kiểm tra nạp/rút bình thường và ghi "Exploit coverage for `V1` is pending". Sau khi làm A1, sửa đoạn này để mô tả đúng các test tấn công đã thêm.

---

## B. Nên sửa (phát hiện thêm khi rà soát, ngoài nội dung review)

### B1. Link nguồn của bản gốc và bản sửa trong `notes.md` không đúng

[notes.md](./notes.md) dòng 3 ghi: bản gốc và bản sửa được chép từ `learning/week02/quang/lab3` tại commit `6984ebb`. Kết quả kiểm tra git:

- Tại commit `6984ebb` (`docs: add Thanh week 2 learning materials`), **không có** thư mục `learning/week02/quang/lab3`. Thư mục `lab3` duy nhất ở commit này là `learning/week02/thanh/lab3`.
- Thư mục `learning/week02/quang/lab3` chỉ xuất hiện từ commit `0978861` (`Quang: - Upload learning materials in week 01 and 02 ...`) và chỉ có 2 file: `Lab3UncheckedReturn.t.sol`, `TokenVaultFixed.sol`. **Không có `TokenVault.sol`.**
- Nội dung code của `reference/TokenVault.sol` trùng với `learning/week02/thanh/lab3/TokenVault.sol` tại `6984ebb`.
- `reference/TokenVaultFixed.sol` **khác** `learning/week02/quang/lab3/TokenVaultFixed.sol` tại `0978861`: bản trong đề dùng thông báo revert `"Deposit transfer failed"`, bản lab dùng `"Transfer failed"`.

**Cần làm:** sửa link và câu mô tả nguồn cho đúng commit/đường dẫn thực tế của từng file. Nếu bản sửa đã được chỉnh so với lab (đổi thông báo revert) thì ghi rõ.

### B2. Lý do chấm `likelihood` dựa vào token mà đề chưa có

Dòng Lab 3 trong ma trận nghiêm trọng (`answer-schema-and-severity-matrix.md` mục 2.4, dòng 106 tại commit `be1b9aad`, đúng link trong `notes.md`) ghi: *"Cần token trả `false` thay vì revert (**đề đã có sẵn token này**)"*. Trong `L1-003` hiện chưa có token như vậy, cả trong `task.sol` lẫn `reference/`. Làm xong A1 thì `reference/` sẽ có token này, khi đó lý do trong ma trận mới khớp với đề.

---

## C. Lưu ý nếu dùng lại test cũ

Kịch bản tấn công từng có rồi bị mất dần qua các lần sửa:

| Commit / nguồn                                                         | Nội dung test                                                                                                                 |
| ---------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `0978861` – `learning/week02/quang/lab3/Lab3UncheckedReturn.t.sol`     | Có `test_AttackWorksOnVulnerable` và `test_AttackFailsOnFixed`, dùng `SilentToken`, đúng kịch bản ở A1                        |
| `064c449` – bản đầu của đề (`feat: add Lab 3 benchmark task L1-003`)   | Chỉ còn test trên bản sửa với stub `DepositTokenStub`: nạp thành công và từ chối nạp khi `transferFrom` trả `false`; không kế thừa `Test` |
| `f22219f` – `fix: update test version 2`                               | Bỏ cả stub trả `false`; chỉ còn test nạp/rút bình thường (bản hiện tại)                                                       |

Nếu chép `Lab3UncheckedReturn.t.sol` từ `0978861` sang thì phải sửa:

- Đường dẫn import: file cũ import từ `../src/lab3-unchecked-return/...`, phải đổi thành `./TokenVault.sol`, `./TokenVaultFixed.sol`, `../task.sol`.
- `expectRevert` khi attacker `deposit` trên bản sửa: file cũ dùng `"Transfer failed"`, bản sửa của đề revert với `"Deposit transfer failed"`.
- Thêm test trên `task.sol` (file cũ không có, vì lab không có `task.sol`).
- Đổi tên test cho khớp quy ước: `test_AttackWorksOnVulnerable` thành `test_AttackWorksOnOriginal`, thêm `test_AttackWorksOnTask`.
- Đưa `SilentToken` (hoặc token tương đương) vào chính file test hoặc vào `reference/`, vì đề hiện không có file token.

---

## D. Sau khi sửa

Theo mục 3.6 của `answer-schema-and-severity-matrix.md`:

1. Người soạn sửa xong các mục ở A (và B nếu đồng ý), đổi `status` từ `changes_requested` sang `draft`, **giữ nguyên `reviewer: "Khang"`**, báo lại cho Khang.
2. Khang review lại theo checklist. Đạt thì chuyển `draft` → `reviewed`.
3. Chạy `forge test --force --match-path 'level-1/L1-003/*' -vv` trong Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24) theo `benchmark/README.md`. Mọi test pass thì chuyển `reviewed` → `official` và ghi kết quả vào `reference/notes.md`.

## Checklist cho người soạn

- [ ] Có token trả `false` thay vì revert, implement cả hai interface `IToken`
- [ ] `test_AttackWorksOnTask` pass: attacker nạp khống, rút được token của `alice`
- [ ] `test_AttackWorksOnOriginal` pass với cùng kịch bản
- [ ] `test_AttackFailsOnFixed` pass: `deposit` revert `"Deposit transfer failed"`, `withdraw` revert `"Not enough"`, số dư không đổi
- [ ] Vẫn giữ các test chức năng hợp lệ trên bản sửa
- [ ] `notes.md` dòng 7 mô tả đúng test mới
- [ ] `notes.md` dòng 3 ghi đúng nguồn của bản gốc và bản sửa
- [ ] `status` → `draft`, giữ `reviewer`
