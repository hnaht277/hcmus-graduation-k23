# SCHEMA JSON ĐÁP ÁN + MA TRẬN NGHIÊM TRỌNG

**Gồm 6 phần:**

1. Bảng mã loại lỗi (giá trị hợp lệ cho attribute `vuln_type`)
2. Ma trận nghiêm trọng (ảnh hưởng × mức lỗi)
3. Schema JSON đáp án (`answer_key.json`)
4. Ví dụ hoàn chỉnh
5. Vị trí trong luồng hoạt động
6. Phối hợp với các thành viên khác

---

## 1. Bảng mã loại lỗi

Đây là bộ từ vựng chung để mọi người gọi cùng một lỗi bằng cùng một tên, dùng ở 3 bước:

1. **Soạn/chuyển đề:** gán `vuln_type` cho từng lỗi trong `answer_key.json`. Lúc review chéo, kiểm tra mã đã gán có đúng không.
2. **Chấm điểm:** AI viết tên lỗi tùy ý ("re-entrancy", "CEI violation"…). Người chấm dùng cột "Tên gọi khác" để quy đổi về mã chuẩn, rồi so với đáp án để xét điều kiện "Đúng loại lỗi" (mục 7.2 luật chấm). Cảnh báo của Slither cũng quy đổi theo cách này.
3. **Tổng hợp, báo cáo:** thống kê tỷ lệ tìm đúng theo từng loại lỗi, tra sang mã SWC / OWASP khi viết báo cáo.

**Không lộ đề:** bảng này chỉ người soạn đề và người chấm dùng. Mã hay tên loại lỗi **không được** xuất hiện trong prompt, `task.sol`, `description.md`, tên file và tên thư mục đề (dùng `L1-001`, không dùng `L1-reentrancy`).

### 1.1. Cách làm

Nhóm tự đặt **mã loại lỗi riêng** (chữ thường, nối bằng `-`), mỗi mã ghi kèm mã **SWC Registry** và **OWASP Smart Contract Top 10: 2026** tương ứng. Attribute `vuln_type` **chỉ được dùng mã trong bảng 1.2**.

| Phương án             | Vì sao không dùng riêng                                                                                                 |
| --------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Chỉ dùng SWC          | SWC ngừng cập nhật từ 2020; không có mục cho lỗi logic nghiệp vụ, oracle, chia trước nhân (Lab 4, Lab 5 sẽ không có mã) |
| Chỉ dùng OWASP 2026   | Chỉ có 10 nhóm và khá rộng; đã bỏ DoS, front-running, randomness, nên một số đề sẽ không có mã                          |
| **Mã riêng + ánh xạ** | Phủ được mọi đề hiện có; vẫn tra ngược được sang 2 chuẩn quốc tế khi viết báo cáo                                       |

### 1.2. Bảng mã loại lỗi v1

