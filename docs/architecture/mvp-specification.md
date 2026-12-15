# Đặc tả MVP: phạm vi, use case và đầu vào/đầu ra

Phiên bản: v1 dự thảo, chờ nhóm review. Ticket [SCRUM-35](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-35).

Căn cứ: [biên bản họp 22/11/2026](../../meeting/22-11-2026/Meeting_22_11_2026.md), [tổng quan đề tài](../project-overview.md), [quy ước đặt tên và thư mục](../benchmark-conventions/naming-and-folder-structure.md), [schema đáp án](../benchmark-conventions/answer-schema-and-severity-matrix.md), [luật chấm](../evaluation/scoring-rules.md), [checklist đầu vào AI](../benchmark-description/input-disclosure-checklist.md), [prompt đánh giá](../evaluation/evaluation-prompt.md) và [quy trình chạy Gemini pilot](../evaluation/execution-protocol.md) của SCRUM-19.

Ký hiệu giống luật chấm: `[BB]` là nội dung đã chốt trong biên bản họp 22/11, `[ĐX]` là đề xuất của mình, chờ nhóm duyệt.

**Mục lục:**

1. [Mục tiêu MVP](#1-mục-tiêu-mvp)
2. [Phạm vi](#2-phạm-vi)
3. [Actor](#3-actor)
4. [Use case](#4-use-case)
5. [Đầu vào hệ thống](#5-đầu-vào-hệ-thống)
6. [Dữ liệu gửi cho AI](#6-dữ-liệu-gửi-cho-ai)
7. [Đầu ra](#7-đầu-ra)
8. [Ranh giới dữ liệu và nơi lưu đáp án](#8-ranh-giới-dữ-liệu-và-nơi-lưu-đáp-án)
9. [Ràng buộc "không lộ đề" ở mức hệ thống](#9-ràng-buộc-không-lộ-đề-ở-mức-hệ-thống)
10. [Ghi nhận lỗi do Slither tìm ra](#10-ghi-nhận-lỗi-do-slither-tìm-ra)

---

## 1. Mục tiêu MVP

MVP cho một model AI giải các đề trong kho, chấm theo luật chấm v1 và ra con số đầu tiên theo mức độ khó, có so với Slither. Theo lịch 7 tháng, phần này thuộc T2: kho mẫu, bộ kiểm chứng, đề mức 1-2 và script gọi AI đầu tiên.

MVP là phần lõi của hệ thống: nhập và kiểm chứng đề, chạy AI và Slither, chấm điểm, xuất kết quả. MVP chạy bằng CLI, chưa có web frontend. Thầy đã xác nhận giai đoạn này chỉ cần script chạy được, chưa cần thiết kế kỹ giao diện web. Giao diện web và dashboard làm sau, ở T4 theo lịch, dùng lại phần lõi và dữ liệu của MVP.

- `[BB]` Đầu vào của MVP là mã nguồn contract (`.sol`) kèm 2-3 câu mô tả chức năng, chưa nhận model làm đầu vào.
- "Chưa nhận model" nghĩa là người dùng chưa chọn model, chưa nhập API key và chưa đặt ngân sách. Model dùng để chạy được cấu hình cố định. Đợt đầu là Gemini 3.8 Flash (`gemini-3.8-flash`) theo [quy trình chạy của SCRUM-19](../evaluation/execution-protocol.md).

## 2. Phạm vi

### 2.1. Theo module

So với 5 module trong [tổng quan đề tài](../project-overview.md):

| Module           | Trong MVP                                                                                                                        | Để sau MVP                                                                                                                   |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| 1. Kho mẫu lỗi   | Nhập đề theo quy ước, kiểm tra cấu trúc và schema; liệt kê, lọc đề theo mức độ khó, loại lỗi, mức nghiêm trọng bằng CLI          | Giao diện web duyệt và xem code, đáp án, test (T4)                                                                           |
| 2. Bộ cấy lỗi    | Không có                                                                                                                         | Toàn bộ (T3)                                                                                                                 |
| 3. Bộ kiểm chứng | Chạy `exploit_test` bằng Foundry trong Docker, lưu kết quả và log vào `results/verification/`; chỉ đề `official` có bằng chứng kiểm chứng pass còn hiệu lực mới vào kho đề và được chạy đánh giá | Kiểm chứng đề mức 4 có Foundry project riêng                                                                                 |
| 4. Bộ đánh giá   | Chế độ hỏi một lần; một model cấu hình sẵn; 3-5 lượt mỗi đề; chạy Slither; ghi token và chi phí mỗi lượt; tự ghép cặp theo luật chấm; hàng chờ rà soát thủ công | Chọn model, nhập API key, đặt ngân sách trên giao diện; nhiều model; chế độ AI tự đọc (Harness, agent) |
| 5. Dashboard     | Tính điểm theo lượt, theo đề, theo mức độ khó và mức nghiêm trọng; so với Slither; xuất CSV và bảng tóm tắt trên terminal        | Dashboard web (T4): biểu đồ, xem phát hiện của AI cạnh đáp án có tô sáng dòng code; xuất PDF; chế độ luyện tập cho người học |

### 2.2. Giới hạn khác

| Giới hạn            | Trong MVP                                                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Loại đề             | Đề một file `task.sol` (mức 1-3). Đề mức 4 nhiều file (`task/`, `dependencies.md`) để sau, vì cần Foundry project riêng. |
| Nguồn đề            | `[ĐX]` Thư mục `benchmark/` trên branch `dev`. Git là nơi lưu chính; hệ thống chỉ đọc, không ghi ngược vào `benchmark/`. Kho đề là danh sách đề được chạy, định nghĩa ở đầu mục 4. |
| Ngôn ngữ đầu vào AI | Tiếng Anh cho prompt và mô tả, theo [checklist đầu vào AI](../benchmark-description/input-disclosure-checklist.md).             |
| Người dùng          | `[ĐX]` Nhóm dùng nội bộ, chưa có đăng nhập và phân quyền.                                                                       |
| Giao diện           | Chưa có web frontend. Mọi use case chạy bằng CLI, kết quả lưu thành file JSON và CSV. Web làm ở T4.                      |

## 3. Actor

| Actor                | Loại           | Vai trò trong MVP                                                               |
| -------------------- | -------------- | ------------------------------------------------------------------------------- |
| Nghiên cứu viên      | Chính `[BB]`   | Chạy đánh giá AI và Slither, rà soát cảnh báo, xem và xuất kết quả              |
| Đội audit            | Chính `[BB]`   | Duyệt kho đề, xem kết quả theo loại lỗi và mức độ khó để biết model nào phù hợp |
| Người quản lý kho đề (người ra đề) | Nội bộ | Thành viên nhóm soạn đề, đưa đề vào `benchmark/` trên `dev` và chạy kiểm chứng; review đề và rà soát cảnh báo |
| Người học            | Phụ `[BB]`     | Ngoài MVP                                                                       |
| Nhà cung cấp AI      | Hệ thống ngoài | Nhận dữ liệu đầu vào qua API, trả phản hồi                                      |
| Foundry, Slither     | Công cụ        | Chạy trong Docker để kiểm chứng đề và để so sánh                                |

## 4. Use case

Bản chính của use case (actor, tiền điều kiện, luồng chính, ngoại lệ, kết quả) nằm ở [sơ đồ use case](../erd-usecase/use-case.md). Mục này chỉ giữ định nghĩa kho đề và danh sách use case trong MVP.

**Kho đề** là danh sách đề hệ thống cho phép chạy đánh giá: đề có `status: official` **và** bằng chứng kiểm chứng pass được người chạy xác nhận còn hiệu lực theo mục 7.5, gồm quy tắc chuyển tiếp cho bằng chứng cũ. Thư mục `benchmark/` trên branch `dev` chỉ là nơi lưu mã nguồn đề; đề đã merge vào `dev` chưa chắc đã ở trong kho đề.

| ID    | Use case                                                                                                          | Actor                                            |
| ----- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| UC-01 | [Kiểm tra và kiểm chứng đề](../erd-usecase/use-case.md#21-uc-01-kiểm-tra-và-kiểm-chứng-đề)                         | Người quản lý kho đề                             |
| UC-02 | [Xem đề và kết quả kiểm chứng](../erd-usecase/use-case.md#22-uc-02-xem-đề-và-kết-quả-kiểm-chứng)                   | Nghiên cứu viên, đội audit, người quản lý kho đề |
| UC-03 | [Chạy AI và Slither giải đề, chấm điểm](../erd-usecase/use-case.md#23-uc-03-chạy-ai-và-slither-giải-đề-chấm-điểm) | Nghiên cứu viên                                  |
| UC-04 | [Review thủ công kết quả](../erd-usecase/use-case.md#24-uc-04-review-thủ-công-kết-quả)                             | Nghiên cứu viên, người quản lý kho đề            |
| UC-05 | [Xem báo cáo, so sánh model, xuất CSV/PDF](../erd-usecase/use-case.md#25-uc-05-xem-báo-cáo-so-sánh-model-xuất-csvpdf) | Nghiên cứu viên, đội audit                       |

## 5. Đầu vào hệ thống

### 5.1. Đề benchmark

Mỗi đề là một thư mục theo [quy ước đặt tên và thư mục](../benchmark-conventions/naming-and-folder-structure.md#2-các-file-trong-một-đề):

| File              | Bắt buộc | Hệ thống dùng để                                                |
| ----------------- | -------- | --------------------------------------------------------------- |
| `task.sol`        | Có       | Gửi cho AI, chạy Slither, đối chiếu số dòng khi chấm            |
| `description.md`  | Có       | Gửi cho AI                                                      |
| `answer_key.json` | Có       | Lọc, thống kê, chấm điểm. Không bao giờ gửi AI                  |
| `reference/`      | Có       | Kiểm chứng (UC-01), cho người xem (UC-02). Không bao giờ gửi AI |

Đề mức 4 có thêm `dependencies.md` (tên và version thư viện ngoài, AI được thấy) theo [mục 7 quy ước](../benchmark-conventions/naming-and-folder-structure.md#7-đề-mức-4-nhiều-file). MVP chưa nhận đề mức 4 (mục 2.2) nên chưa dùng file này.

### 5.2. Cấu hình lượt chạy

`[ĐX]` Ở MVP, cấu hình nằm trong một file cấu hình của hệ thống, người dùng không nhập trên giao diện. Giá trị lấy theo [mục 2 quy trình chạy](../evaluation/execution-protocol.md#2-cấu-hình-chung-của-pilot) của SCRUM-19 (nhóm đã chốt ngày 15/12/2026). Đợt pilot dùng:

| Thiết lập        | Giá trị pilot                                                                         |
| ---------------- | ------------------------------------------------------------------------------------- |
| Model ID         | `gemini-3.8-flash`                                                                    |
| Cách gọi         | Gemini API `generateContent`                                                          |
| Sinh nội dung    | `thinkingLevel: MEDIUM`, `maxOutputTokens: 8192`; không gửi temperature, topP, topK, seed |
| Timeout          | 120 giây                                                                              |
| Prompt           | `scrum-19-prompt-0.1.0`                                                               |
| Số lượt mỗi đề   | 3                                                                                     |
| Chi phí          | Chỉ Free Tier; hết quota thì dừng và báo                                              |

Ngoài các giá trị trên, cấu hình của hệ thống cần thêm danh sách `task_id` cần chạy, `batch_id` của đợt và tên thư mục `model-slug`. API key đặt trong biến môi trường của máy chạy, không ghi vào file cấu hình hay repo.

## 6. Dữ liệu gửi cho AI

`[BB]` Mỗi lượt AI chỉ nhận đúng ba phần:

| Phần             | Nguồn                                      | Ghi chú                                    |
| ---------------- | ------------------------------------------ | ------------------------------------------ |
| Prompt chuẩn hóa | Khối `text` trong [prompt đánh giá](../evaluation/evaluation-prompt.md) | Giống nhau cho mọi đề, mọi model, mọi lượt |
| Mô tả chức năng  | Nội dung `description.md`                  | 2-3 câu tiếng Anh, giữ nguyên văn          |
| Mã nguồn         | Nội dung các file trong `task_files`       | Ở MVP là `task.sol`                        |

Cách ghép theo mục 3 [quy trình chạy](../evaluation/execution-protocol.md#3-đóng-gói-đầu-vào): một thông điệp user duy nhất gồm prompt, dòng `Functional description:` và nguyên văn mô tả, rồi dòng `Source file: task.sol` và nội dung file trong code fence. Giữ đúng bytes của `task.sol`, không thêm số dòng, không format lại code. AI tự đếm dòng từ 1 trong nội dung file, không tính heading hay fence. Tên file gửi AI luôn là `task.sol`.

Khi có đề mức 4, dữ liệu gửi AI có thêm nội dung `dependencies.md` và nhiều file trong `task/`, kèm câu chung trong prompt giải thích file này. Phần đó nằm ngoài MVP.

`[BB]` Những thứ không bao giờ có trong dữ liệu gửi AI:

| Không gửi                                                                | Lý do                                     |
| ------------------------------------------------------------------------ | ----------------------------------------- |
| `answer_key.json`, bản sửa, file test, mọi thứ trong `reference/`        | Lộ đáp án                                 |
| Comment trong code (kể cả NatSpec, SPDX)                                 | Có thể gợi ý lỗi; đã bỏ từ bước soạn đề   |
| Tên loại lỗi, bảng mã loại lỗi, ma trận nghiêm trọng                     | Gợi ý loại lỗi cần tìm                    |
| `task_id`, `difficulty`, `task_severity`, `source`, đường dẫn trong repo | `task_id` và đường dẫn chứa mức độ khó    |
| Log Foundry, báo cáo Slither, phản hồi AI của lượt trước                 | Lộ kết quả hoặc tạo lịch sử giữa các lượt |

## 7. Đầu ra

### 7.1. Phản hồi AI

Theo [định dạng phản hồi AI](../evaluation/scoring-rules.md#định-dạng-phản-hồi-ai) trong luật chấm: một đối tượng JSON có mảng `findings`, mỗi phát hiện gồm `vuln_type`, `contract`, `function`, `line`, `severity`, `description`. Không có phát hiện thì trả `{"findings": []}`.

### 7.2. Bản ghi lượt chạy

Theo mục 6 [quy trình chạy](../evaluation/execution-protocol.md#6-lưu-và-bàn-giao-kết-quả) của SCRUM-19, mỗi lượt có một thư mục riêng, lưu trên branch tạo từ `dev`:

```text
results/<batch-id>/<model-slug>/<task_id>/run-<n>/
├── input/                  # snapshot đúng dữ liệu đã gửi
│   ├── prompt.txt
│   ├── description.md
│   ├── task.sol
│   ├── request-manifest.json
│   └── request.json        # request body, đã bỏ thông tin xác thực
├── metadata.json           # theo run-metadata-template.json
├── run_<n>.json            # nguyên văn phản hồi, chỉ khi có nội dung
├── run-<n>-log.md          # bắt buộc khi có lỗi hoặc thử lại
└── provider-response.json  # nếu nhà cung cấp trả về
```

`metadata.json` theo [mẫu metadata](../evaluation/run-metadata-template.json). Những trường hệ thống dùng nhiều nhất:

| Trường                     | Dùng để                                                                              |
| -------------------------- | ------------------------------------------------------------------------------------ |
| `requested_model_id`, `configuration` | Biết chính xác model và cấu hình của lượt                                 |
| `prompt_version`, `protocol_version`  | Biết lượt chạy theo phiên bản prompt và quy trình nào                     |
| `benchmark_revision`       | Commit Git đầy đủ của `benchmark/` trên `dev` khớp với snapshot đầu vào đã gửi AI/Slither              |
| `answer_key_revision`      | Biết lượt được chấm theo phiên bản đáp án nào, để chấm lại khi đáp án thay đổi        |
| `artifacts.*.sha256`       | Kiểm tra mọi lượt, mọi model của cùng đề nhận cùng một đầu vào                        |
| `attempts`                 | Ghi từng lần gửi, kể cả các lần thử lại khi không nhận được nội dung                  |
| `execution_result`, `format_check` | `content_received` hoặc `no_response`; định dạng `valid` hoặc `invalid`        |
| `started_at`, `finished_at` | Thời gian chạy của lượt                                                             |
| `usage`                    | Token và chi phí nhà cung cấp trả về. Đợt pilot dùng Free Tier nên chi phí tiền bằng 0, vẫn lưu số token |

Thầy yêu cầu mỗi lần chạy lưu đủ model và phiên bản model, prompt, phiên bản kho đề, chi phí và thời gian, để sau này chạy lại kiểm tra được. `benchmark_revision` lưu commit Git đầy đủ chứa bản đề lấy từ `dev`, khớp snapshot đầu vào thực tế. Trường này giữ nguyên khi chấm lại; `answer_key_revision` ghi phiên bản đáp án dùng để chấm và có thể thay đổi sau review. Cách ghi và kiểm tra theo [quy trình chạy, mục 3 và mục 6](../evaluation/execution-protocol.md).

`[ĐX]` Slither lưu tại `results/<batch-id>/slither/<task_id>/run-1/`, dùng `slither-output.json` cho output gốc và `findings.json` cho bản chuẩn hóa; metadata/log theo [quy trình Slither](../evaluation/execution-protocol.md#chạy-slither).

### 7.3. Kết quả chấm

Mỗi phát hiện, mỗi lỗi `FN`, mỗi lượt `invalid_format` và mỗi lượt `no_response` là một dòng theo cột của [bảng chấm chung](../evaluation/examples/sample-scoring.csv): `task_id`, `model`, `run_number`, `vuln_type`, `contract`, `function`, `line`, `result`, `reason`, `reviewer`. Mã `result` và `reason` theo [bảng mã chấm điểm](../evaluation/scoring-codes.md).

`[ĐX]` Một lượt hỏng có đúng một dòng trạng thái (`invalid_format` hoặc `no_response`) và một dòng `FN` cho mỗi lỗi High/Medium trong đáp án. Dòng trạng thái không cộng thêm vào số cảnh báo; lượt vẫn tính vào tổng số lượt. Lượt chưa chạy do hết ngân sách/quota không có dòng chấm.

### 7.4. Báo cáo tổng hợp

Theo góp ý của thầy, báo cáo không chỉ ra một con số chung mà chia nhỏ để thấy tỷ lệ tìm đúng thay đổi thế nào từ mức 1 sang mức 2, 3, 4:

| Nội dung             | Cách trình bày                                                                                                         |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Tỷ lệ tìm đúng       | Chia theo mức độ khó (`difficulty`), theo loại lỗi (`vuln_type`) và theo mức nghiêm trọng                               |
| Số đếm               | Luôn ghi số đếm kèm phần trăm, ví dụ "8/20 đề (40%)", vì kho còn nhỏ                                                  |
| Độ ổn định           | `[ĐX]` Một lượt tìm được đề khi mọi lỗi High/Medium đều là TP. Báo số đề tìm được ở 3/3, 1–2/3, 0/3 lượt (tổng quát theo N lượt), kèm số đếm và %; báo riêng đề chưa đủ lượt hoặc không có lỗi High/Medium |
| Báo nhầm             | Tổng FP qua mọi lượt / số đề đã chạy ít nhất một lượt, bên cạnh Precision cộng dồn |
| Lượt hỏng            | Số lượt `invalid_format` + `no_response` / tổng lượt đã thực hiện theo model, ví dụ 2/30 lượt (6.7%); ghi thêm số lượt từng loại |
| Chi phí              | `[ĐX]` Tổng chi phí model trong đợt / số đề tìm đúng ít nhất một lượt; báo thêm token / cùng số đề. Không tìm được đề thì N/A; pilot Free Tier có chi phí tiền bằng 0 |
| So sánh              | AI và Slither đặt cạnh nhau trên cùng các chỉ số                                                                      |
| Cảnh báo phụ         | Số cảnh báo Low/Informational của AI và Slither, kết quả rà soát                                                                       |

`[ĐX]` Recall = `Σ TP / Σ (TP + FN)`, Precision = `Σ TP / Σ (TP + FP)` trong phạm vi báo cáo; cộng dồn rồi chia, không lấy trung bình từng lượt. Lượt hỏng đóng góp `FN`; Precision chỉ là `N/A` khi cả phạm vi không có cảnh báo được tính điểm. Recall theo `vuln_type` và severity trong đáp án; Precision theo severity AI báo. Quy tắc số đếm kèm phần trăm, độ ổn định, chi phí và dữ liệu thiếu theo [mục 4 luật chấm](../evaluation/scoring-rules.md#4-tính-và-tổng-hợp-điểm).

### 7.5. Kết quả kiểm chứng

`[ĐX]` Các lần kiểm chứng mới ở UC-01 theo quy ước này lưu một thư mục riêng trong `results/`, cùng branch với kết quả chạy AI nhưng tách khỏi thư mục các đợt:

```text
results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/
├── result.json   # kết quả kiểm chứng
└── forge.log     # log nguyên văn của forge test
```

`<task-commit>` là dạng ngắn của commit nguồn thực sự dùng khi kiểm chứng; `result.json` lưu mã đầy đủ trong `task_commit`. Không tự cập nhật giá trị này sau mỗi commit hay mỗi lượt AI. `<thời-gian-chạy>` dạng `YYYYMMDDTHHMMSSZ`; chạy lại tạo bản ghi mới, không ghi đè hoặc sửa commit của bằng chứng cũ.

| Trường trong `result.json`        | Ý nghĩa                                                                 |
| --------------------------------- | ----------------------------------------------------------------------- |
| `task_id`, `task_commit`          | Đề và commit nguồn đầy đủ thực sự dùng trong lần kiểm chứng                              |
| `result`                          | `pass` khi mọi `exploit_test` pass, ngược lại `fail`                      |
| `tests`                           | Từng `exploit_test` với `id` của lỗi trong `vulnerabilities`, tên test và `pass`/`fail`              |
| `foundry_version`, `solc_version`, `docker_image` | Môi trường chạy, để chạy lại được                        |
| `started_at`, `finished_at`       | Thời gian chạy                                                          |

Kết quả kiểm chứng gắn với đề và bản nguồn đã test, không gắn với đợt hay model. Có thể dùng lại qua nhiều đợt nếu người chạy xác nhận còn hiệu lực. Vì kiểm chứng có trước đợt đánh giá, nó không nằm trong `results/<batch-id>/`.

**Giai đoạn chưa có runner và bằng chứng cũ:**

- Người kiểm chứng có thể ghi `result.json` thủ công theo bảng trên, dựa trên lần chạy test thực tế, đồng thời lưu nguyên log thành `forge.log`. Không cần đợi runner; không điền giá trị suy đoán hoặc tạo log giả.
- Đề đã `official` trước khi áp dụng cấu trúc mới không tự mất trạng thái chỉ vì chưa có `results/verification/`. Tạm chấp nhận kết quả trong `reference/notes.md`, PR hoặc bằng chứng kiểm chứng cũ nếu người chạy xác minh được bản nguồn đã test, môi trường Docker/compiler, phạm vi test và kết quả pass, rồi xác nhận còn hiệu lực theo quy trình bên dưới.
- Lưu tham chiếu tới đúng phiên bản notes/PR/bằng chứng cũ trong ghi chú kiểm tra đầu vào, được `input_review_evidence` tham chiếu. Không bắt tạo hồi tố `result.json`/`forge.log`; không suy ra các dữ kiện thiếu chỉ từ trạng thái `official` hoặc ngày ghi chú.
- Thiếu thông tin, không truy xuất/đối chiếu được bản nguồn, có thay đổi ảnh hưởng hoặc không chắc thì kiểm chứng lại và lưu bản ghi theo cấu trúc mới. Không tự chuyển toàn bộ đề cũ về `draft`; reviewer quyết định trạng thái, còn việc đánh giá vẫn phải bị chặn nếu chưa đủ bằng chứng hoặc đã có fail mới.

**Quy trình xác nhận thủ công trước mỗi đợt đánh giá:**

1. Đề phải có `status: official`; xem bằng chứng pass (`result.json`/`forge.log` của lần chạy mới, hoặc bằng chứng cũ đủ điều kiện chuyển tiếp ở trên), xác định bản nguồn và môi trường đã kiểm chứng.
2. Đối chiếu bản đã kiểm chứng với revision hiện tại: code đề, code gốc/bản sửa, test, danh sách `exploit_test`, cấu hình compiler/Foundry/remapping và dependency liên quan. Không chỉ xem thay đổi trong thư mục đề nếu cấu hình/thư viện dùng chung đã đổi.
3. Không có thay đổi ảnh hưởng kiểm chứng thì dùng lại bằng chứng. Chỉ đổi `status`, reviewer hoặc ghi chú không tự làm mất hiệu lực; mô tả chức năng thay đổi cần review lại đầu vào AI nhưng không mặc nhiên phải chạy Foundry lại. Squash/rebase đổi commit ID không tự buộc chạy lại nếu vẫn truy xuất và đối chiếu được bản nguồn.
4. Nếu thiếu bằng chứng, commit sai/không tìm được, có thay đổi ảnh hưởng hoặc không chắc tính tương đương thì chạy lại test trên bản nguồn đã chốt. Pass: lưu bản ghi mới với `task_commit` thực tế; fail: chưa cho chạy AI/Slither. Không dùng một bản pass cũ để bỏ qua kết quả fail mới đã biết.
5. Ghi commit đã kiểm chứng, revision hiện tại, tham chiếu bản ghi mới hoặc phiên bản notes/PR/bằng chứng cũ, người/ngày đối chiếu và kết luận vào ghi chú kiểm tra đầu vào; `input_review_evidence` trong metadata lượt trỏ tới ghi chú này. Không cần field mới hay fingerprint.

Đây là trách nhiệm thủ công của người chạy trong MVP; chưa có runner tự kiểm tra. `task_commit` chỉ truy vết nguồn; `result` mới xác định pass/fail. Ví dụ: kiểm chứng ở A, commit B chỉ đổi `status` thì giữ bằng chứng A và ghi kết luận đối chiếu A → B. Nếu không tìm được A sau squash thì kiểm chứng lại bản hiện tại, không sửa giả `task_commit` của bản cũ.

Các tình huống áp dụng (minh họa quy trình, chưa phải kết quả test thực tế):

| Tình huống | Kết luận trước đánh giá |
| --- | --- |
| A đã pass; B chỉ đổi `reviewed` → `official` hoặc reviewer/ghi chú | Ghi đối chiếu A → B; dùng lại bằng chứng A khi không có thay đổi ảnh hưởng. |
| Squash tạo S nhưng vẫn truy xuất được bản đã test C, các đầu vào liên quan tương đương | Ghi đối chiếu C → S và tham chiếu PR; không yêu cầu ID bằng nhau. |
| Code/test, danh sách test, cấu hình hoặc dependency thay đổi ảnh hưởng kết quả | Kiểm chứng lại trên bản nguồn hiện tại đã chốt. |
| Đề đã official theo quy trình cũ, chỉ có notes/PR nhưng đủ thông tin và đối chiếu được | Tạm chấp nhận bằng chứng cũ; ghi tham chiếu và kết luận, không bắt tạo bản ghi hồi tố. |
| Commit nguồn sai/không tìm được hoặc bằng chứng mới/cũ không đủ để xác minh | Kiểm chứng lại và lưu bản ghi mới; không sửa hoặc bịa dữ kiện lịch sử. |
| Chạy lại pass | Lưu bản ghi mới với commit nguồn thực tế; có thể đánh giá khi đề official và các mục khác đã đạt. |
| Chạy lại fail | Lưu bản fail và lịch sử, chưa đánh giá; đề mới chưa được duyệt, đề đã official báo reviewer quyết định status, không tự đổi hoặc xóa đề. |


## 8. Ranh giới dữ liệu và nơi lưu đáp án

### 8.1. Ai thấy dữ liệu nào

| Dữ liệu                                | AI        | Slither | Bộ chấm | Người dùng | Nơi lưu                                   |
| -------------------------------------- | --------- | ------- | ------- | ---------- | ----------------------------------------- |
| `task.sol`                             | Có        | Có      | Có      | Có         | `benchmark/level-N/<task_id>/` trên `dev` |
| `description.md`                       | Có        | Không   | Không   | Có         | Như trên                                  |
| Prompt chuẩn hóa                       | Có        | Không   | Không   | Có         | `docs/evaluation/evaluation-prompt.md`    |
| `answer_key.json`                      | **Không** | Không   | Có      | Có         | Thư mục đề trên `dev`                     |
| `reference/` (bản gốc, bản sửa, test)  | **Không** | Không   | Không   | Có         | Thư mục đề trên `dev`                     |
| Bảng mã loại lỗi, ma trận nghiêm trọng | **Không** | Không   | Có      | Có         | `docs/benchmark-conventions/`             |
| Kết quả kiểm chứng (`result.json`, `forge.log`) | **Không** | Không | Không | Có | `results/verification/` trên branch từ `dev` |
| Phản hồi và bản ghi các lượt trước     | **Không** | Không   | Có      | Có         | `results/<batch-id>/` trên branch từ `dev` |
| Bảng chấm CSV, báo cáo                 | **Không** | Không   | Có      | Có         | Cùng đợt kết quả, lưu riêng với bản gốc   |

"Bộ chấm" là phần chấm tự động trong UC-03. "Người dùng" là nghiên cứu viên, đội audit và người quản lý kho đề.

### 8.2. Quy tắc lưu đáp án

- `answer_key.json` trong thư mục đề trên `dev` là bản chính duy nhất, có lịch sử qua Git. Mọi dòng chấm truy được về một phiên bản đáp án qua `answer_key_revision` trong metadata của lượt.
- Đáp án chỉ được sửa qua PR, không sửa trong lúc đang chạy đánh giá. Sửa xong thì chấm lại mọi lượt của đề ([UC-04](../erd-usecase/use-case.md#24-uc-04-review-thủ-công-kết-quả)).
- `[ĐX]` Trong app, phần tạo dữ liệu gửi AI chỉ nhận nội dung `task.sol` và `description.md`. Lớp adapter gọi AI không có quyền đọc đáp án hay `reference/`. Cách tách module cụ thể thuộc tài liệu kiến trúc ([SCRUM-36](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36)).

## 9. Ràng buộc "không lộ đề" ở mức hệ thống

Các ràng buộc dưới đây bổ sung cho [checklist đầu vào AI](../benchmark-description/input-disclosure-checklist.md). Checklist dùng khi soạn và review từng đề; phần này là những gì hệ thống phải đảm bảo khi chạy.

| ID   | Ràng buộc                                                                                                                                                                                             |
| ---- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| C-01 | Dữ liệu gửi AI tạo theo danh sách cho phép: prompt chuẩn hóa, `description.md`, các file trong `task_files` (thêm `dependencies.md` với đề mức 4, ngoài MVP). Không gửi file nào ngoài danh sách này. |
| C-02 | Mỗi lượt là một request mới, không kèm lịch sử hội thoại hay phản hồi lượt trước. Không dùng app chat có lịch sử và cá nhân hóa.                                                                      |
| C-03 | Không gửi metadata của đề (`task_id`, `difficulty`, `task_severity`, `source`) hay đường dẫn trong repo.                                                                                              |
| C-04 | Cùng một đề thì mọi lượt và mọi model nhận cùng một đầu vào, kiểm tra bằng SHA-256 của từng file đầu vào trong metadata.                                                                                                            |
| C-05 | `[ĐX]` Trước khi gửi, hệ thống quét dữ liệu: còn comment thì chặn; có mã hoặc tên loại lỗi trong bảng mã thì cảnh báo để người chạy xem lại.                                                          |
| C-06 | Chế độ AI tự đọc nằm ngoài MVP. Khi làm sau, agent chỉ được chạy trong môi trường sạch chứa các file cho phép, theo mục 4 của checklist.                                                              |
| C-07 | API key không nằm trong repo, log, bản ghi lượt chạy hay dữ liệu gửi AI.                                                                                                                              |

## 10. Ghi nhận lỗi do Slither tìm ra

`found_by` cho lỗi thật do Slither tìm ra: [schema đáp án](../benchmark-conventions/schema/answer_key.schema.json) hiện chỉ nhận `author` hoặc `ai:<model>`. Mình đề xuất thêm giá trị `tool:slither` khi nâng phiên bản schema. Trước khi schema đổi, lỗi loại này vẫn bổ sung vào `answer_key.json` với `found_by: "author"` và ghi rõ trong `reference/notes.md` là do Slither tìm ra.
