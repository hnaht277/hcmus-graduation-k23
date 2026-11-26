# QUY ƯỚC ĐẶT TÊN VÀ CẤU TRÚC THƯ MỤC KHO ĐỀ (BENCHMARK)

**Mục lục:**

1. Cấu trúc thư mục
2. Các file trong một đề
3. Mã đề (2 phương án)
4. Quy tắc "không lộ đề" khi đặt tên
5. Thư mục `reference/`
6. Chạy test Foundry
7. Đề mức 4 nhiều file (đề xuất)
8. Điểm cần nhóm chốt

---

## 1. Cấu trúc thư mục

Repo tổ chức theo mức độ khó để người soạn và người chấm dễ tìm. AI không bao giờ thấy cấu trúc này, vì lúc chạy chỉ gửi `description.md` và các file trong `task_files` (xem mục 2 và điều 4 mục 8).

```
benchmark/
├── foundry.toml               # 1 cấu hình Foundry cho cả kho đề (mục 6)
├── README.md                  # danh sách đề, bảng đăng ký mã (phương án A)
├── schema/
│   └── answer_key.schema.json # schema của My
├── level-1/
│   └── <thư mục đề>/         # 1 thư mục = 1 đề (mục 3)
├── level-2/
├── level-3/
└── level-4/
lib/
└── forge-std/
```

| Quy tắc                                                    | Giải thích                                                                                        |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Tên file, thư mục bằng tiếng Anh, chữ thường, nối bằng `-` | Trừ tên contract trong `reference/` (giữ PascalCase như Solidity)                                 |
| Có 4 thư mục `level-1` đến `level-4`                       | Theo 4 mức trong biên bản họp 22/11, khớp `difficulty` 1-4 trong schema của My |
| Thư mục đề nằm ở level hiện tại của đề                     | Khi review chéo đổi mức, chỉ cần `git mv` sang level mới và sửa `difficulty`                      |

## 2. Các file trong một đề

```
benchmark/level-2/KH-01/
├── task.sol            # bản đưa cho AI, đã bỏ comment
├── description.md      # 2-3 câu mô tả chức năng, đưa cho AI
├── answer.json         # đáp án theo schema của My, KHÔNG đưa AI
└── reference/          # bản gốc, bản sửa, test, KHÔNG đưa AI
    ├── ClubFund.sol
    ├── ClubFundFixed.sol
    └── ClubFund.t.sol
```

| File             | AI thấy? | Nội dung                                                                           |
| ---------------- | -------- | ---------------------------------------------------------------------------------- |
| `task.sol`       | Có       | Code có lỗi, đã bỏ toàn bộ comment. Số dòng trong `answer.json` tính trên file này |
| `description.md` | Có       | 2-3 câu mô tả contract làm gì. Không nhắc tới lỗi, loại lỗi hay hàm có lỗi         |
| `answer.json`    | Không    | Đáp án, theo `schema/answer_key.schema.json` của My                                |
| `reference/`     | Không    | Tài liệu cho người soạn và người chấm (mục 5)                                      |

**Mức 4 (nhiều file):** thay `task.sol` bằng thư mục `task/`, giữ cấu trúc con của dự án gốc. `task_files` liệt kê đường dẫn tương đối, ví dụ `["task/Vault.sol", "task/libraries/Math.sol"]`. Chi tiết ở mục 7.

## 3. Mã đề (`task_id`)

Có 2 phương án, nhóm chọn 1.

### 3.1. Phương án A: đánh số theo level

- Thư mục đề là số thứ tự trong level, mỗi level đánh số riêng từ `001`: `level-1/001/`, `level-1/002/`, `level-2/001/`...
- Số thư mục chỉ duy nhất trong một level (`level-1/001` và `level-4/001` trùng số), nên mã duy nhất của đề là một mã ngắn (8 ký tự đầu của UUID, ví dụ `3f9a2c1e`), ghi vào `task_id` trong `answer.json`.
- Mã này tạo một lần khi tạo đề và không đổi. Thư mục `results/` dùng mã này, nên kết quả cũ vẫn tra được khi đề đổi mức.
- Muốn lấy số mới thì ghi tên vào bảng đăng ký trong `benchmark/README.md` trước, để 2 người không lấy trùng số trong cùng level.

| Thư mục        | `task_id`  |
| -------------- | ---------- |
| `level-1/001/` | `3f9a2c1e` |
| `level-1/002/` | `b07d54aa` |
| `level-2/001/` | `91c3e8f0` |

**Gợi ý thêm:** đặt tên thư mục theo UUID luôn, ví dụ `level-1/3f9a2c1e/`. Khi đó tên thư mục chính là `task_id` như phương án B, không cần bảng đăng ký số, đổi mức chỉ cần dời thư mục. Đổi lại, mã UUID khó nhớ khi trao đổi.