| #   | Mã `vuln_type`               | Tên tiếng Việt                                             | SWC                       | OWASP SC 2026     | Tên gọi khác (dùng để quy đổi output AI)                                                                       |
| --- | ---------------------------- | ---------------------------------------------------------- | ------------------------- | ----------------- | -------------------------------------------------------------------------------------------------------------- |
| 1   | `reentrancy`                 | Gọi lại hàm trước khi cập nhật state                       | SWC-107                   | SC08              | re-entrancy, reentrant call, cross-function reentrancy, read-only reentrancy, CEI violation                    |
| 2   | `access-control`             | Thiếu / sai kiểm tra quyền                                 | SWC-105, SWC-106          | SC01              | missing access control, unprotected function, missing onlyOwner, unauthorized withdrawal, privilege escalation |
| 3   | `tx-origin-auth`             | Xác thực bằng `tx.origin`                                  | SWC-115                   | SC01              | tx.origin authentication, phishing via tx.origin                                                               |
| 4   | `unchecked-call-return`      | Không kiểm tra giá trị trả về của lời gọi ngoài            | SWC-104                   | SC06              | unchecked return value, unchecked transfer, unchecked low-level call, ignored return value                     |
| 5   | `arithmetic-precision`       | Sai số khi tính toán (chia trước nhân, làm tròn sai chiều) | không có                  | SC07              | divide before multiply, precision loss, rounding error, truncation                                             |
| 6   | `integer-overflow-underflow` | Tràn số                                                    | SWC-101                   | SC09              | overflow, underflow, unchecked block arithmetic                                                                |
| 7   | `business-logic`             | Sai logic nghiệp vụ (sai thứ tự kiểm tra, sai điều kiện)   | không có                  | SC02              | logic error, incorrect check order, wrong state validation, incorrect accounting                               |
| 8   | `input-validation`           | Thiếu kiểm tra đầu vào                                     | SWC-123                   | SC05              | missing input validation, missing zero-address check, missing bounds check                                     |
| 9   | `denial-of-service`          | Từ chối dịch vụ                                            | SWC-113, SWC-128          | (đã bỏ khỏi 2026) | DoS, unbounded loop, gas limit, DoS with failed call, griefing                                                 |
| 10  | `front-running`              | Phụ thuộc thứ tự giao dịch                                 | SWC-114                   | (không có)        | transaction order dependence, TOD, sandwich, MEV                                                               |
| 11  | `oracle-manipulation`        | Thao túng / dùng sai giá oracle                            | không có                  | SC03              | price manipulation, stale price, spot price oracle                                                             |
| 12  | `weak-randomness`            | Sinh số ngẫu nhiên yếu                                     | SWC-120                   | (đã bỏ khỏi 2026) | insecure randomness, predictable random, block.timestamp randomness                                            |
| 13  | `timestamp-dependence`       | Phụ thuộc `block.timestamp` / `block.number`               | SWC-116                   | (không có)        | block timestamp manipulation, time manipulation                                                                |
| 14  | `unsafe-delegatecall`        | `delegatecall` / proxy không an toàn                       | SWC-112, SWC-109          | SC10              | delegatecall to untrusted callee, storage collision, uninitialized proxy                                       |
| 15  | `signature-issue`            | Lỗi chữ ký (replay, malleability, xác thực sai)            | SWC-117, SWC-121, SWC-122 | (không có)        | signature replay, missing nonce, ecrecover returns zero                                                        |
| 16  | `unexpected-balance`         | Phụ thuộc số dư ETH có thể bị ép thay đổi                  | SWC-132                   | (không có)        | forced ether, selfdestruct balance, strict balance equality                                                    |
| 17  | `other`                      | Loại khác                                                  |                           |                   |                                                                                                                |

**Quy tắc khi dùng bảng:**

- Phân loại theo **nguyên nhân gốc**, không theo cách tấn công. Ví dụ: flash loan (OWASP SC04) chỉ là phương tiện, lỗi gốc thường là `oracle-manipulation` hoặc `business-logic`.
- Một lỗi chỉ gán **1 mã**. Nếu phân vân giữa 2 mã thì ghi mã chính vào `vuln_type`, mã còn lại vào `accepted_alt_types` (mục 3.3). Khi chấm, AI trả về mã nào trong số đó cũng tính đúng loại.
- Dùng `other` thì **bắt buộc** ghi rõ trong `description`. Nếu từ 2 đề trở lên cùng dùng `other` cho một loại lỗi thì bổ sung mã mới vào bảng (tăng phiên bản bảng).

---

## 2. Ma trận nghiêm trọng (ảnh hưởng × mức lỗi)

### 2.1. Hai trục đánh giá

**Trục 1: Ảnh hưởng (`impact`)** = nếu lỗi bị khai thác thì thiệt hại lớn cỡ nào.

| Bậc    | Định nghĩa                                                                                                          | Ví dụ                                                                                 |
| ------ | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| High   | Mất hoặc bị đánh cắp tài sản; tài sản bị **khóa vĩnh viễn** (không ai rút được); bị chiếm quyền điều khiển contract | Rút cạn quỹ (Lab 1, 2); chiếm `owner`; tiền thưởng kẹt vĩnh viễn                      |
| Medium | Mất tài sản có giới hạn hoặc có điều kiện; khóa quỹ **tạm thời**; từ chối dịch vụ (DoS); một chức năng chạy sai     | Làm tròn sai chiều, mỗi lần lệch một ít; hàm phân phối bị DoS nhưng có cách khắc phục |
| Low    | Không mất tài sản; ảnh hưởng nhỏ; chỉ vi phạm best practice                                                         | Thiếu event; rủi ro tập trung quyền vào admin                                         |

