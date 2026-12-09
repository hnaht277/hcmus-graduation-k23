# GIẢI THÍCH SƠ ĐỒ USE CASE

![use case diagram](./useCase.png)

**Nguồn** (đường dẫn tính từ gốc repo): `docs/project-overview.md` (`[OV]`), `docs/Q&A.md` (góp ý của thầy, `[GV]`), `meeting/22-11-2026/Meeting_22_11_2026.md` (`[BB]`), `docs/benchmark-conventions/answer-schema-and-severity-matrix.md` (`[Schema]`), `docs/evaluation/scoring-rules.md` (`[Luật chấm]`). `[My]` là quyết định của My, `[Claude]` là đề xuất chưa có nguồn.

**Nguyên tắc:**

- Đây là **use case hệ thống**. Việc soạn đề và review chéo trên Git nằm ngoài hệ thống.
- Use case viết theo **việc** (lệnh script), không theo màn hình: giai đoạn này chỉ cần script chạy được (`[GV]` `Q&A.md:24`).
- Các bước bên trong (làm sạch đề, gọi AI, chấm…) và các tình huống lỗi (hết ngân sách, sai định dạng…) chỉ ghi trong mô tả, không vẽ thành use case riêng.
- Hệ thống **không tự đổi `status`** của đề: người làm đề sửa trên Git (`[My]`).

## 1. Actor

| Actor           | Là ai                                                    | Nguồn              |
| --------------- | -------------------------------------------------------- | ------------------ |
| Người ra đề     | Chính nhóm: người soạn đề và người review chéo           | `[GV]` `Q&A.md:17` |
| Nghiên cứu viên | Người muốn trả lời câu hỏi "AI hiểu lỗi hay chỉ nhớ mẫu" | `[BB]`; `Q&A.md:5` |
| Đội audit       | Người chọn công cụ AI để dùng                            | `[BB]`; `Q&A.md:5` |

Không vẽ actor phụ (`[My]`). API model AI, Slither, Docker/Foundry thể hiện ở sơ đồ Component.

## 2. Use case

| Use case                                 | Người ra đề | Nghiên cứu viên | Đội audit | MVP                   |
| ---------------------------------------- | :---------: | :-------------: | :-------: | --------------------- |
| Kiểm tra và kiểm chứng đề                |      ✓      |                 |           | Có                    |
| Review thủ công kết quả                  |      ✓      |                 |           | Có                    |
| Xem đề và kết quả kiểm chứng             |      ✓      |        ✓        |     ✓     | Có                    |
| Chạy AI và Slither giải đề, chấm điểm    |             |        ✓        |     ✓     | Có (chế độ agent: T5) |
| Xem báo cáo, so sánh model, xuất CSV/PDF |             |        ✓        |     ✓     | Có (PDF: T5)          |
| Cấy lỗi theo mẫu                         |      ✓      |                 |           | Có (T3)               |
| Nhập API key / thêm model riêng          |             |        ✓        |     ✓     | Sau MVP               |

- Use case của nghiên cứu viên và đội audit lấy từ module 1, 4, 5 (`[OV]` dòng 7, 13, 15). Đề tài không gán module cho actor, việc gán là `[Claude]`.
- Chế độ agent và xuất PDF làm ở T5 (`[OV]` dòng 47).
- Cấy lỗi theo mẫu thuộc MVP: bộ cấy là module 2 và nằm trong lịch T3 (`[OV]` dòng 9, 43), không có nguồn nào ghi để sau.
- Nhập API key để sau MVP: MVP chỉ nhận smart contract (`[BB]` dòng 46).

### 2.1. Mô tả từng use case