### 3.2. Phương án B: tiền tố theo người soạn

- Thư mục đề gồm tiền tố người soạn và số thứ tự riêng của người đó: `KH-01`, `KH-02`... Tên thư mục chính là `task_id`.
- Mỗi người chỉ tự đánh số trong tiền tố của mình, nên không cần đăng ký trước và **không bao giờ trùng**.
- Mã không chứa mức, nên đổi mức chỉ cần dời thư mục, `task_id` giữ nguyên.

| Người | Tiền tố | Ví dụ                                         |
| ----- | ------- | --------------------------------------------- |
| Khang | `KH`    | `level-2/KH-01/` (ClubFund), `level-1/KH-02/` |
| My    | `MY`    | `level-1/MY-01/`, `level-3/MY-02/`            |
| Quang | `QU`    | `level-1/QU-01/`, `level-2/QU-02/`            |
| Thanh | `TH`    | `level-1/TH-01/`, `level-4/TH-02/`            |

Đề chuyển từ lab dùng tiền tố của người chuyển, không có tiền tố `LAB` riêng. Nguồn của đề đã nằm ở trường `source` (`lab`, `final_lab`...) trong `answer.json`.

### 3.3. So sánh

| Tiêu chí                                | A: theo level                                                | B: theo người soạn                  |
| --------------------------------------- | ------------------------------------------------------------ | ----------------------------------- |
| Tránh trùng                             | Số thư mục cần bảng đăng ký; `task_id` (UUID) tự duy nhất    | Tự động, không cần đăng ký          |
| `task_id`                               | UUID ngắn, khác tên thư mục, khó nhớ khi trao đổi            | Trùng tên thư mục, dễ đọc (`KH-01`) |
| Đổi mức sau review chéo                 | Dời thư mục, lấy số mới trong level mới; `task_id` giữ nguyên | Dời thư mục; `task_id` giữ nguyên   |

## 4. Quy tắc "không lộ đề" khi đặt tên

Áp dụng cho mọi thứ AI thấy: `task.sol`, `description.md`, các file trong `task_files`.

| Không được                                                                        | Thay bằng                                             |
| --------------------------------------------------------------------------------- | ----------------------------------------------------- |
| Tên file, thư mục chứa tên lỗi (`reentrancy-bank`, `Lab1Reentrancy`)              | `task.sol`, tên thư mục theo mục 3                    |
| Tên contract, hàm, biến gợi ý lỗi (`VulnerableBank`, `unsafeWithdraw`, `noCheck`) | Tên theo nghiệp vụ (`Bank`, `withdraw`)               |
| Comment trong code (kể cả NatSpec)                                                | Bỏ hết. Số dòng đáp án tính sau khi bỏ                |
| Hậu tố `Fixed`, `Vulnerable`, `Original` trong `task.sol`                         | Chỉ dùng trong `reference/`                           |
| Chuỗi `require`/`revert` lộ ý đồ (`"reentrancy guard"`)                           | Thông báo trung tính hoặc custom error theo nghiệp vụ |

## 5. Thư mục `reference/`

Chứa tài liệu để soạn, review và chạy chứng minh lỗi. Có thể giữ tên thật và comment vì AI không bao giờ thấy.

| File                  | Bắt buộc | Nội dung                                                                                                                                                       |
| --------------------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `<Contract>.sol`      | Có       | Bản gốc có comment, cùng logic với `task.sol`                                                                                                                  |
| `<Contract>Fixed.sol` | Có       | Bản đã sửa lỗi                                                                                                                                                 |
| `<Contract>.t.sol`    | Có       | Test Foundry: tấn công thành công trên bản gốc, thất bại trên bản sửa. `exploit_test` trong `answer.json` trỏ tới file này, ví dụ `"reference/ClubFund.t.sol"` |
| `notes.md`            | Không    | Giải thích lỗi, kết quả Slither, ghi chú review                                                                                                                |

Ví dụ với bài ClubFund: `reference/ClubFund.sol`, `reference/ClubFundFixed.sol`, `reference/ClubFund.t.sol`. Test import bằng đường dẫn tương đối `./ClubFund.sol`.

## 6. Chạy test Foundry

Một `foundry.toml` ở gốc `benchmark/` cho cả kho đề, dùng chung một `lib/forge-std`:

```toml
[profile.default]
src = "."
test = "."
out = "out"
libs = ["../lib"]
solc_version = "0.8.24"
remappings = ["forge-std/=../lib/forge-std/src/"]
```

```bash
cd benchmark
forge build
forge test --match-path "level-2/KH-01/*" -vvv   # chạy 1 đề
forge test                                       # chạy cả kho
```

Đã thử với bài ClubFund (cùng lúc có `task.sol` và `reference/ClubFund.sol` đều khai báo contract `ClubFund`): build thành công và 2/2 test pass trên Foundry. Mỗi đề không cần một Foundry project riêng.