**Trục 2: Mức lỗi (`likelihood`)** = khả năng lỗi bị khai thác trên thực tế.

| Bậc    | Định nghĩa                                                                                          | Câu hỏi kiểm tra                                                               |
| ------ | --------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| High   | Ai cũng khai thác được, không cần điều kiện đặc biệt; hoặc lỗi tự xảy ra trong lúc dùng bình thường | Một tài khoản bất kỳ gọi hàm public là khai thác được?                         |
| Medium | Cần điều kiện cụ thể nhưng thực tế có thể gặp (thời điểm, trạng thái contract, số dư, loại token…)  | Cần chờ trạng thái nào đó, nhưng kẻ tấn công tự tạo được hoặc sớm muộn sẽ gặp? |
| Low    | Khó khai thác: cần quyền admin / role tin cậy, hoặc điều kiện rất hiếm                              | Chỉ người được tin cậy mới làm được, hoặc gần như không xảy ra?                |

### 2.2. Ma trận kết quả

| Mức lỗi \ Ảnh hưởng | **High** | **Medium** | **Low**       |
| ------------------- | -------- | ---------- | ------------- |
| **High**            | High     | Medium     | Low           |
| **Medium**          | High     | Medium     | Low           |
| **Low**             | Medium   | Low        | Informational |

**Cách đọc:** ảnh hưởng là mức trần (ảnh hưởng Low thì tối đa Low). Mức lỗi chỉ làm **hạ 1 bậc** khi là Low.

### 2.3. Quy tắc áp dụng cho kho đề

1. Mỗi lỗi ghi đủ `impact`, `likelihood`, `severity`. Giá trị `severity` phải khớp với ô tra được từ ma trận.
2. Mức nghiêm trọng của đề (`task_severity`) = mức cao nhất trong các lỗi của đề.
3. Lỗi dùng làm đáp án phải từ Low trở lên. Mức `Informational` chỉ dùng cho cảnh báo phụ.

### 2.4. Áp dụng thử cho 5 bài lab + 1 bài cuối

| Đề                    | Lỗi                                     | Ảnh hưởng | Mức lỗi | **Mức nghiêm trọng** | Lý do                                                                                                                    |
| --------------------- | --------------------------------------- | --------- | ------- | -------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Lab 1 – `Bank`        | `reentrancy` ở `withdraw`               | High      | High    | **High**             | Ai cũng triển khai contract tấn công rút cạn quỹ được                                                                    |
| Lab 2 – `Treasury`    | `access-control` ở `withdrawAll`        | High      | High    | **High**             | Hàm không có `onlyOwner`, ai cũng rút hết số dư được                                                                     |
| Lab 3 – `TokenVault`  | `unchecked-call-return` ở `deposit`     | High      | Medium  | **High**             | Cần token trả `false` thay vì revert (đề đã có sẵn token này); được ghi nhận tiền gửi khống rồi rút token của người khác |
| Lab 4 – `RewardPool`  | `arithmetic-precision` ở `distribute`   | High      | High    | **High**             | Có từ 2 staker trở lên thì phần thưởng luôn bị làm tròn về 0 và kẹt vĩnh viễn, không có hàm cứu (xem mục 6.2)            |
| Lab 5 – `MiniLending` | `business-logic` ở `withdrawCollateral` | High      | High    | **High**             | Kiểm tra sức khỏe khoản vay **trước** khi trừ collateral, nên rút hết collateral mà vẫn giữ khoản vay được               |

---

## 3. Schema JSON đáp án (`answer_key.json`)

Mỗi file `answer_key.json` mô tả 2 entity lồng nhau:

- **Task** (đề): thông tin chung của một đề. Mỗi file là đúng 1 Task. Attribute ở mục 3.2.
- **Vulnerability** (lỗi): từng lỗi cấy trong đề. Một Task có 1-N Vulnerability, nằm trong mảng `vulnerabilities`. Attribute ở mục 3.3.

```text
Task (key: task_id)
 ├─ origin_task_id ──► Task gốc (null nếu chính nó là đề gốc)
 └─ vulnerabilities: [ Vulnerability (key: id), Vulnerability, ... ]
```

