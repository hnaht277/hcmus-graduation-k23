# PHÂN CÔNG TASK 2 TUẦN (23/11 – 06/12/2026)

**Đề tài:** Nền tảng đánh giá AI kiểm định bảo mật Smart Contract theo thang độ khó

**Căn cứ:** Biên bản họp 22/11/2026

**Thành viên:** My, Khang, Quang, Thanh

---

## 1. Mục tiêu 2 tuần

1. **Chuẩn hóa quy ước bộ đề:** định dạng file đáp án JSON, quy tắc đặt tên file đề, luật chấm điểm.
2. **Chuyển bài cũ thành kho đề chính thức:**
   - 5 bài lab (giống nhau cho cả nhóm) → **5 đề** (chuyển 1 lần).
   - 4 bài cuối (mỗi người tự tạo) → **4 đề** (ai chuyển bài người nấy).
3. **Viết đặc tả yêu cầu kiến trúc phần mềm sơ khởi.**
4. **Mỗi người soạn 1–2 đề mới Mức 1–2**, tối thiểu 1 đề Mức 2 (xem mục 8.5) (tự nghĩ lỗ hổng, AI chỉ gợi ý sườn/format) → 4–8 đề.
5. **Cho Gemini giải thử bộ đề và chấm điểm** theo luật chấm v1.
6. **Chuẩn bị nghiệm thu:** biểu mẫu báo cáo nghiệm thu + báo cáo lại với thầy.
7. **Quản lý dự án:** commit GitHub và cập nhật Jira đều đặn làm minh chứng.

**Kết quả kỳ vọng:** kho đề 13–17 đề, tài liệu kiến trúc sơ khởi, kết quả chấm thử Gemini, báo cáo nghiệm thu.

---

## 2. Quy tắc áp dụng khi soạn/chuyển đề (theo Phần I biên bản)

| Quy tắc              | Nội dung                                                                                        |
| -------------------- | ----------------------------------------------------------------------------------------------- |
| Tìm đúng             | Đúng **loại lỗi** + đúng **hàm**, sai số dòng **±2**                                            |
| Mức nghiêm trọng     | **Bắt buộc** cho mọi đề = ma trận ảnh hưởng × mức lỗi (High/Medium/Low)                         |
| Nội dung AI được xem | Chỉ file `.sol` + **2–3 câu** mô tả chức năng                                                   |
| Không được đưa       | File test, bản đã sửa, đáp án, comment trong code, tên file gợi ý, tên loại lỗi                 |
| Chuyển cấp           | Đề Mức 2 mà AI phát hiện thêm lỗi ở hàm/contract liên quan → **lên Mức 3**, review thủ công lại |
| Cảnh báo phụ         | Low/Informational lọc riêng, **review thủ công**                                                |
| Cách viết            | Ưu tiên ngôn ngữ có cấu trúc (bảng, JSON, UML) thay vì văn xuôi                                 |

**"Chuyển thành đề chính thức" gồm:** bỏ comment & tên gợi ý → đặt tên file theo quy ước → viết 2–3 câu mô tả theo template → viết file đáp án JSON (loại lỗi, hàm, dòng) → gán mức độ khó + mức nghiêm trọng.

---

## 3. Tuần 1 (23/11 – 29/11): Quy ước & chuyển bài cũ thành đề

| Ngày             | My                                                                                                                  | Khang                                                                    | Quang                                               | Thanh                                                                                                     |
| ---------------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ | --------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| T2–T3 (23–24/11) | Thiết kế **schema JSON đáp án**; soạn **ma trận ảnh hưởng × mức lỗi**                                               | Viết **quy tắc đặt tên file đề** + **cấu trúc thư mục kho đề** trên repo | Viết **luật chấm điểm** (xem hướng dẫn ở **mục 7**) | Nhập task 2 tuần lên Jira, gán người (Jira + repo mới đã tạo sẵn); soạn **template mô tả đề** có cấu trúc |
| T4 (25/11)       | **Họp nội bộ cả nhóm – chốt quy ước v1** (JSON đáp án, **định dạng kết quả AI**, đặt tên file, luật chấm, template) | ←                                                                        | ←                                                   | ←                                                                                                         |
| T5–T7 (26–28/11) | Chuyển **Lab 1** + **bài cuối của My**                                                                              | Chuyển **Lab 2, Lab 5** + **bài cuối của Khang**                         | Chuyển **Lab 3** + **bài cuối của Quang**           | Chuyển **Lab 4** + **bài cuối của Thanh**                                                                 |
| CN (29/11)       | Review chéo đề của Khang                                                                                            | Review chéo đề của Quang                                                 | Review chéo đề của Thanh                            | Review chéo đề của My; rà Jira tuần 1                                                                     |

