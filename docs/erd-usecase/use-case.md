# GIẢI THÍCH SƠ ĐỒ USE CASE

![use case diagram](./useCase.png)

**Nguyên tắc:**

- Đây là **use case hệ thống**. Việc soạn đề và review chéo trên Git nằm ngoài hệ thống.
- Use case viết theo **việc** (lệnh script), không theo màn hình: giai đoạn này chỉ cần script chạy được.
- Các bước bên trong (làm sạch đề, gọi AI, chạy Slither, chấm…) và các tình huống lỗi (hết ngân sách, sai định dạng…) chỉ ghi trong mô tả, không vẽ thành use case riêng.
- Hệ thống **không tự đổi `status`** của đề: người review sửa trên Git.
- Mỗi bước bắt đầu bằng chủ ngữ: **Hệ thống** là bước máy làm, tên actor là bước người làm. Ở use case có nhiều actor, "Actor" là bất kỳ actor nào của use case đó.
- Đây là bản chính của use case. [Đặc tả MVP](../architecture/mvp-specification.md) trỏ về file này; phạm vi, đầu vào/đầu ra và ranh giới dữ liệu vẫn ở đặc tả MVP.

## 1. Actor

| Actor           | Là ai                                                                                    |
| --------------- | ---------------------------------------------------------------------------------------- |
| Người ra đề     | Chính nhóm: người soạn đề và người review chéo. Đặc tả MVP gọi là "người quản lý kho đề" |
| Nghiên cứu viên | Người muốn trả lời câu hỏi "AI hiểu lỗi hay chỉ nhớ mẫu"                                 |
| Đội audit       | Người chọn công cụ AI để dùng                                                            |

Không vẽ actor phụ. API model AI, Slither, Docker/Foundry thể hiện ở sơ đồ Component.

**Kho đề** là danh sách đề hệ thống cho phép chạy đánh giá: đề có `status: official` **và** bằng chứng kiểm chứng pass được người chạy xác nhận còn hiệu lực theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng), gồm quy tắc chuyển tiếp cho bằng chứng cũ. Thư mục `benchmark/` trên branch `dev` chỉ là nơi lưu mã nguồn đề; đề đã merge vào `dev` chưa chắc đã ở trong kho đề.

## 2. Use case

| ID    | Use case                                 | Người ra đề | Nghiên cứu viên | Đội audit | MVP                   |
| ----- | ---------------------------------------- | :---------: | :-------------: | :-------: | --------------------- |
| UC-01 | Kiểm tra và kiểm chứng đề                |      ✓      |                 |           | Có                    |
| UC-02 | Xem đề và kết quả kiểm chứng             |      ✓      |        ✓        |     ✓     | Có                    |
| UC-03 | Chạy AI và Slither giải đề, chấm điểm    |             |        ✓        |           | Có (chế độ agent: T5) |
| UC-04 | Review thủ công kết quả                  |      ✓      |        ✓        |           | Có                    |
| UC-05 | Xem báo cáo, so sánh model, xuất CSV/PDF |             |        ✓        |     ✓     | Có (PDF: T5)          |
| —     | Cấy lỗi theo mẫu                         |      ✓      |                 |           | Sau MVP (T3)          |
| —     | Nhập API key / thêm model riêng          |             |        ✓        |     ✓     | Sau MVP               |

- Use case của nghiên cứu viên và đội audit lấy từ module 1 (kho mẫu lỗi), 4 (bộ đánh giá), 5 (dashboard). Đội audit chỉ xem đề và xem kết quả; nghiên cứu viên chạy đánh giá và cùng người ra đề review thủ công.
- Cấy lỗi theo mẫu (module 2) làm ở T3, sau MVP: chọn contract gốc, loại lỗi, mức; cấy bằng mẫu viết tay, không dùng LLM.
- Nhập API key để sau MVP: MVP chỉ nhận smart contract.
- Ở MVP mọi use case chạy bằng CLI, kết quả lưu thành file JSON và CSV; giao diện web làm ở T4.

### 2.1. UC-01. Kiểm tra và kiểm chứng đề

