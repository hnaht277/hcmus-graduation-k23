# GIẢI THÍCH SƠ ĐỒ USE CASE

![use case diagram](./useCase.png)

**Nguyên tắc:**

- Đây là **use case hệ thống**. Việc soạn đề và review chéo trên Git nằm ngoài hệ thống.
- Use case viết theo **việc** (lệnh script), không theo màn hình: giai đoạn này chỉ cần script chạy được.
- Các bước bên trong (làm sạch đề, gọi AI, chấm…) và các tình huống lỗi (hết ngân sách, sai định dạng…) chỉ ghi trong mô tả, không vẽ thành use case riêng.
- Hệ thống **không tự đổi `status`** của đề: người review sửa trên Git.

## 1. Actor

| Actor           | Là ai                                                    |
| --------------- | -------------------------------------------------------- |
| Người ra đề     | Chính nhóm: người soạn đề và người review chéo           |
| Nghiên cứu viên | Người muốn trả lời câu hỏi "AI hiểu lỗi hay chỉ nhớ mẫu" |
| Đội audit       | Người chọn công cụ AI để dùng                            |

Không vẽ actor phụ. API model AI, Slither, Docker/Foundry thể hiện ở sơ đồ Component.

## 2. Use case

| Use case                                 | Người ra đề | Nghiên cứu viên | Đội audit | MVP                   |
| ---------------------------------------- | :---------: | :-------------: | :-------: | --------------------- |
| Kiểm tra và kiểm chứng đề                |      ✓      |                 |           | Có                    |
| Review thủ công kết quả                  |      ✓      |        ✓        |           | Có                    |
| Xem đề và kết quả kiểm chứng             |      ✓      |        ✓        |     ✓     | Có                    |
| Chạy AI và Slither giải đề, chấm điểm    |             |        ✓        |           | Có (chế độ agent: T5) |
| Xem báo cáo, so sánh model, xuất CSV/PDF |             |        ✓        |     ✓     | Có (PDF: T5)          |
| Cấy lỗi theo mẫu                         |      ✓      |                 |           | Sau MVP (T3)          |
| Nhập API key / thêm model riêng          |             |        ✓        |     ✓     | Sau MVP               |

- Use case của nghiên cứu viên và đội audit lấy từ module 1 (kho mẫu lỗi), 4 (bộ đánh giá), 5 (dashboard). Đội audit chỉ xem đề và xem kết quả; nghiên cứu viên chạy đánh giá và cùng người ra đề review thủ công.
- Cấy lỗi theo mẫu (module 2) làm ở T3, sau MVP.
- Nhập API key để sau MVP: MVP chỉ nhận smart contract.

### 2.1. Mô tả từng use case

| Use case                                 | Mục tiêu                                               | Các bước chính                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             | Luồng phụ                                                                                                                                                                                                                   |
| ---------------------------------------- | ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Kiểm tra và kiểm chứng đề                | Xác nhận đề đúng quy ước và lỗi khai thác được         | 1. Chọn thư mục đề · 2. Kiểm tra tự động (mục 2.2) · 3. Biên dịch `task.sol` và `reference/` · 4. Chạy `exploit_test` của từng lỗi bằng Foundry trong Docker · 5. Trả báo cáo pass/fail từng mục; lưu bản ghi kiểm chứng mới vào `results/verification/`, không ghi đè lần trước                                                                                                                                                                                                                                                                                                                           | Bước 2 hoặc 3 fail → báo mục sai, dừng · Test fail → báo lỗi nào fail                                                                                                                                                       |
| Review thủ công kết quả                  | Xử lý các cảnh báo mà chấm tự động không kết luận được | 1. Xem danh sách cần review: cảnh báo Low/Informational và cảnh báo High/Medium không khớp đáp án, của **AI và Slither** · 2. Đối chiếu với code và đáp án · 3. Kết luận: báo nhầm (`FP`) / loại khỏi điểm (`excluded`) / lỗi thật chưa có trong đáp án · 4. Ghi kết quả                                                                                                                                                                                                                                                                                                                                              | Lỗi thật chưa có trong đáp án → người làm đề bổ sung vào `vulnerabilities` với `found_by: "ai:<model>"`, chấm lại các lượt của đề · Lỗi đó ở hàm hoặc contract liên quan trong đề Mức 2 → **đề nghị lên Mức 3**, review lại |
| Xem đề và kết quả kiểm chứng             | Tra cứu kho đề                                         | 1. Lọc đề theo mức, loại lỗi, nguồn · 2. Chọn đề · 3. Xem code, đáp án, test, `status` và bằng chứng kiểm chứng theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng)                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |                                                                                                                                                                                                                             |
| Chạy AI và Slither giải đề, chấm điểm    | Cho AI và Slither giải đề, hệ thống chấm điểm          | 1. Chọn một đề hoặc nhóm đề (chỉ đề `official` và người chạy xác nhận bằng chứng pass còn hiệu lực theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng)) và số lượt (3–5). Ở MVP model và cấu hình lấy từ file cấu hình, chỉ chế độ single prompt; chọn model, chế độ agent, đặt ngân sách để sau MVP · 2. Làm sạch đề: chỉ gửi code `.sol` và `description.md`; không gửi test, bản sửa, đáp án, comment, tên làm lộ lỗi · 3. Gọi AI, chạy Slither song song · 4. Đọc câu trả lời thành danh sách cảnh báo · 5. Chấm: High/Medium vào điểm chính, các cảnh báo còn lại chuyển sang review thủ công · 6. Lưu lần chạy: model và phiên bản, prompt, phiên bản kho đề, token và chi phí, thời gian | Hết ngân sách hoặc quota → dừng, đánh dấu đợt `incomplete`; lượt chưa chạy không chấm, không tính là lượt hỏng · AI trả lời sai định dạng → tính **bỏ sót**, đếm riêng số lượt hỏng · AI không phản hồi → thử lại tối đa 3 lần                                                                                        |
| Xem báo cáo, so sánh model, xuất CSV/PDF | Xem kết quả benchmark                                  | 1. Chọn đợt hoặc model · 2. Lọc theo mức, loại lỗi, severity · 3. So sánh với Slither (chỉ số ở dưới); so sánh nhiều model với nhau để sau MVP · 4. Xem chi tiết lượt chạy: câu trả lời của AI so với đáp án (tô sáng dòng code và biểu đồ: dashboard web T4; MVP in bảng tóm tắt trên terminal) · 5. Xuất CSV/PDF                                                                                                                                                                                                                                                                                                                                                                             |                                                                                                                                                                                                                             |
| Cấy lỗi theo mẫu                         | Tạo đề mới từ contract gốc                             | Để sau MVP (T3). Chọn contract gốc, loại lỗi, mức; cấy bằng mẫu viết tay, không dùng LLM                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |                                                                                                                                                                                                                             |
| Nhập API key / thêm model riêng          | Người dùng tự thêm model để đánh giá                   | Để sau MVP                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |                                                                                                                                                                                                                             |