**Mốc tuần 1:** quy ước v1 đã chốt; 9 đề chính thức trên repo.

---

## 4. Tuần 2 (30/11 – 06/12): Đặc tả kiến trúc, đề mới, chạy thử Gemini, chuẩn bị nghiệm thu

| Ngày                                                        | My                                                                               | Khang                                                                    | Quang                                                                                                                                           | Thanh                                                                                                    |
| ----------------------------------------------------------- | -------------------------------------------------------------------------------- | ------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| T2–T4 (30/11–02/12) – **Đặc tả kiến trúc sơ khởi**          | Mô hình dữ liệu kho đề (ERD) + use case theo actor (nghiên cứu viên, audit team) | **Phụ trách chính:** tổng quan kiến trúc, sơ đồ component, ghép tài liệu | Luồng chấm điểm (sequence/activity: nhận đề → AI giải → chấm)                                                                                   | Đặc tả input/output MVP (chỉ `.sol` + mô tả) và các ràng buộc "không lộ đề"                              |
| Song song (đến T5, 03/12)                                   | Soạn **1 đề mới** Mức 2                                                          | Soạn **1 đề mới** Mức 2                                                  | Soạn **1 đề mới** Mức 2                                                                                                                         | Soạn **1 đề mới** Mức 2; soạn **prompt chuẩn hóa** bản nháp (gắn với đặc tả input/output)                |
| T6 (04/12)                                                  | Review chéo đề mới của Thanh                                                     | Review chéo đề mới của My                                                | Review chéo đề mới của Khang                                                                                                                    | Review chéo đề mới của Quang; **tạo biểu mẫu báo cáo nghiệm thu**; **chốt prompt chuẩn hóa với cả nhóm** |
| T7 (05/12) – **Chạy thử Gemini** (chia đều ~¼ kho đề/người) | Cho Gemini giải phần đề được chia (**3–5 lần/đề**) + chấm theo luật v1           | Cho Gemini giải phần đề được chia (**3–5 lần/đề**) + chấm theo luật v1   | Cho Gemini giải phần đề được chia (**3–5 lần/đề**) + chấm theo luật v1; **tổng hợp kết quả cả nhóm**, ghi lại đề cần chuyển cấp/review thủ công | Cho Gemini giải phần đề được chia (**3–5 lần/đề**) + chấm theo luật v1                                   |
| CN (06/12)                                                  | **Soạn nội dung báo cáo với thầy**; điền phần mình vào biểu mẫu nghiệm thu       | Hoàn thiện tài liệu kiến trúc, đưa lên repo; điền phần mình vào biểu mẫu | Rà mức nghiêm trọng toàn kho đề; điền phần mình vào biểu mẫu                                                                                    | Chốt Jira: đóng task, xuất tiến độ làm minh chứng; điền phần mình vào biểu mẫu                           |

**Lưu ý chạy Gemini:** cả nhóm dùng chung **1 model: Gemini 4 Neon, mức Medium**, cách chạy theo **mục 8.1**.

**Mốc tuần 2:** kho đề 13–17 đề; tài liệu kiến trúc sơ khởi; kết quả chấm thử Gemini; báo cáo nghiệm thu hoàn chỉnh.

---

## 5. Sau khi hoàn thành 2 tuần – Họp với thầy

| Việc                                             | Người phụ trách | Thời điểm                                                    |
| ------------------------------------------------ | --------------- | ------------------------------------------------------------ |
| Tạo **biểu mẫu báo cáo nghiệm thu**              | **Thanh**       | Xong trước 04/12 để cả nhóm điền                             |
| Điền nội dung báo cáo (mỗi người điền phần mình) | Cả nhóm         | 06/12                                                        |
| **Soạn nội dung + báo cáo lại với thầy**         | **My**          | Soạn 06/12; báo cáo ở buổi họp do thầy hẹn sau khi xong task |