|                    |                                                                                                                                                                               |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Actor**          | Người ra đề                                                                                                                                                                   |
| **Mục tiêu**       | Xác nhận đề đúng quy ước và lỗi khai thác được                                                                                                                                |
| **Tiền điều kiện** | Đề đã merge vào `dev` theo [mục 8 quy ước](../benchmark-conventions/naming-and-folder-structure.md#8-branch-và-merge-đề); `exploit_test` trỏ tới file test trong `reference/` |

**Luồng chính:**

1. Người ra đề chọn một thư mục đề, hoặc quét lại toàn bộ `benchmark/`.
2. Hệ thống kiểm tra tự động theo mục 2.6: cấu trúc, [JSON Schema v1.0](../benchmark-conventions/schema/answer_key.schema.json), các điểm kiểm tra được của checklist.
3. Hệ thống ghi nhận đề cùng `status` lấy từ `answer_key.json` và commit nguồn khi nhập đề. Commit này không tự chứng minh đề đã được kiểm chứng.
4. Hệ thống chạy `forge test --match-path "level-N/<task_id>/*"` trong container Docker có Foundry và `solc 0.8.24`, theo `foundry.toml` chung của kho.
5. Hệ thống xét kết quả test: với mỗi lỗi, test phải cho thấy tấn công thành công trên `task.sol` (bản AI nhận) và trên bản gốc, thất bại trên bản sửa, theo [mục 5.1 quy ước](../benchmark-conventions/naming-and-folder-structure.md#51-nội-dung-file-test).
6. Hệ thống lưu kết quả từng `exploit_test`, log, phiên bản Foundry và solc, kèm commit nguồn thực sự dùng khi kiểm chứng, vào `results/verification/` theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng). Mỗi lần chạy là một bản ghi mới, không ghi đè lần trước.

**Ngoại lệ:**

| Tình huống                                                     | Xử lý                                                                                                                                                                                 |
| -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Sai cấu trúc, sai schema hoặc `task.sol` còn comment           | Hệ thống dừng ở bước đó, báo rõ file và trường bị sai, không chạy test                                                                                                                |
| Tên contract, hàm, biến chứa từ dễ gợi ý lỗi                   | Hệ thống cảnh báo nhưng không chặn. Danh sách từ khóa không thay được bước review chéo                                                                                                |
| Build lỗi hoặc test fail, đề mới/chưa `official`               | Hệ thống lưu bản ghi `fail` kèm log, báo lỗi nào fail. Đề chưa đạt điều kiện lên `official`; người soạn sửa, reviewer xử lý theo quy ước trạng thái                                   |
| Build lỗi hoặc test fail, đề đã `official` được kiểm chứng lại | Hệ thống lưu bản ghi `fail` kèm log, chặn đánh giá AI/Slither, báo reviewer quyết định `status`. Hệ thống không tự xóa đề hay đổi `status`; không dùng bản pass cũ để bỏ qua fail mới |

**Kết quả:** Đề có một bản ghi kiểm chứng mới; forge test xanh thì đề đạt kiểm chứng. `status` là quyết định của người review (đổi qua PR theo [quy ước trạng thái](../benchmark-conventions/answer-schema-and-severity-matrix.md#36-trạng-thái-đề-status)), còn bản ghi kiểm chứng là bằng chứng do máy tạo; hai thứ lưu riêng. Đề chỉ vào kho đề khi đủ cả hai điều kiện ở mục 1. Nhờ vậy đề đã `official` nhưng sau đó bị sửa, hoặc kiểm chứng lại mà fail, sẽ bị chặn trước khi gửi AI. Điều kiện dùng lại bằng chứng, cách ghi bản mới thủ công và chuyển tiếp cho đề đã `official` theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng).

### 2.2. UC-02. Xem đề và kết quả kiểm chứng

|              |                                         |
| ------------ | --------------------------------------- |
| **Actor**    | Người ra đề, nghiên cứu viên, đội audit |
| **Mục tiêu** | Tra cứu kho đề                          |

**Luồng chính:**

1. Actor lọc đề trong kho đề theo `difficulty`, `vuln_type`, `task_severity`, `source`; hệ thống trả về danh sách đề. Người ra đề lọc thêm được theo `status` để xem cả các đề chưa vào kho đề (chưa `official` hoặc chưa có bằng chứng kiểm chứng pass còn hiệu lực).
2. Actor chọn đề.
3. Actor xem `task.sol`, `description.md`, `answer_key.json`, các file trong `reference/` và kết quả kiểm chứng theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng).

**Ghi chú:** Ở MVP lọc đề bằng CLI rồi mở file trong repo; giao diện web làm ở T4. Đây là phần dành cho người nên được xem đáp án. Ranh giới "không lộ đề" chỉ áp dụng cho dữ liệu gửi AI ([MVP mục 8, 9](../architecture/mvp-specification.md#8-ranh-giới-dữ-liệu-và-nơi-lưu-đáp-án)).

### 2.3. UC-03. Chạy AI và Slither giải đề, chấm điểm

|                    |                                                                                                                                                                                                                                                                                            |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Actor**          | Nghiên cứu viên                                                                                                                                                                                                                                                                            |
| **Mục tiêu**       | Cho AI và Slither giải đề, hệ thống chấm điểm                                                                                                                                                                                                                                              |
| **Tiền điều kiện** | Đề nằm trong kho đề (mục 1); prompt chuẩn hóa đã chốt và có phiên bản ; model và cấu hình khai báo sẵn trong file cấu hình ([MVP mục 5.2](../architecture/mvp-specification.md#52-cấu-hình-lượt-chạy)). Ở MVP chỉ chế độ single prompt; chọn model, chế độ agent, đặt ngân sách để sau MVP |

Sơ đồ hoạt động và sơ đồ tuần tự xem tại [luồng chấm điểm](../evaluation/scoring-workflow.md).

**Luồng chính:**

1. Nghiên cứu viên chọn một đề hoặc nhóm đề và số lượt: `[BB]` 3–5 lượt mỗi đề; đợt pilot dùng 3 lượt.
2. Hệ thống làm sạch đề: kiểm tra lại `task.sol` không còn comment, tên file gửi AI là `task.sol`, dữ liệu chỉ gồm prompt chuẩn hóa, `description.md` và code `.sol` ([MVP mục 6](../architecture/mvp-specification.md#6-dữ-liệu-gửi-cho-ai), C-01, C-05). Không gửi test, bản sửa, đáp án, comment, metadata đề, tên làm lộ lỗi.
3. Hệ thống tạo dữ liệu đầu vào mới cho mỗi lượt và gửi qua lớp adapter thành một request độc lập, không kèm lịch sử hội thoại.
4. Song song, hệ thống chạy Slither trong Docker trên đúng file `task.sol` gửi cho AI, giữ output gốc. `[ĐX]` Mỗi đề chạy Slither 1 lượt (kết quả tất định), ghi phiên bản Slither.
5. Hệ thống lưu lần chạy: snapshot đầu vào, nguyên văn phản hồi, model và phiên bản, prompt, phiên bản kho đề, token và chi phí, thời gian ([MVP mục 7.2](../architecture/mvp-specification.md#72-bản-ghi-lượt-chạy)).
6. Hệ thống đọc phản hồi AI theo [định dạng phản hồi AI](../evaluation/scoring-rules.md#định-dạng-phản-hồi-ai) thành danh sách cảnh báo (`findings`), không hỏi lại AI để sửa JSON, không chạy bù. Hệ thống chuẩn hóa cảnh báo Slither về cùng định dạng theo [quy trình Slither](../evaluation/execution-protocol.md#chạy-slither) (trường hợp chưa quy đổi được chuyển review, không mặc định lấy dòng đầu hàm) và chấm như một lượt của "model" `slither`.
7. Hệ thống quy đổi `vuln_type` của từng cảnh báo về mã chuẩn qua cột "Tên gọi khác" của bảng mã loại lỗi; tên chưa quy đổi được ghi `pending_review`.
8. Hệ thống chấm: ghép cặp cảnh báo với lỗi trong đáp án theo [mục 2 luật chấm](../evaluation/scoring-rules.md#2-đối-chiếu-phát-hiện-với-đáp-án) (đúng loại lỗi, đúng hàm trong đúng contract, dòng lệch tối đa ±2), ghi `result`, `reason` theo [bảng mã chấm điểm](../evaluation/scoring-codes.md).
9. `[BB]` Hệ thống đưa cảnh báo High/Medium của AI và Slither vào điểm chính; chuyển cảnh báo High/Medium chưa khớp đáp án và mọi cảnh báo Low/Informational, của cả AI và Slither, sang hàng chờ review thủ công (UC-04).

**Ngoại lệ:**

| Tình huống                                                                         | Xử lý                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Làm sạch đề không đạt (bước 2)                                                     | Hệ thống dừng đề đó, báo người ra đề                                                                                                                                                                                                                                                                                                                                                                                                                     |
| AI trả lời sai định dạng (có nội dung nhưng không đọc được, kể cả văn bản từ chối) | Hệ thống ghi `invalid_format` cho cả lượt, chấm như lượt không có cảnh báo: tính **bỏ sót**, đếm riêng số lượt hỏng                                                                                                                                                                                                                                                                                                                                      |
| AI không phản hồi (lỗi API/kết nối, timeout, phản hồi rỗng)                        | Hệ thống thử lại ngay tối đa 3 lần với đúng đầu vào và cấu hình, vẫn là cùng lượt ([quy trình chạy mục 5](../evaluation/execution-protocol.md)). Hết số lần thử: hệ thống ghi một dòng `no_response`, tính bỏ sót, tiếp tục lượt sau nếu còn ngân sách/quota                                                                                                                                                                                             |
| Slither lỗi biên dịch, thực thi hoặc output không đọc được                         | Hệ thống ghi log riêng, để phần Slither chưa hoàn tất và chưa chấm; không tạo `findings` rỗng hoặc `FN` thay cho lỗi công cụ                                                                                                                                                                                                                                                                                                                             |
| `[ĐX]` Hết ngân sách hoặc quota                                                    | Hệ thống dừng gửi request ngay, không chuyển sang model, tài khoản hay gói trả phí khác giữa đợt; liệt kê đề và lượt chưa chạy vào nhật ký đợt, đánh dấu đợt `incomplete`. Lượt chưa chạy không chấm, không tính là lượt hỏng. Nghiên cứu viên chỉ chạy tiếp trong cùng đợt khi giữ nguyên toàn bộ cấu hình ([quy trình chạy](../evaluation/execution-protocol.md#hết-ngân-sách-hoặc-quota)). Pilot chỉ dùng Free Tier nên hết quota là dừng và báo nhóm |

`[ĐX]` Lượt hỏng (`invalid_format`, `no_response`) sinh một `FN` cho mỗi lỗi High/Medium trong đáp án, vẫn tính vào tổng số lượt và ghi riêng số lượt hỏng theo model; model vẫn có trong bảng tổng hợp.

**Kết quả:** Mỗi đề có đủ số lượt đã chạy, mỗi lượt có thư mục kết quả riêng và các dòng chấm; cảnh báo chưa kết luận được nằm trong hàng chờ của UC-04.

### 2.4. UC-04. Review thủ công kết quả

|                    |                                                            |
| ------------------ | ---------------------------------------------------------- |
| **Actor**          | Người ra đề, nghiên cứu viên                               |
| **Mục tiêu**       | Xử lý các cảnh báo mà chấm tự động không kết luận được     |
| **Tiền điều kiện** | Lượt đã được chấm tự động ở UC-03 và hàng chờ còn cảnh báo |

**Luồng chính:**

1. Actor xem hàng chờ: cảnh báo High/Medium không khớp đáp án, cảnh báo Low/Informational và cảnh báo có `vuln_type` chưa quy đổi được (`pending_review`), của **AI và Slither**.
2. Actor đối chiếu từng cảnh báo với code và đáp án.
3. Actor kết luận: báo nhầm (`FP`) / loại khỏi điểm (`excluded`) / lỗi thật chưa có trong đáp án.
4. Actor ghi kết luận (`result`, `reason`, `reviewer`) theo [luật chấm](../evaluation/scoring-rules.md).

**Luồng phụ:**

| Tình huống                                          | Xử lý                                                                                                                                                                                                                                                                                                              |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Lỗi thật chưa có trong đáp án                       | Người làm đề bổ sung vào `vulnerabilities` của `answer_key.json` qua PR: lỗi do AI tìm ra ghi `found_by: "ai:<model>"`; lỗi do Slither tìm ra theo [MVP mục 10](../architecture/mvp-specification.md#10-ghi-nhận-lỗi-do-slither-tìm-ra). Sau đó hệ thống chấm lại mọi lượt đã lưu của đề theo phiên bản đáp án mới |
| Lỗi đó ở hàm hoặc contract liên quan trong đề Mức 2 | Actor **đề nghị lên Mức 3**; đề được review lại                                                                                                                                                                                                                                                                    |

**Kết quả:** Hệ thống chỉ tổng hợp điểm chính thức khi đề không còn cảnh báo `pending_review`. Cảnh báo Low/Informational đã review được thống kê riêng ([MVP mục 7.4](../architecture/mvp-specification.md#74-báo-cáo-tổng-hợp)).

### 2.5. UC-05. Xem báo cáo, so sánh model, xuất CSV/PDF

|              |                            |
| ------------ | -------------------------- |
| **Actor**    | Nghiên cứu viên, đội audit |
| **Mục tiêu** | Xem kết quả benchmark      |

**Luồng chính:**

1. Actor chọn đợt hoặc model.
2. Actor lọc theo mức, loại lỗi, severity.
3. Hệ thống hiển thị theo lượt: từng cảnh báo của AI đặt cạnh lỗi trong đáp án, kèm `result` và `reason`.
4. Hệ thống hiển thị theo đề: Recall, Precision cộng dồn, độ ổn định của từng lỗi (ví dụ `4/5 lượt (80%)`), số lượt tìm được mọi lỗi High/Medium của đề.
5. Hệ thống hiển thị tổng hợp theo mức độ khó, loại lỗi và severity, đặt AI cạnh Slither, theo [mục 4 luật chấm](../evaluation/scoring-rules.md#4-tính-và-tổng-hợp-điểm). So sánh nhiều model với nhau để sau MVP.
6. Actor xuất CSV đúng các cột của [bảng chấm chung](../evaluation/examples/sample-scoring.csv); PDF để sau MVP.

**Ghi chú:** Ở MVP các bước 3–5 là bảng tóm tắt in ra terminal và file CSV. Dashboard web có biểu đồ, tô sáng dòng code làm ở T4.

**Chỉ số trong báo cáo** (công thức chi tiết: [MVP mục 7.4](../architecture/mvp-specification.md#74-báo-cáo-tổng-hợp)):

- Tỷ lệ tìm đúng theo mức và loại lỗi, ghi số đếm kèm %, ví dụ "8/20 (40%)".
- Tỷ lệ cảnh báo đúng (cộng dồn rồi chia), số báo nhầm trung bình mỗi đề, số lượt hỏng.
- Độ ổn định: đề tìm được 3/3 lần, đề chỉ tìm được 1–2/3 lần.
- Chi phí và chi phí trên mỗi đề tìm đúng.

### 2.6. Kiểm tra tự động gồm gì

Là các mục trong checklist review chéo mà script kiểm tra được (UC-01 bước 2).

| Kiểm tra tự động (script)                                                                                                          | Vẫn phải người xét (review chéo trên Git)                                                |
| ---------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Cấu trúc: có đủ `task.sol`, `description.md`, `answer_key.json`, `reference/`                                                      | Tên file, contract, hàm, biến có gợi ý loại lỗi không (script chỉ cảnh báo theo từ khóa) |
| Tên thư mục trùng `task_id`; thư mục `level-N` khớp `difficulty`                                                                   | `description.md` có nhắc tới lỗi không                                                   |
| `answer_key.json` pass JSON Schema                                                                                                 | `impact`, `likelihood` có đúng bản chất lỗi không                                        |
| `line_end − line_start ≤ 4`; các `id` không trùng                                                                                  | `difficulty` đúng ranh giới mức không                                                    |
| `severity` khớp ma trận; `task_severity` = mức cao nhất                                                                            | Khoảng dòng có bao đúng câu lệnh gây lỗi không                                           |
| `origin_task_id` và `transformations` nhất quán                                                                                    | Có lỗi phụ ngoài ý muốn không                                                            |
| Mức 1–3: `task_files` = `["task.sol"]`; mọi file trong `task_files` tồn tại                                                        |                                                                                          |
| `line_start`, `line_end` nằm trong số dòng của file; `contract`, `function` có thật trong `task.sol`; khoảng dòng nằm trong hàm đó |                                                                                          |
| `task.sol` không còn comment; `description.md` có 2–3 câu; mỗi `exploit_test` có file trong `reference/`                           |                                                                                          |
| Tên contract, hàm, biến chứa từ dễ gợi ý lỗi (`Vulnerable`, `unsafe`, `Fixed`, `noCheck`...) → cảnh báo, không chặn                |                                                                                          |

Sai cấu trúc, sai schema hoặc `task.sol` còn comment → hệ thống từ chối, báo rõ file và trường bị sai.