**Sau khi kiểm chứng**, người review quyết định `status` trên Git theo [quy ước trạng thái](../benchmark-conventions/answer-schema-and-severity-matrix.md#36-trạng-thái-đề-status). Điều kiện dùng bằng chứng, cách ghi bản mới thủ công và chuyển tiếp cho đề đã `official` theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng).

**Chỉ số trong báo cáo:**

- Tỷ lệ tìm đúng theo mức và loại lỗi, ghi số đếm kèm %, ví dụ "8/20 (40%)".
- Tỷ lệ cảnh báo đúng (cộng dồn rồi chia), số báo nhầm trung bình mỗi đề, số lượt hỏng.
- Độ ổn định: đề tìm được 3/3 lần, đề chỉ tìm được 1–2/3 lần.
- Chi phí và chi phí trên mỗi đề tìm đúng.

### 2.2. Kiểm tra tự động gồm gì

Là các mục trong checklist review chéo mà script kiểm tra được.

| Kiểm tra tự động (script)                                                                                              | Vẫn phải người xét (review chéo trên Git)                                                     |
| ---------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Cấu trúc: có đủ `task.sol`, `description.md`, `answer_key.json`, `reference/`                                          | Tên file, contract, hàm, biến có gợi ý loại lỗi không (script chỉ cảnh báo theo từ khóa)      |
| Tên thư mục trùng `task_id`; thư mục `level-N` khớp `difficulty`                                                       | `description.md` có nhắc tới lỗi không                                                        |
| `answer_key.json` pass JSON Schema                                                                                     | `impact`, `likelihood` có đúng bản chất lỗi không                                             |
| `line_end − line_start ≤ 4`; các `id` không trùng                                                                      | `difficulty` đúng ranh giới mức không                                                         |
| `severity` khớp ma trận; `task_severity` = mức cao nhất                                                                | Khoảng dòng có bao đúng câu lệnh gây lỗi không                                                |
| `origin_task_id` và `transformations` nhất quán                                                                        | Có lỗi phụ ngoài ý muốn không                                                                 |
| Mức 1–3: `task_files` = `["task.sol"]`; mọi file trong `task_files` tồn tại                                            |                                                                                               |
| `line_start`, `line_end` nằm trong số dòng của file; `contract`, `function` có thật trong `task.sol`; khoảng dòng nằm trong hàm đó |                                                                                               |
| `task.sol` không còn comment; `description.md` có 2–3 câu; mỗi `exploit_test` có file trong `reference/`              |                                                                                               |
| Tên contract, hàm, biến chứa từ dễ gợi ý lỗi (`Vulnerable`, `unsafe`, `Fixed`, `noCheck`...) → cảnh báo, không chặn  |                                                                                               |

Sai cấu trúc, sai schema hoặc `task.sol` còn comment → từ chối, báo rõ file và trường bị sai.