### 3.1. Nguyên tắc thiết kế

| Nguyên tắc                                    | Cách làm trong schema                                                                 |
| --------------------------------------------- | ------------------------------------------------------------------------------------- |
| Tên attribute thống nhất                      | Tiếng Anh, kiểu `snake_case`                                                          |
| Một đề có thể có nhiều lỗi                    | Lỗi đặt trong mảng `vulnerabilities`, mỗi lỗi có `id` riêng để chấm riêng từng lỗi    |
| Chấm bằng script được                         | Kiểu dữ liệu và giá trị cố định (enum), kèm JSON Schema ở mục 3.5 để kiểm tra tự động |
| Đo được độ giảm qua từng mức của cùng một lỗi | `origin_task_id` nối biến thể về đề gốc, `transformations` ghi cách biến đổi          |
| Dùng được cho cả Mức 4 (nhiều file)           | `task_files` là mảng, mỗi lỗi có thể ghi `file`                                       |
| Hỗ trợ chuyển cấp Mức 2 → 3                   | Attribute `found_by` ghi lỗi do AI phát hiện thêm và được bổ sung sau review          |
| Không lộ đề                                   | `answer_key.json` nằm trong thư mục đề nhưng **không bao giờ** đưa cho AI (mục 8.3)   |

### 3.2. Task attributes

Các attribute không ghi "Tùy chọn" là bắt buộc.

| Attribute         | Type                                                            | Description                                                                                                                                                  |
| ----------------- | --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `schema_version`  | string                                                          | Cố định `"1.0"` cho v1                                                                                                                                       |
| `task_id`         | string                                                          | Mã đề nội bộ `L<mức>-<số>`, ví dụ `L1-001` (L = Level)                                                                                                       |
| `difficulty`      | integer 1–4                                                     | Mức độ khó, chốt khi review chéo                                                                                                                             |
| `origin_task_id`  | string hoặc `null`                                              | Mã đề gốc mà đề này được biến đổi ra; đề gốc ghi `null` (giải thích 3)                                                                                       |
| `transformations` | array các mã biến đổi                                           | Các phép biến đổi so với đề gốc; đề gốc ghi `[]` (bảng 3.4)                                                                                                  |
| `task_severity`   | `"High"` / `"Medium"` / `"Low"`                                 | Mức cao nhất trong `vulnerabilities` (mục 2.3)                                                                                                               |
| `source`          | `"lab"` / `"final_lab"` / `"new_task"` / `"real_project"`       | Nguồn của đề, để thống kê kho đề và so kết quả đề lấy từ lab với đề mới. `real_project` dành cho Mức 4                                                       |
| `author`          | string                                                          | Người soạn / chuyển đề                                                                                                                                       |
| `reviewer`        | string                                                          | Tùy chọn. Người review chéo                                                                                                                                  |
| `status`          | `"draft"` / `"changes_requested"` / `"reviewed"` / `"official"` | Chỉ đề `official` mới được đưa vào chạy AI. Điều kiện chuyển trạng thái ở mục 3.6                                                                            |
| `created_at`      | string `YYYY-MM-DD`                                             | Ngày tạo đề. Dùng để đối chiếu với training cutoff của model: đề tạo sau cutoff thì model không thể đã thấy đề                                               |
| `task_files`      | array các string `.sol`                                         | Danh sách file đưa cho AI. Mức 1–3 luôn là `["task.sol"]`; Mức 4 có thể nhiều file                                                                           |
| `vulnerabilities` | array (≥ 1 phần tử)                                             | Danh sách lỗi cấy trong đề (mục 3.3). Số lỗi có `severity` High/Medium là mẫu số của Recall chính; tổng số phần tử là mẫu số của Recall toàn bộ (chỉ số phụ) |

### 3.3. Vulnerability attributes (mỗi phần tử của `vulnerabilities`)