## 7. Đề mức 4 nhiều file (đề xuất)

Mức 4 cấy lỗi vào mã nguồn dự án thật, nên đề có nhiều file và tên file gốc có thể gợi ý lỗi. Đề xuất **giữ nguyên cấu trúc dự án trong `task/`**, không gộp thành 1 file (kiểu `forge flatten`), vì mức 4 đánh giá AI trên code thật nhiều file và file gộp sẽ rất dài.

### 7.1. Cấu trúc

```
benchmark/level-4/<thư mục đề>/
├── task/                 # AI thấy
│   ├── Vault.sol
│   ├── Router.sol
│   └── libraries/
│       └── Math.sol
├── description.md        # AI thấy: mô tả cả hệ thống, không chỉ 1 contract
├── answer.json
└── reference/
    ├── foundry.toml      # ngoại lệ: Foundry project riêng của đề
    ├── src/              # bản đầy đủ đã cấy lỗi, giữ comment
    ├── src-fixed/        # bản đã sửa
    ├── test/Exploit.t.sol
    └── notes.md          # repo gốc, commit hash, license, mô tả chỗ cấy
```

### 7.2. Quy tắc cho `task/`

| Vấn đề | Đề xuất |
| --- | --- |
| Lấy những file nào | Chỉ các contract trong phạm vi audit (thường là `src/`). Bỏ test, script, deploy, README, báo cáo audit cũ |
| Thư viện ngoài (OpenZeppelin, solmate) | Không copy vào `task/`, giữ dòng `import "@openzeppelin/..."`. Ghi tên thư viện và version trong `description.md` |
| Tên file | Giữ tên gốc của dự án. Chỉ đổi file có tên gợi ý đúng lỗi đã cấy, và sửa luôn các dòng `import` |
| Comment | Bỏ hết ở mọi file như mức 1-3. Bỏ bằng script để số dòng nhất quán |
| Code cấy vào | Tên hàm, biến mới theo phong cách của dự án, không gợi ý lỗi |
| `answer.json` | Bắt buộc ghi `file` cho từng lỗi. Số dòng tính trong file đó, sau khi đã bỏ comment |
| `task_files` | Liệt kê đủ mọi file `.sol` trong `task/` |

### 7.3. Chạy test

Dự án thật thường có thư viện và remapping riêng, nên đề mức 4 có Foundry project riêng trong `reference/` (ngoại lệ so với `foundry.toml` chung ở mục 6). Dự án gốc dùng Hardhat thì test chứng minh lỗi vẫn viết bằng Foundry. Cần thử thêm: `foundry.toml` chung đang có `src = "."` nên sẽ biên dịch cả `level-4/` và báo lỗi thiếu thư viện. Phải loại `level-4/` khỏi cấu hình chung, cách làm cụ thể sẽ thử khi có đề mức 4 đầu tiên.

### 7.4. Câu hỏi cho nhóm

| # | Câu hỏi | Ghi chú |
| --- | --- | --- |
| 1 | AI có thể đã thuộc dự án gốc. Có đổi tên dự án và các contract chính không, hay ưu tiên dự án ít nổi tiếng? | Model có thể đã thấy code gốc khi train rồi so với trí nhớ để tìm chỗ cấy. `created_at` không giúp được vì code gốc có từ trước |
| 2 | Giới hạn kích thước đề (số file, số dòng) là bao nhiêu? | Để vừa context của model |

## 8. Điểm cần nhóm chốt

| #   | Nội dung                                         | Liên quan                                                    |
| --- | ------------------------------------------------ | ------------------------------------------------------------ |
| 1   | Chọn phương án mã đề A hay B                     | My (ví dụ `task_id` trong schema)                            |
| 2   | Thư mục `results/<model>/<task_id>/run_<n>.json` | Đề xuất đổi tên tiếng Anh từ `ket_qua/<model>/<ma_de>/run_<n>.json` ở mục 8.1 [phân công](../../meeting/22-11-2026/phan_cong.md) (chạy thử Gemini, việc chung) |
| 3   | Quy ước đề mức 4 nhiều file                      | Mục 7, gồm 2 câu hỏi ở mục 7.4                               |
| 4   | AI nhận đề ở chế độ agent (đọc thư mục) hay API/chat (nhận nội dung trong prompt)? | Áp dụng cho mọi đề. Agent: phải copy `description.md` và các file trong `task_files` ra thư mục sạch, không trỏ vào thư mục đề vì agent sẽ đọc được `answer.json` và `reference/`. API/chat: cần quy ước ghi đường dẫn trước nội dung mỗi file để AI báo đúng `file`. Liên quan prompt của Thanh và đặc tả kiến trúc |

Sau khi nhóm duyệt sẽ thêm 1 đề mẫu hoàn chỉnh (ClubFund) vào `benchmark/` theo đúng quy ước này.
