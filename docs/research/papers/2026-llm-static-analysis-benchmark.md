# Benchmarking LLM-Based Static Analysis for Secure Smart Contract Development: Reliability, Limitations, and Potential Hybrid Solutions

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** Benchmarking LLM-Based Static Analysis for Secure Smart Contract Development: Reliability, Limitations, and Potential Hybrid Solutions.
- **Tác giả:** Stefan-Claudiu Susan, Andrei Arusoaie, Dorel Lucanu (Alexandru Ioan Cuza University of Iași).
- **Thời gian công bố:** 2026-05-11.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1, bản mở rộng của bài được nhận tại IEEE COMPSAC 2026.
- **Link gốc / DOI:** [2605.11163](https://arxiv.org/abs/2605.11163).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Liên quan.
- **Code / dataset:** [Zenodo 20109866](https://doi.org/10.5281/zenodo.20109866) (tài liệu tham khảo [48], tr. 12).

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

Paper hỏi LLM có thay được công cụ phân tích tĩnh không, hay chỉ nên dùng kèm. Tác giả cũng kiểm tra LLM dựa vào ý nghĩa code hay dựa vào tên biến, tên hàm (mục I, tr. 1).

### Phương pháp

Bộ đề có 176 contract, đi theo cặp: một bản có lỗi và một bản gần giống nhưng không có lỗi đó (tr. 2; mục III-A, tr. 5). Tác giả chạy 15 LLM qua 5 thí nghiệm, thay đổi ba thứ: giữ hay xóa tên gợi ý lỗi, prompt thường hay prompt yêu cầu suy luận từng bước, có hay không có báo cáo Slither (bảng II, tr. 7). Bộ chấm tự động so độ giống nhau về nghĩa giữa câu trả lời và tên, định nghĩa lỗi. Bộ chấm này khớp 92% với kết quả phân loại bằng tay (mục III-D, tr. 6). Chỉ số chính là Balanced Accuracy, tức trung bình của tỷ lệ tìm đúng lỗi và tỷ lệ không báo nhầm (mục IV-D, tr. 7).

### Kết quả và hạn chế

- Xóa tên gợi ý lỗi làm Balanced Accuracy giảm trung bình khoảng 0,078 (thí nghiệm 2 so với 1, bảng IV, tr. 8).
- Thêm báo cáo Slither làm Balanced Accuracy tăng khoảng 0,032 với prompt thường và 0,044 với prompt suy luận (bảng VI, tr. 8).
- Có báo cáo Slither thì LLM cũng dễ lặp lại kết quả của Slither. Với Qwen3 30b thinking, số phát hiện trùng Slither tăng 354% (mục IV-F, tr. 9).
- **Hạn chế tác giả nêu:** bộ chấm tự động sai khoảng 8%, chủ yếu do bỏ sót câu trả lời đúng nhưng diễn đạt lạ (mục IV-G, tr. 10). Tác giả loại 3 nhóm lỗi mà bộ chấm phân loại kém (mục III-D, tr. 6). Việc thử trên contract thật được để cho tương lai (mục VI, tr. 11).

**Nhận xét của người đọc:** Các mức tăng giảm trên khá nhỏ so với dao động giữa các model mà paper ghi là ±0,06 (tr. 8). Phần thiết lập (mục IV-B) không nêu chạy lặp lại nhiều lượt cho mỗi đề.

## 3. Dùng được gì cho đồ án

- Kết quả này ủng hộ quy tắc của nhóm: xóa comment và không để tên file hay tên hàm gợi ý lỗi.
- Nhóm nên cho AI chấm cả bản đã sửa, để đo báo nhầm trên code gần giống nhau.
- Nhóm nên giữ Slither làm mốc so sánh riêng và không đưa báo cáo Slither cho AI, vì AI dễ chép theo.
- Nếu bộ chấm phải tự ghép tên lỗi, cần chấm tay một phần và báo tỷ lệ khớp, giống con số 92% của paper.
- **Khác phạm vi:** paper không chấm số dòng và không chia đề theo mức độ khó.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| Đề theo cặp có lỗi và không có lỗi | Mục I, tr. 2 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| 176 contract | Mục III-A, tr. 5 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| 5 thí nghiệm | Bảng II, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Bộ chấm tự động, 92%, loại 3 nhóm lỗi | Mục III-D, tr. 6 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Balanced Accuracy | Mục IV-D, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Giảm 0,078 khi xóa tên gợi ý | Bảng IV, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Tăng 0,032 và 0,044 khi có Slither | Bảng VI, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Trùng Slither tăng 354% | Mục IV-F, tr. 9 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
| Bộ chấm sai khoảng 8% | Mục IV-G, tr. 10 | [arXiv v1](https://arxiv.org/pdf/2605.11163v1) |