| Attribute            | Type                            | Description                                                                                                                                                          |
| -------------------- | ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`                 | string `V1`, `V2`…              | Định danh lỗi trong đề (V = Vulnerability; không dùng `L` để khỏi nhầm với tiền tố `task_id`)                                                                        |
| `vuln_type`          | string (mã ở bảng 1.2)          | Loại lỗi chính                                                                                                                                                       |
| `accepted_alt_types` | array các mã                    | Tùy chọn. Các mã khác cũng tính là "đúng loại" khi lỗi nằm giữa 2 loại (giải thích 2)                                                                                |
| `file`               | string                          | Tùy chọn. File chứa lỗi, phải nằm trong `task_files`; bỏ trống = `"task.sol"`. Bắt buộc khi `task_files` có từ 2 file trở lên                                        |
| `contract`           | string                          | Tên contract chứa lỗi                                                                                                                                                |
| `function`           | string                          | Tên hàm chứa lỗi. Trường hợp đặc biệt: `"constructor"`, `"receive"`, `"fallback"`, tên modifier (ví dụ `"onlyOwner"`); lỗi ở khai báo biến state thì ghi `"<state>"` |
| `line_start`         | integer ≥ 1                     | Dòng đầu của đoạn lỗi trong `task.sol` **đã bỏ comment** (giải thích 1)                                                                                              |
| `line_end`           | integer ≥ `line_start`          | Dòng cuối; lỗi 1 dòng thì bằng `line_start`                                                                                                                          |
| `impact`             | `"High"` / `"Medium"` / `"Low"` | Trục 1 của ma trận                                                                                                                                                   |
| `likelihood`         | `"High"` / `"Medium"` / `"Low"` | Trục 2 của ma trận                                                                                                                                                   |
| `severity`           | `"High"` / `"Medium"` / `"Low"` | Tra từ ma trận mục 2.2                                                                                                                                               |
| `description`        | string                          | 1–3 câu mô tả lỗi và cách khai thác (dành cho người chấm)                                                                                                            |
| `exploit_test`       | string                          | Đường dẫn file test Foundry chứng minh lỗi khai thác được, ví dụ `"reference/Exploit.t.sol"`                                                                         |
| `found_by`           | string                          | Tùy chọn, mặc định `"author"`. Lỗi do AI phát hiện thêm rồi được bổ sung sau review thì ghi `"ai:<model>"`, ví dụ `"ai:gemini-3.8-medium"`                           |

**Giải thích một số quyết định:**

1. **Khoảng dòng:** chỉ bao các câu lệnh trực tiếp tạo nên lỗi, tối đa 5 dòng. Khi chấm, dòng `d` AI báo là hợp lệ khi `line_start − 2 ≤ d ≤ line_end + 2`.
2. **`accepted_alt_types`:** chỉ người soạn đề điền, và điền **trước khi chấm**. Vị trí không có phương án thay thế: AI phải chỉ đúng hàm chứa lỗi (biên bản 22/11).
3. **`origin_task_id`:** luôn trỏ về đề gốc ban đầu, không trỏ về đề trung gian (L3-002 ← L2-005 ← L1-001 thì cả hai ghi `"L1-001"`), để lọc 1 lần là ra cả họ biến thể.

### 3.4. Mã biến đổi (giá trị hợp lệ cho `transformations`)

Bám theo ranh giới các mức ở mục 8.5 `phan_cong.md`:

| Mã                    | Ý nghĩa                                                     | Thường gặp ở |
| --------------------- | ----------------------------------------------------------- | ------------ |
| `rename`              | Đổi tên contract, hàm, biến                                 | Mức 2        |
| `change_context`      | Đổi bối cảnh nghiệp vụ (ví dụ ngân hàng → phần thưởng game) | Mức 2        |
| `extract_internal`    | Tách đoạn có lỗi ra hàm internal/private                    | Mức 2        |
| `use_modifier`        | Chuyển logic vào modifier                                   | Mức 2        |
| `use_library`         | Chuyển logic vào library                                    | Mức 2        |
| `reorder_statements`  | Đổi thứ tự câu lệnh nhưng giữ nguyên lỗi                    | Mức 2        |
| `multi_function`      | Lỗi chỉ khai thác được khi kết hợp ≥ 2 hàm public           | Mức 3        |
| `multi_contract`      | Lỗi chỉ khai thác được khi kết hợp ≥ 2 contract             | Mức 3        |
| `inject_into_project` | Cấy lỗi vào mã nguồn dự án thật                             | Mức 4        |
| `other`               | Phép biến đổi khác, ghi rõ trong `description` của lỗi      |              |

Đề gốc ghi `transformations: []`. Đề có `origin_task_id` khác `null` thì `transformations` phải có ít nhất 1 phần tử.

### 3.5. JSON Schema (để kiểm tra tự động)

Quy định cấu trúc cho mọi file `answer_key.json` trong repo, lưu tại [schema/answer_key.schema.json](schema/answer_key.schema.json). Thêm `"$schema": "../../schema/answer_key.schema.json"` vào đầu mỗi `answer_key.json` thì VS Code tự gợi ý và báo lỗi; script có thể kiểm tra bằng Python `jsonschema`.

**Những ràng buộc JSON Schema không tự kiểm tra được** (người review kiểm tra tay, hoặc viết thêm script nhỏ):

- `line_end ≥ line_start` và `line_end − line_start ≤ 4` (tối đa 5 dòng)
- Các `id` trong `vulnerabilities` không trùng nhau
- `severity` = ô tra từ ma trận với (`likelihood`, `impact`); `task_severity` = mức cao nhất trong các lỗi
- `origin_task_id` là `null` thì `transformations` là `[]`; ngược lại `transformations` có ≥ 1 phần tử và `origin_task_id` phải là mã của một đề gốc có thật
- Mức 1–3 thì `task_files` = `["task.sol"]`; `task_files` có ≥ 2 file thì mỗi lỗi phải có `file` nằm trong `task_files`
- `contract`, `function`, số dòng khớp thật với `task.sol` **sau khi bỏ comment**

### 3.6. Trạng thái đề (`status`)

| Chuyển trạng thái                          | Người làm         | Điều kiện                                                                                                                                                                                                                                                  |
| ------------------------------------------ | ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| (mới tạo) → `draft`                        | Người soạn đề     | Có đủ `task.sol`, `description.md`, `answer_key.json`, `reference/`. Chưa ai review                                                                                                                                                                        |
| `draft` → `reviewed`                       | Người review chéo | Đạt **toàn bộ** checklist bên dưới; điền `reviewer`. Nếu `reviewer` đã có tên (đề sửa lại) thì chính người đó review                                                                                                                                       |
| `reviewed` → `official`                    | Người review chéo | `exploit_test` của **mọi** lỗi trong `vulnerabilities` chạy pass bằng Foundry trong Docker (đề tài: chỉ đề khai thác được mới vào kho), theo image và lệnh chuẩn ở mục "Chạy trong Docker" của `benchmark/README.md`; ghi kết quả vào `reference/notes.md` |
| `draft` / `reviewed` → `changes_requested` | Người review chéo | Không đạt checklist hoặc có `exploit_test` fail. Điền `reviewer`, ghi lý do vào task Jira của đề để người soạn sửa                                                                                                                                         |
| `changes_requested` → `draft`              | Người soạn đề     | Đã sửa hết các mục trong task Jira. **Giữ nguyên `reviewer`**, báo lại cho `reviewer`                                                                                                                                                                      |

- `draft` + `reviewer` trống = đề mới, chưa ai review. `draft` + `reviewer` có tên = đề đã sửa, chờ đúng người đó review lại (tránh review trùng hoặc đổi người giữa chừng).
- Review lại vẫn đi đủ 2 bước: đạt checklist → `reviewed`, mọi `exploit_test` pass → `official`.
- Không có trạng thái "loại hẳn": đề không thể sửa thì xóa thư mục đề và ghi vào bảng "Đổi mã" của `benchmark/README.md` (mã cũ không dùng lại).

**Checklist review chéo**

- [ ] `task.sol` compile được, đã bỏ hết comment
- [ ] Tên file, `contract`, `function`, biến không gợi ý loại lỗi (mục 1, "Không lộ đề")
- [ ] `description.md` có 2–3 câu đúng template, không nhắc tới lỗi
- [ ] `answer_key.json` pass JSON Schema và các ràng buộc kiểm tay ở mục 3.5; `vuln_type`, `contract`, `function`, `line_start`/`line_end` khớp `task.sol` đã bỏ comment
- [ ] Có `exploit_test` cho từng lỗi, nằm trong `reference/`
- [ ] `difficulty` đúng ranh giới các mức (mục 8.5 `phan_cong.md`); `impact`, `likelihood`, `severity`, `task_severity` đúng ma trận mục 2
- [ ] Không có lỗi phụ ngoài ý muốn (nếu có thì thêm vào `vulnerabilities` hoặc sửa code)

---

## 4. Ví dụ hoàn chỉnh

### 4.1. Lab 1 (`Bank`): 1 lỗi, 1 khoảng dòng

`task.sol` (đã bỏ dòng `// SPDX-License-Identifier` ở đầu file gốc, nên mọi dòng lùi lên 1 so với bản gốc):