| Use case                                 | Mục tiêu                                               | Các bước chính                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | Luồng phụ                                                                                                                                                                                                                                                                               |
| ---------------------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Kiểm tra và kiểm chứng đề                | Xác nhận đề đúng quy ước và lỗi khai thác được         | 1. Chọn thư mục đề · 2. Kiểm tra tự động (mục 2.2) · 3. Biên dịch `task.sol` và `reference/` · 4. Chạy `exploit_test` của từng lỗi bằng Foundry trong Docker (`[OV]` dòng 11) · 5. Trả báo cáo pass/fail từng mục                                                                                                                                                                                                                                                                                                                                                                                            | Bước 2 hoặc 3 fail → báo mục sai, dừng · Test fail → báo lỗi nào fail                                                                                                                                                                                                                   |
| Review thủ công kết quả                  | Xử lý các cảnh báo mà chấm tự động không kết luận được | 1. Xem danh sách cần review: cảnh báo Low/Informational, và cảnh báo High/Medium không khớp đáp án, của **AI và Slither** (`[BB]` dòng 17; `[Luật chấm]` dòng 104, 106) · 2. Đối chiếu với code và đáp án · 3. Kết luận: báo nhầm (`FP`) / lỗi thật chưa có trong đáp án / ngoài điểm chính · 4. Ghi kết quả                                                                                                                                                                                                                                                                                                 | Lỗi thật chưa có trong đáp án → người làm đề bổ sung vào `vulnerabilities` với `found_by: "ai:<model>"` (`[Schema]` §3.3), chấm lại các lượt của đề (`[Luật chấm]` dòng 154) · Lỗi đó ở hàm hoặc contract liên quan trong đề Mức 2 → **đề nghị lên Mức 3**, review lại (`[BB]` dòng 21) |
| Xem đề và kết quả kiểm chứng             | Tra cứu kho đề                                         | 1. Lọc đề theo mức, loại lỗi, nguồn · 2. Chọn đề · 3. Xem code, đáp án, test (`[OV]` dòng 7), `status` và kết quả kiểm chứng ghi trong `reference/notes.md` (`[Schema]` §3.6)                                                                                                                                                                                                                                                                                                                                                                                                                                |                                                                                                                                                                                                                                                                                         |
| Chạy AI và Slither giải đề, chấm điểm    | Cho AI và Slither giải đề, hệ thống chấm điểm          | 1. Chọn đề (chỉ `official`), model, chế độ (single prompt / agent), số lần lặp (3–5, `[BB]`), ngân sách (`[OV]` dòng 13) · 2. Làm sạch đề: chỉ gửi code `.sol` và `description.md`; không gửi test, bản sửa, đáp án, comment, tên làm lộ lỗi (`Q&A.md:42-43`) · 3. Gọi AI, chạy Slither song song · 4. Đọc câu trả lời thành danh sách cảnh báo · 5. Chấm: High/Medium vào điểm chính, các cảnh báo còn lại chuyển sang review thủ công · 6. Lưu lần chạy: model và phiên bản, prompt, phiên bản kho đề, chi phí, thời gian (`Q&A.md:19`) · Trong lúc chạy nền: theo dõi tiến độ và chi phí (`[OV]` dòng 13) | Hết ngân sách → dừng (`Q&A.md:36`) · AI trả lời sai định dạng → tính **bỏ sót**, đếm riêng số lượt hỏng (`Q&A.md:50`) · AI không phản hồi → thử lại tối đa 3 lần (`[Luật chấm]` dòng 80)                                                                                                |
| Xem báo cáo, so sánh model, xuất CSV/PDF | Xem kết quả benchmark                                  | 1. Chọn đợt hoặc model · 2. Lọc theo mức, loại lỗi, severity · 3. So sánh các model với nhau và với Slither (chỉ số ở dưới) · 4. Xem chi tiết lượt chạy: câu trả lời của AI so với đáp án, tô sáng dòng code (`[OV]` dòng 15) · 5. Xuất CSV/PDF                                                                                                                                                                                                                                                                                                                                                              |                                                                                                                                                                                                                                                                                         |
| Cấy lỗi theo mẫu                         | Tạo đề mới từ contract gốc                             | Chọn contract gốc, loại lỗi, mức; cấy bằng mẫu viết tay, không dùng LLM (`[OV]` dòng 9, 35)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |                                                                                                                                                                                                                                                                                         |
| Nhập API key / thêm model riêng          | Người dùng tự thêm model để đánh giá                   | Để sau MVP                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |                                                                                                                                                                                                                                                                                         |

**Sau khi kiểm chứng**, người review dùng báo cáo để đổi `status` trên Git (`[Schema]` §3.6): đạt kiểm tra tự động + phần checklist cần người xét → `reviewed`; mọi test pass trong Docker → `official`.

**Chỉ số trong báo cáo** (`[OV]` dòng 15; `Q&A.md:49-54`):

- Tỷ lệ tìm đúng theo mức và loại lỗi, ghi số đếm kèm %, ví dụ "8/20 (40%)".
- Tỷ lệ cảnh báo đúng (cộng dồn rồi chia), số báo nhầm trung bình mỗi đề, số lượt hỏng.
- Độ ổn định: đề tìm được 3/3 lần, đề chỉ tìm được 1–2/3 lần.
- Chi phí và chi phí trên mỗi đề tìm đúng.

### 2.2. Kiểm tra tự động gồm gì

Là các mục trong checklist review chéo mà script kiểm tra được (`[Schema]` §3.5, §3.6). `[Claude]` đề xuất, `[My]` đồng ý đưa vào hệ thống.

| Kiểm tra tự động (script)                                                     | Vẫn phải người xét (review chéo trên Git)             |
| ----------------------------------------------------------------------------- | ----------------------------------------------------- |
| `answer_key.json` pass JSON Schema                                            | Tên file, contract, hàm, biến có gợi ý loại lỗi không |
| `line_end − line_start ≤ 4`; các `id` không trùng                             | `description.md` có nhắc tới lỗi không                |
| `severity` khớp ma trận; `task_severity` = mức cao nhất                       | `impact`, `likelihood` có đúng bản chất lỗi không     |
| `origin_task_id` và `transformations` nhất quán                               | `difficulty` đúng ranh giới mức không                 |
| Mức 1–3: `task_files` = `["task.sol"]`                                        | Khoảng dòng có bao đúng câu lệnh gây lỗi không        |
| `contract`, `function` có thật trong `task.sol`; khoảng dòng nằm trong hàm đó | Có lỗi phụ ngoài ý muốn không                         |
| `task.sol` không còn comment; mỗi `exploit_test` có file trong `reference/`   |                                                       |