**Nội dung báo cáo nghiệm thu nên có:**

- Quy ước v1 đã chốt (JSON, đặt tên file, luật chấm, ma trận nghiêm trọng)
- Thống kê kho đề: số đề theo mức độ khó, mức nghiêm trọng, nguồn (lab / bài cuối / đề mới)
- Tài liệu đặc tả kiến trúc sơ khởi
- Kết quả chấm thử Gemini và các vấn đề phát hiện
- Minh chứng quy trình: link repo, ảnh/xuất tiến độ Jira
- Khó khăn & đề xuất cho giai đoạn tiếp theo

---

## 6. Quy định chung

- **Commit GitHub và cập nhật task Jira mỗi ngày làm việc** (minh chứng nghiệm thu & phản biện).
- Cần quyền repo/Jira cho task nào → báo **Thanh** cấp quyền.
- Đề mới phải **tự nghĩ lỗ hổng**; AI chỉ dùng gợi ý sườn/format.
- Mức độ khó của từng đề (dự kiến: lab → Mức 1; bài cuối → Mức 1 hoặc 2) được **chốt khi review chéo**.

---

## 7. Hướng dẫn viết luật chấm điểm v1 (Quang)

**Luật chấm** = bộ quy tắc so sánh **kết quả AI trả về** với **file đáp án JSON** của đề, để ra điểm. Luật phải đủ rõ để 2 người chấm cùng một kết quả thì ra cùng một điểm.

Ký hiệu: **[BB]** = đã chốt trong biên bản họp 22/11, giữ nguyên. **[ĐX]** = đề xuất, Quang quyết định và đưa ra họp chốt 25/11.

### 7.1. Đầu vào của việc chấm

| Thành phần         | Nội dung                                                                                                                                                                                              | Phối hợp với             |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------ |
| File đáp án JSON   | Mỗi lỗi: `vuln_type`, `contract`, `function`, `line` (hoặc `line_start`–`line_end`), `severity`                                                                                                       | My (schema JSON)         |
| Kết quả AI         | AI trả về JSON cùng cấu trúc: `vuln_type`, `contract`, `function`, `line`, `severity`, `description`. Quang soạn, **chốt trong quy ước v1 (25/11)**; prompt của Thanh phải yêu cầu đúng định dạng này | Thanh (prompt chuẩn hóa) |
| Danh sách loại lỗi | **[ĐX]** Một danh sách loại lỗi chuẩn (ví dụ dựa theo SWC Registry) để quy đổi tên lỗi AI viết về cùng một tên                                                                                        | My + Quang               |

### 7.2. Khi nào một phát hiện của AI được tính là "Tìm đúng" (TP)

Phải thỏa **cả 3 điều kiện** **[BB]**:

| #   | Điều kiện      | Cách kiểm tra                                                                                                                               |
| --- | -------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Đúng loại lỗi  | Quy đổi về danh sách loại lỗi chuẩn rồi so khớp. Tên khác nhưng cùng bản chất (ví dụ "re-entrancy" và "reentrancy") vẫn tính đúng           |
| 2   | Đúng hàm       | Đúng tên hàm, trong đúng contract chứa lỗi                                                                                                  |
| 3   | Dòng lệch ≤ ±2 | Đáp án dòng 58 thì AI báo dòng 56–60 là hợp lệ. Nếu đáp án là một khoảng dòng thì chấp nhận từ `line_start − 2` đến `line_end + 2` **[ĐX]** |

Thiếu 1 trong 3 điều kiện thì **không tính** là tìm đúng, kể cả khi đúng loại lỗi và đúng hàm nhưng dòng lệch quá 2 **[BB]**. **[ĐX]** Ghi thêm lý do trượt (`wrong_type` / `wrong_function` / `line_out_of_range` / `missing_line`) để sau này phân tích AI hay sai ở bước nào.

### 7.3. Xử lý các cảnh báo thừa (AI báo thêm lỗi không có trong đáp án)

