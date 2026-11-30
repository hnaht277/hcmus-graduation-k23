# QUY ƯỚC ĐẶT TÊN VÀ CẤU TRÚC THƯ MỤC KHO ĐỀ (BENCHMARK)

**Mục lục:**

1. [Cấu trúc thư mục](#1-cấu-trúc-thư-mục)
2. [Các file trong một đề](#2-các-file-trong-một-đề)
3. [Mã đề](#3-mã-đề-task_id)
4. [Quy tắc "không lộ đề" khi đặt tên](#4-quy-tắc-không-lộ-đề-khi-đặt-tên)
5. [Thư mục `reference/`](#5-thư-mục-reference)
6. [Chạy test Foundry](#6-chạy-test-foundry)
7. [Đề mức 4 nhiều file](#7-đề-mức-4-nhiều-file)
8. [Branch và merge đề](#8-branch-và-merge-đề)

---

## 1. Cấu trúc thư mục

Kho đề nằm trên branch `dev` (mục 8). Repo tổ chức theo mức độ khó để người soạn và người chấm dễ tìm. AI không bao giờ thấy cấu trúc này, vì lúc chạy chỉ gửi `description.md` và các file trong `task_files` (xem mục 2).

```
benchmark/
├── foundry.toml               # 1 cấu hình Foundry cho cả kho đề (mục 6)
├── README.md                  # bảng đăng ký mã đề, bảng đổi mã (mục 3)
├── lib/
│   └── forge-std/             # submodule, chỉ dùng cho test của kho đề
├── schema/
│   └── answer_key.schema.json # bản copy schema đáp án (mục 8)
├── level-1/
│   └── <thư mục đề>/         # 1 thư mục = 1 đề (mục 3)
├── level-2/
├── level-3/
└── level-4/
```

| Quy tắc                                                    | Giải thích                                                                                                             |
| ---------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Tên file, thư mục bằng tiếng Anh, chữ thường, nối bằng `-` | Trừ tên contract trong `reference/` (giữ PascalCase như Solidity)                                                      |
| Có 4 thư mục `level-1` đến `level-4`                       | Theo 4 mức trong biên bản họp 22/11, khớp `difficulty` 1-4 trong [schema đáp án](answer-schema-and-severity-matrix.md) |
| Thư mục đề nằm ở level hiện tại của đề                     | Khi đổi mức thì đổi cả mã đề và dời thư mục (mục 3.3)                                                                  |

## 2. Các file trong một đề

```
benchmark/level-2/L2-001/
├── task.sol            # bản đưa cho AI, đã bỏ comment
├── description.md      # 2-3 câu mô tả chức năng, đưa cho AI
├── answer_key.json     # đáp án theo answer_key.schema.json, KHÔNG đưa AI
└── reference/          # bản gốc, bản sửa, test, KHÔNG đưa AI
    ├── ClubFund.sol
    ├── ClubFundFixed.sol
    └── ClubFund.t.sol
```

| File              | AI thấy? | Nội dung                                                                               |
| ----------------- | -------- | -------------------------------------------------------------------------------------- |
| `task.sol`        | Có       | Code có lỗi, đã bỏ toàn bộ comment. Số dòng trong `answer_key.json` tính trên file này |
| `description.md`  | Có       | 2-3 câu mô tả contract làm gì. Không nhắc tới lỗi, loại lỗi hay hàm có lỗi             |
| `answer_key.json` | Không    | Đáp án, theo [`schema/answer_key.schema.json`](schema/answer_key.schema.json)          |
| `reference/`      | Không    | Tài liệu cho người soạn và người chấm (mục 5)                                          |

**Mức 4 (nhiều file):** thay `task.sol` bằng thư mục `task/`, giữ cấu trúc con của dự án gốc. `task_files` liệt kê đường dẫn tương đối, ví dụ `["task/Vault.sol", "task/libraries/Math.sol"]`. Đề mức 4 có thêm `dependencies.md` (AI thấy) ghi thư viện ngoài. Chi tiết ở mục 7.

## 3. Mã đề (`task_id`)

### 3.1. Định dạng

`task_id` có dạng `L<mức>-<số>`, số gồm 3 chữ số, mỗi mức đánh số riêng từ `001`. Tên thư mục đề chính là `task_id`.

| Thư mục           | `task_id` | Ý nghĩa            |
| ----------------- | --------- | ------------------ |
| `level-1/L1-001/` | `L1-001`  | Đề thứ 1 của mức 1 |
| `level-1/L1-003/` | `L1-003`  | Đề thứ 3 của mức 1 |
| `level-2/L2-001/` | `L2-001`  | Đề thứ 1 của mức 2 |
| `level-4/L4-001/` | `L4-001`  | Đề thứ 1 của mức 4 |

- Mức có trong mã nên `L1-001` và `L4-001` không trùng nhau.
- Số chỉ để phân biệt đề, không thể hiện thứ tự hay độ khó trong cùng mức.
- Không có tiền tố theo nguồn (`LAB`) hay người soạn. Nguồn và người soạn đã có ở trường `source` và `author` trong `answer_key.json`.

### 3.2. Lấy số mới

Trong cùng một mức, 2 người có thể lấy trùng số kế tiếp. Cách làm:

1. Khi soạn đề, thêm 1 dòng vào bảng đăng ký trong `benchmark/README.md` với số kế tiếp của mức đó, ngay trong branch và PR của đề (mục 8).
2. Nếu trước khi merge đã có PR khác vào `dev` dùng số đó (thường thấy qua conflict ở bảng), lấy số kế tiếp, đổi tên thư mục đề và `task_id`. Đề chưa merge nên không cần ghi vào bảng "Đổi mã".

| `task_id` | Người soạn | Nguồn     | Mô tả ngắn            |
| --------- | ---------- | --------- | --------------------- |
| `L1-001`  | My         | lab       | Ngân hàng gửi/rút ETH |
| `L2-001`  | Khang      | final_lab | Quỹ câu lạc bộ        |

### 3.3. Khi đề đổi mức

Mức được chốt khi review chéo, và đề mức 2 có thể lên mức 3 nếu AI phát hiện thêm lỗi liên quan. Khi đổi mức thì đổi luôn mã:

1. Lấy số mới ở mức mới theo mục 3.2, ví dụ `L2-001` thành `L3-002`.
2. `git mv` thư mục đề sang `level-<mức mới>/<mã mới>/`, sửa `task_id` và `difficulty` trong `answer_key.json`.
3. Sửa `origin_task_id` của các đề biến thể đang trỏ về mã cũ (nếu có).
4. Nếu đề đã có kết quả chạy AI, đổi tên thư mục `results/<model>/<mã cũ>/` sang mã mới.
5. Ghi vào bảng "Đổi mã" trong `benchmark/README.md`: mã cũ, mã mới, ngày, lý do. Mã cũ không dùng lại cho đề khác.

## 4. Quy tắc "không lộ đề" khi đặt tên

Áp dụng cho mọi thứ AI thấy: `task.sol`, `description.md`, `dependencies.md` (mức 4), các file trong `task_files`.

| Không được                                                                        | Thay bằng                                             |
| --------------------------------------------------------------------------------- | ----------------------------------------------------- |
| Tên file, thư mục chứa tên lỗi (`reentrancy-bank`, `Lab1Reentrancy`)              | `task.sol`, tên thư mục theo mục 3                    |
| Tên contract, hàm, biến gợi ý lỗi (`VulnerableBank`, `unsafeWithdraw`, `noCheck`) | Tên theo nghiệp vụ (`Bank`, `withdraw`)               |
| Comment trong code (kể cả NatSpec)                                                | Bỏ hết. Số dòng đáp án tính sau khi bỏ                |
| Hậu tố `Fixed`, `Vulnerable`, `Original` trong `task.sol`                         | Chỉ dùng trong `reference/`                           |
| Chuỗi `require`/`revert` lộ ý đồ (`"reentrancy guard"`)                           | Thông báo trung tính hoặc custom error theo nghiệp vụ |

## 5. Thư mục `reference/`

Chứa tài liệu để soạn, review và chạy chứng minh lỗi. Có thể giữ tên thật và comment vì AI không bao giờ thấy.

| File                  | Bắt buộc | Nội dung                                                                                                                                               |
| --------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `<Contract>.sol`      | Có       | Bản gốc có comment, cùng logic với `task.sol`                                                                                                          |
| `<Contract>Fixed.sol` | Có       | Bản đã sửa lỗi                                                                                                                                         |
| `<Contract>.t.sol`    | Có       | Test Foundry chứng minh lỗi, nội dung tối thiểu ở mục 5.1. `exploit_test` trong `answer_key.json` trỏ tới file này, ví dụ `"reference/ClubFund.t.sol"` |
| `notes.md`            | Không    | Giải thích lỗi, kết quả Slither, ghi chú review                                                                                                        |

Ví dụ với bài ClubFund: `reference/ClubFund.sol`, `reference/ClubFundFixed.sol`, `reference/ClubFund.t.sol`. Test import bằng đường dẫn tương đối `./ClubFund.sol`.

### 5.1. Nội dung file test

File test phải chứng minh được lỗi khai thác được, không chỉ kiểm tra bản sửa chạy đúng. Mỗi lỗi trong `answer_key.json` cần đủ các test sau, cùng một kịch bản tấn công:

1. Tấn công thành công trên `task.sol` (import `../task.sol`). Test này bảo đảm bản đưa cho AI vẫn còn lỗi sau khi bỏ comment và đổi tên.
2. Tấn công thành công trên bản gốc `<Contract>.sol`.
3. Tấn công thất bại trên `<Contract>Fixed.sol`, ví dụ bằng `vm.expectRevert` hoặc kiểm tra số dư không đổi.
4. Nên có: chức năng hợp lệ vẫn chạy trên bản sửa, để chắc bản sửa không chặn luôn người dùng đúng quyền.

Test kế thừa `Test` của `forge-std` và dùng cheatcode (`vm.prank`, `vm.deal`, `makeAddr`...) như `L1-001`. Đặt tên test nói rõ đang chứng minh gì, ví dụ `test_AttackWorksOnTask`, `test_AttackWorksOnOriginal`, `test_AttackFailsOnFixed`. File chỉ có test cho bản sửa (thiếu test 1 hoặc 2) thì chưa đạt, kể cả khi `forge test` pass.

Đề mức 4 viết các test này trong `reference/test/Exploit.t.sol` (mục 7). Test 1 không bắt buộc ở mức 4, vì `task/` nằm ngoài Foundry project của `reference/`.

## 6. Chạy test Foundry

Một `foundry.toml` ở gốc `benchmark/` cho cả kho đề, dùng chung một `benchmark/lib/forge-std`:

```toml
[profile.default]
src = "."
test = "."
out = "out"
libs = ["lib"]
solc_version = "0.8.24"
remappings = ["forge-std/=lib/forge-std/src/"]
skip = ["level-4/**"]          # đề mức 4 chạy test riêng (mục 7.3)
```

```bash
cd benchmark
forge build
forge test --match-path "level-2/L2-001/*" -vvv   # chạy 1 đề
forge test                                       # chạy cả kho
```

Đã thử với bài ClubFund (cùng lúc có `task.sol` và `reference/ClubFund.sol` đều khai báo contract `ClubFund`): build thành công và 2/2 test pass trên Foundry. Mỗi đề mức 1-3 không cần một Foundry project riêng. Đã thử thêm 1 file mức 4 import OpenZeppelin: không có `skip` thì build lỗi, có `skip` thì build và test vẫn pass.

## 7. Đề mức 4 nhiều file

Mức 4 cấy lỗi vào mã nguồn dự án thật, nên đề có nhiều file và tên file gốc có thể gợi ý lỗi. Đề mức 4 **giữ nguyên cấu trúc dự án trong `task/`**, không gộp thành 1 file (kiểu `forge flatten`), vì mức 4 đánh giá AI trên code thật nhiều file và file gộp sẽ rất dài.

### 7.1. Cấu trúc

```
benchmark/level-4/<thư mục đề>/
├── task/                 # AI thấy
│   ├── Vault.sol
│   ├── Router.sol
│   └── libraries/
│       └── Math.sol
├── description.md        # AI thấy: mô tả cả hệ thống, không chỉ 1 contract
├── dependencies.md       # AI thấy: tên + version thư viện ngoài (mục 7.2)
├── answer_key.json
└── reference/
    ├── foundry.toml      # ngoại lệ: Foundry project riêng của đề
    ├── src/              # bản đầy đủ đã cấy lỗi, giữ comment
    ├── src-fixed/        # bản đã sửa
    ├── test/Exploit.t.sol
    └── notes.md          # repo gốc, commit hash, license, mô tả chỗ cấy
```

### 7.2. Quy tắc cho `task/`

| Vấn đề                                 | Quy tắc                                                                                                            |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Lấy những file nào                     | Chỉ các contract trong phạm vi audit (thường là `src/`). Bỏ test, script, deploy, README, báo cáo audit cũ         |
| Thư viện ngoài (OpenZeppelin, solmate) | Không copy vào `task/`, giữ dòng `import "@openzeppelin/..."`. Ghi tên thư viện và version trong `dependencies.md` |
| Tên file                               | Giữ tên gốc của dự án. Chỉ đổi file có tên gợi ý đúng lỗi đã cấy, và sửa luôn các dòng `import`                    |
| Comment                                | Bỏ hết ở mọi file như mức 1-3. Bỏ bằng script để số dòng nhất quán                                                 |
| Code cấy vào                           | Tên hàm, biến mới theo phong cách của dự án, không gợi ý lỗi                                                       |
| `answer_key.json`                      | Bắt buộc ghi `file` cho từng lỗi. Số dòng tính trong file đó, sau khi đã bỏ comment                                |
| `task_files`                           | Liệt kê đủ mọi file `.sol` trong `task/`                                                                           |

Mỗi đề mức 4 có một `dependencies.md` riêng, vì mỗi đề lấy từ một dự án khác nhau và version thư viện ảnh hưởng tới hành vi của code (ví dụ `Ownable` của OpenZeppelin 4.x và 5.x khác nhau). Mức 1-3 không có file này vì code không import thư viện ngoài. `description.md` vẫn chỉ gồm 2-3 câu nghiệp vụ.

File chỉ liệt kê tên và version, lấy từ submodule trong `lib/` hoặc `package.json` của dự án gốc, không mô tả thêm để tránh lộ gợi ý:

```
- @openzeppelin/contracts 4.9.3
- solmate 6.2.0
```

Prompt chuẩn có một câu chung cho biết `dependencies.md`, nếu có, là danh sách thư viện ngoài mà code import.

### 7.3. Chạy test

Dự án thật thường có thư viện và remapping riêng, nên đề mức 4 có Foundry project riêng trong `reference/` (ngoại lệ so với `foundry.toml` chung ở mục 6). Dự án gốc dùng Hardhat thì test chứng minh lỗi vẫn viết bằng Foundry. `foundry.toml` chung ở mục 6 bỏ qua `level-4/` bằng `skip`, vì nếu biên dịch chung sẽ báo lỗi thiếu thư viện. Test của mỗi đề mức 4 chạy trong `reference/` của đề đó (`cd reference && forge test`).

## 8. Branch và merge đề

| Branch          | Chứa                                                                  |
| --------------- | --------------------------------------------------------------------- |
| `documentation` | Tài liệu, quy định, biên bản họp. Đọc quy ước ở đây                   |
| `dev`           | Kho đề `benchmark/`, sau này có thêm code của app. Không chứa `docs/` |

Quy trình đưa một đề lên:

1. Tạo branch từ `dev`, đặt tên theo `AGENTS.md`, ví dụ `feat/SCRUM-25-clubfund-task`.
2. Chỉ commit phần thuộc đề: thư mục đề và dòng đăng ký trong `benchmark/README.md`. Sửa tài liệu thì làm branch riêng từ `documentation`.
3. Mở PR vào `dev`, mỗi ticket Jira một PR.
4. Merge khi `forge test` của đề pass, người review đã kiểm tra file test có đủ các test ở mục 5.1, và người review đồng ý.

`answer_key.json` cần schema để kiểm tra, nên `dev` có bản copy ở `benchmark/schema/answer_key.schema.json`. Bản gốc vẫn ở `docs/benchmark-conventions/schema/` trên `documentation`. Sửa schema thì sửa cả hai bản.