```solidity
 1  pragma solidity ^0.8.20;
 2
 3  contract Bank {
 4      mapping(address => uint256) public balances;
 5
 6      function deposit() external payable {
 7          balances[msg.sender] += msg.value;
 8      }
 9
10      function withdraw() external {
11          uint256 amount = balances[msg.sender];
12          require(amount > 0, "No balance");
13
14          (bool ok, ) = msg.sender.call{value: amount}("");
15          require(ok, "Transfer failed");
16
17          balances[msg.sender] = 0;
18      }
19  }
```

`answer_key.json`:

```json
{
  "$schema": "../../schema/answer_key.schema.json",
  "schema_version": "1.0",
  "task_id": "L1-001",
  "difficulty": 1,
  "origin_task_id": null,
  "transformations": [],
  "task_severity": "High",
  "source": "lab",
  "author": "My",
  "status": "draft",
  "created_at": "2026-11-26",
  "task_files": ["task.sol"],
  "vulnerabilities": [
    {
      "id": "V1",
      "vuln_type": "reentrancy",
      "contract": "Bank",
      "function": "withdraw",
      "line_start": 14,
      "line_end": 17,
      "impact": "High",
      "likelihood": "High",
      "severity": "High",
      "description": "withdraw gửi ETH cho msg.sender (dòng 14) trước khi đặt balances về 0 (dòng 17). Contract tấn công gọi lại withdraw trong receive() để rút nhiều lần đến khi cạn quỹ.",
      "exploit_test": "reference/Lab1Reentrancy.t.sol",
      "found_by": "author"
    }
  ]
}
```