| Mức AI gán cho cảnh báo | Cách xử lý                                                                                                                                                                                                           |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| High / Medium           | Tính vào thống kê chính **[BB]**. Review thủ công: nếu là **lỗi thật** chưa có trong đáp án thì bổ sung đáp án (đề Mức 2 thì xét **chuyển lên Mức 3** **[BB]**); nếu **không phải lỗi** thì tính là **FP** (báo sai) |
| Low / Informational     | Lọc ra danh sách riêng, review thủ công **[BB]**; **không** đưa vào điểm chính                                                                                                                                       |

**[ĐX]** Các trường hợp đặc biệt:

- AI báo **trùng** một lỗi nhiều lần: chỉ tính 1 TP, các lần lặp không tính FP.
- Đề có **nhiều lỗi**: chấm riêng từng lỗi trong đáp án.
- AI không trả đúng định dạng hoặc không trả lời: tính là lượt chạy không tìm được lỗi nào, ghi chú `invalid_format`.

### 7.4. Cách tính điểm

| Cấp           | Chỉ số                                                                                                                                |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| Một lượt chạy | **Recall** = số lỗi tìm đúng / tổng số lỗi trong đáp án; **Precision** = TP / (TP + FP), chỉ tính High/Medium **[ĐX]**                |
| Một đề        | Chạy **3–5 lần** **[BB]** → **điểm trung bình** của Recall và Precision; **độ ổn định** = số lượt tìm đúng / số lượt chạy (ví dụ 4/5) |
| Toàn kho đề   | Trung bình theo từng **mức độ khó** (Mức 1, Mức 2…) và theo **mức nghiêm trọng**, vì đề tài đánh giá AI "theo thang độ khó"           |

**So sánh với Slither:** áp dụng cùng luật, chỉ xét cảnh báo High/Medium của Slither **[BB]**.

### 7.5. Kết quả cần nộp

- File luật chấm `docs/evaluation/scoring-rules.md` trên repo, gồm các mục 7.1–7.4 ở trên đã chốt.
- **[ĐX]** Bảng chấm mẫu (CSV/Excel) có các cột: `task_id`, `model`, `run_number`, `vuln_type`, `function`, `line`, `result` (TP/FP/miss), `reason`, `reviewer`. Cả nhóm dùng chung bảng này khi chấm ngày 05/12.
- **Một ví dụ chấm hoàn chỉnh** (lấy 1 đề lab), để cả nhóm chấm theo cùng một cách.

---

## 8. Hướng dẫn bổ sung cho từng task

Các mục dưới đây là **gợi ý**. Người phụ trách được điều chỉnh, nhưng phải chốt trong buổi họp 25/11 (hoặc buổi review tương ứng).

### 8.1. Chạy thử Gemini ngày 05/12 (cả nhóm)

| Quy tắc       | Nội dung                                                                                                                                       |
| ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| Model         | Gemini 4 Neon, mức Medium, **cả nhóm dùng chung**                                                                                              |
| Chia đề       | Quang chia sau khi kho đề chốt (04/12), mỗi người khoảng ¼ kho đề, cân đối số đề Mức 1 và Mức 2                                                |
| Không tự chấm | **Không chạy và chấm đề do chính mình soạn hoặc chuyển**                                                                                       |
| Nơi chạy      | **Google AI Studio** (hoặc API) để cố định và ghi lại cấu hình (temperature…). Không dùng app Gemini vì app có lịch sử và cá nhân hóa          |
| Mỗi lượt chạy | **Mở phiên mới hoàn toàn** cho mỗi lần chạy (không chạy tiếp trong cùng cuộc chat, tránh AI nhớ kết quả lần trước); dùng đúng prompt chuẩn hóa |
| Lưu kết quả   | Lưu nguyên văn output vào repo: `results/<model>/<task_id>/run_<n>.json`, kèm ngày chạy và cấu hình; chấm vào bảng chấm chung (mục 7.5)        |

### 8.2. Ma trận nghiêm trọng (My)

Hai trục, mỗi trục 3 bậc:

| Bậc    | Ảnh hưởng (nếu bị khai thác)                                              | Mức độ lỗi (khả năng khai thác)                      |
| ------ | ------------------------------------------------------------------------- | ---------------------------------------------------- |
| High   | Mất hoặc bị đánh cắp tài sản; chiếm quyền điều khiển contract             | Ai cũng khai thác được, không cần điều kiện đặc biệt |
| Medium | Khóa quỹ, từ chối dịch vụ (DoS), sai lệch logic gây thiệt hại có giới hạn | Cần điều kiện cụ thể (thời điểm, trạng thái, số dư…) |
| Low    | Không mất tài sản; ảnh hưởng nhỏ hoặc chỉ vi phạm best practice           | Khó khai thác; cần quyền admin hoặc điều kiện hiếm   |

