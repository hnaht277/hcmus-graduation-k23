**Nền tảng đánh giá AI kiểm định bảo mật smart contract theo thang độ khó.**

Tên đề tài chỉ dự kiến, có thể thay đổi trong lúc làm. Câu hỏi nghiên cứu bên trong: AI kiểm định bảo mật thật sự hiểu lỗi hay chỉ nhớ mẫu quen?

Năm module của phần mềm (web app):

1. **Kho mẫu lỗi:** duyệt theo loại lỗi và mức; xem code, đáp án, test.

2. **Bộ cấy lỗi:** chọn contract gốc, chọn loại lỗi và mức; công cụ cấy theo mẫu viết tay.

3. **Bộ kiểm chứng:** biên dịch và chạy test Foundry trong Docker để chứng minh lỗi có thật; chỉ mẫu đạt mới vào kho.

4. **Bộ đánh giá:** chọn model AI (nhập API key, đặt ngân sách) cùng Slither; chạy nền, theo dõi tiến độ; tự chấm (tìm đúng, bỏ sót, báo nhầm). Có hai chế độ: hỏi một lần, và AI tự đọc (Harness Nhóm 1 hoặc agent có sẵn).

5. **Dashboard và báo cáo:** tỷ lệ tìm đúng theo mức và theo model, chi phí, so với Slither; xem chi tiết từng mẫu (câu trả lời của AI so với đáp án, tô sáng dòng code); xuất CSV/PDF.

Đầu vào và đầu ra:

* Đầu vào: contract gốc, loại lỗi, mức; danh sách model, API key, ngân sách.

* Đầu ra: mẫu lỗi đã kiểm chứng; kết quả chấm từng lần chạy; biểu đồ và báo cáo.

Công nghệ gợi ý: React (frontend); Python FastAPI (backend); PostgreSQL; hàng đợi job; Docker chạy Foundry và Slither; một lớp adapter cho các hãng AI.

Lỗi chọn làm: reentrancy, thiếu kiểm tra quyền, không kiểm tra giá trị trả về, chia trước nhân, sai thứ tự kiểm tra, và các lỗi khác nhóm tự đề xuất. Mỗi lỗi có 4 mức:

1. Giống ví dụ các lỗi trên mạng (nhưng được viết lại)

2. Đổi tên và cách viết.

3. Lỗi trải qua nhiều hàm.

4. Lỗi nằm trong dự án thật.

Cấy bằng mẫu viết tay, không dùng LLM tự cấy.

Lịch 7 tháng:

* T1: học Solidity và Foundry; phân tích yêu cầu; thiết kế kiến trúc.

* T2: kho mẫu, bộ kiểm chứng, mẫu mức 1–2; script gọi AI đầu tiên ra con số đầu tiên.

* T3: bộ cấy mức 3–4; bộ đánh giá chạy nền và chấm điểm.

* T4: giao diện web và dashboard; chạy đánh giá đầy đủ.

* T5: chế độ AI tự đọc; xuất báo cáo; chế độ luyện tập (tùy chọn).

* T6: kiểm thử, hoàn thiện, phân tích kết quả, viết bài.

* T7: báo cáo đồ án, demo, đóng gói Docker, bàn giao.