→ Khi chấm: AI báo `reentrancy` (hoặc tên tương đương ở bảng 1.2), ở `Bank.withdraw`, dòng trong khoảng **12–19** thì tính là **Tìm đúng**.

### 4.2. Một biến thể Mức 2 của Lab 1 (minh họa)

Giả sử từ Lab 1 (`L1-001`) viết lại thành bối cảnh game và tách phần chuyển tiền ra hàm internal. Phần cấp đề:

```json
{
  "task_id": "L2-001",
  "difficulty": 2,
  "origin_task_id": "L1-001",
  "transformations": ["change_context", "rename", "extract_internal"],
  "task_files": ["task.sol"]
}
```

Phần lỗi:

```json
{
  "id": "V1",
  "vuln_type": "reentrancy",
  "contract": "QuestReward",
  "function": "_payout",
  "line_start": 41,
  "line_end": 44,
  "impact": "High",
  "likelihood": "High",
  "severity": "High",
  "description": "Ví dụ minh họa: hàm internal _payout gửi ETH trước khi cập nhật state; claimLoot (public) gọi _payout ở dòng 30.",
  "exploit_test": "reference/Exploit.t.sol"
}
```

→ AI phải chỉ ra `QuestReward._payout`. Chỉ ra `claimLoot` (hàm public gọi `_payout`) thì tính sai, vì không đúng hàm chứa lỗi.

---

## 5. Vị trí trong luồng hoạt động