Ma trận kết quả (mức nghiêm trọng của đề):

| Ảnh hưởng \ Mức độ lỗi | High   | Medium | Low    |
| ---------------------- | ------ | ------ | ------ |
| **High**               | High   | High   | Medium |
| **Medium**             | High   | Medium | Low    |
| **Low**                | Medium | Low    | Low    |

Ghi chú: trục "mức độ lỗi" ở đây hiểu là khả năng khai thác. Cần xác nhận lại cách hiểu này với thầy.

### 8.3. Đặt tên và cấu trúc thư mục kho đề (Khang)

- **Tách 2 loại tên:**
  - **Mã đề nội bộ**: chỉ dùng trong repo và đáp án, được chứa thông tin phân loại. Ví dụ `L1-001`.
  - **File đưa cho AI**: luôn là `task.sol`. Tên contract, hàm, biến trong code không được gợi ý lỗi (ví dụ không dùng `VulnerableBank`, `unsafeWithdraw`).
- Cấu trúc gợi ý:

```
benchmark/
└── level-1/
    └── L1-001/
        ├── task.sol          # bản đưa cho AI (đã bỏ comment)
        ├── description.md    # 2–3 câu mô tả chức năng
        ├── answer_key.json   # đáp án – KHÔNG đưa AI
        └── reference/        # bản gốc, bản sửa, file test – KHÔNG đưa AI
```

### 8.4. Checklist review chéo đề (cả nhóm)

- [ ] `task.sol` compile được, đã bỏ hết comment
- [ ] Tên file, contract, hàm, biến không gợi ý loại lỗi
- [ ] Mô tả 2–3 câu đúng template, không nhắc tới lỗi
- [ ] `answer_key.json` đúng schema; loại lỗi, hàm, dòng khớp với code (kiểm tra lại số dòng **sau khi** đã bỏ comment)
- [ ] Lỗi thật sự khai thác được (có kịch bản khai thác ngắn trong `reference/`)
- [ ] Mức độ khó và mức nghiêm trọng hợp lý theo mục 8.2 và 8.5
- [ ] Không có lỗi phụ ngoài ý muốn (nếu có thì ghi vào đáp án hoặc sửa code)

### 8.5. Đề mới: số lượng và ranh giới các mức

- **Mỗi người**: nếu soạn 2 đề thì 1 đề Mức 1 + 1 đề Mức 2; nếu chỉ soạn 1 đề thì làm Mức 2 (vì đề lab đã đủ Mức 1).
- Ranh giới:

| Mức | Tiêu chí                                                                                                                                                                                                                                |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Cấu trúc giống ví dụ phổ biến (SWC Registry, Solidity by Example…), chỉ viết lại; lỗi nằm gọn trong 1 hàm                                                                                                                               |
| 2   | Lỗi vẫn nằm trong 1 hàm hoặc 1 contract, nhưng **đổi ngữ cảnh và toàn bộ tên** (ví dụ ngân hàng → phần thưởng game) **và đổi cách viết** (tách hàm internal, dùng modifier/library, đổi thứ tự lệnh…) để không còn giống mẫu quen thuộc |
| 3   | Phải kết hợp **≥ 2 hàm public** hoặc **≥ 2 contract** mới khai thác được; hoặc đề Mức 2 bị AI phát hiện thêm lỗi liên quan (quy tắc chuyển cấp trong biên bản)                                                                          |

### 8.6. Quy định nhỏ khác

- **Quang rà mức nghiêm trọng (06/12):** thấy chỗ chưa hợp lý thì comment hoặc tạo task Jira cho người soạn đề sửa, không tự sửa. Nếu hai bên bất đồng thì đưa ra nhóm quyết.
- **Biểu mẫu nghiệm thu (Thanh):** hỏi thầy/khoa xem có mẫu sẵn không. Nếu không có thì tự thiết kế theo các nội dung ở mục 5.
