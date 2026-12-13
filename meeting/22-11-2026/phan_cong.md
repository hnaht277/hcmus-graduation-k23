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