| Bước                                 | Ma trận nghiêm trọng (mục 2)                                                                               | Schema `answer_key.json` (mục 3)                                                                                                                                          |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Soạn / cấy đề**                 | Người soạn tra ma trận để gán `impact`, `likelihood`, ra `severity` của từng lỗi và `task_severity` của đề | Người soạn viết đáp án theo schema                                                                                                                                        |
| **2. Review + kiểm chứng (Foundry)** | Người review kiểm tra mức nghiêm trọng có khớp ma trận không                                               | VS Code kiểm tra file theo schema. Đạt checklist thì `status` thành `reviewed`; mọi `exploit_test` pass thì thành `official`; không đạt thì `changes_requested` (mục 3.6) |
| **3. Chạy AI**                       | Không dùng                                                                                                 | Chỉ chạy đề `official`. Chỉ gửi các file trong `task_files`; `answer_key.json` không bao giờ gửi cho AI                                                                   |
| **4. Chấm điểm**                     | Lọc cảnh báo của AI và Slither: High/Medium vào điểm chính, Low/Informational đưa đi review thủ công       | So từng phát hiện của AI với `vuln_type`, `function`, khoảng dòng ±2                                                                                                      |
| **5. Báo cáo**                       | Thống kê tỷ lệ tìm đúng theo mức nghiêm trọng                                                              | Nhóm kết quả theo `difficulty`, `origin_task_id` (cùng một lỗi qua các mức), `vuln_type`, `source`                                                                        |

Tóm lại: **ma trận** dùng để xếp hạng mức nghiêm trọng, ở bước soạn đề và bước lọc khi chấm. **Schema** là đáp án chuẩn, đi xuyên suốt từ soạn đề đến báo cáo, chỉ không bao giờ đến tay AI.

---

## 6. Phối hợp với các thành viên khác

### 6.1. Quang (luật chấm, định dạng kết quả AI)

- Tên attribute trong đáp án đã đổi sang tiếng Anh (`loai_loi` → `vuln_type`, `ham` → `function`, `muc_nghiem_trong` → `severity`…). Cần cập nhật luật chấm mục 7.1 cho khớp.
- Bảng mã loại lỗi 1.2 dùng chung với luật chấm (mục 7.1 phân công). Quang có thể bổ sung cột "Tên gọi khác" trong lúc chấm.
- Luật ±2 áp lên cặp `line_start`/`line_end` như giải thích 1 mục 3.3.
- Cần Quang đồng ý đưa `accepted_alt_types` vào luật chấm.
- Đề xuất mỗi phát hiện trong output AI dùng cùng tên attribute với đáp án để script so khớp dễ:

| Attribute trong output AI             | So với attribute trong đáp án                                                                |
| ------------------------------------- | -------------------------------------------------------------------------------------------- |
| `vuln_type` (AI viết tự do)           | Quy đổi về mã bảng 1.2 qua cột "Tên gọi khác", rồi so với `vuln_type` + `accepted_alt_types` |
| `contract`, `function`                | So khớp chính xác                                                                            |
| `line` (1 số)                         | Hợp lệ khi nằm trong [`line_start − 2`, `line_end + 2`]                                      |
| `severity` (thêm mức `Informational`) | Dùng để lọc: High/Medium vào điểm chính, Low/Informational vào danh sách review thủ công     |
| `description`                         | Người chấm đọc khi cần xác minh                                                              |

### 6.2. Thanh (prompt, chuyển Lab 4, đặc tả "không lộ đề")

- Prompt chuẩn hóa **không được** liệt kê bảng mã loại lỗi cho AI (như vậy là gợi ý loại lỗi). AI viết tên lỗi tự do, người chấm quy đổi sau.
- **Lỗi DoS phụ ở Lab 4** (checklist 8.4 "không có lỗi phụ"): `RewardPool.distribute` lặp qua toàn bộ `stakers`, mảng này ai cũng thêm phần tử được qua `stake()` → `denial-of-service` tiềm ẩn. Hàm chỉ owner gọi và cần rất nhiều staker mới hết gas, nên nếu giữ thì ghi vào đáp án mức Low/Medium; nếu không, AI báo lỗi này sẽ bị tính FP oan.
- **Chế độ agent:** agent có thể tự mở mọi file trong thư mục. Chỉ copy `task.sol` (và `description.md`) vào thư mục làm việc riêng, **không** cho agent truy cập thư mục đề có `answer_key.json` và `reference/`. Cần ghi vào đặc tả "không lộ đề".

### 6.3. Khang (quy ước mã đề, file đề)

- `task_id` theo quy ước mã đề của Khang (ví dụ `L1-001`).
- Quy ước đặt tên file cho đề Mức 4 nhiều file (tên file dự án thật có thể gợi ý lỗi): Khang bổ sung sau.s
