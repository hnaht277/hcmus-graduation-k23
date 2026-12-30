# Reentrancy Detection in the Age of LLMs

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** Reentrancy Detection in the Age of LLMs.
- **Tác giả:** Dalila Ressi, Alvise Spanò, Matteo Rizzo, Lorenzo Benetollo, Sabina Rossi (Ca' Foscari University of Venice, University of Camerino).
- **Thời gian công bố:** 2026-03-27.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1 (preprint).
- **Link gốc / DOI:** [2603.26497](https://arxiv.org/abs/2603.26497).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Liên quan.
- **Code / dataset:** Paper dẫn một [repo ẩn danh dùng cho bình duyệt](https://anonymous.4open.science/r/reentrancy-detection-benchmarks-A1D7) (tr. 13). Ngày 25/12/2026, link này trả về lỗi 401 khi kiểm tra bằng lệnh, nên chưa xác nhận được nội dung repo.

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

Các công cụ định nghĩa lỗi reentrancy khác nhau, và nhiều bộ dữ liệu có nhãn mâu thuẫn. Vì vậy khó so sánh công cụ một cách tin cậy (mục III, tr. 3-4).

### Phương pháp

Tác giả làm hai bộ đề. Bộ Aggregated gồm 432 contract thật, được ba tác giả đọc và gán nhãn lại (mục IV-A, tr. 4-5). Bộ RSD gồm 143 contract nhỏ tự viết, có cả bản an toàn và bản có lỗi, mỗi nhóm kiểm tra một kiểu reentrancy (mục IV-B, bảng III, tr. 5-6). Trên hai bộ này, tác giả so 12 công cụ phân tích, 10 model học máy và 9 LLM (tr. 1). LLM chạy với temperature bằng 0, trả lời contract có lỗi hay không (mục V-A, tr. 9).

### Kết quả và hạn chế

| Đối tượng | F1 trên Aggregated | F1 trên RSD |
| --- | --- | --- |
| Slither | 0,92 | 0,76 |
| o3-mini | 0,96 | 0,79 |
| o4-mini | 0,93 | 0,82 |
| gpt-oss | 0,88 | 0,85 |

Nguồn: bảng IV, tr. 10.

- Slither có Recall 0,82 và Precision 0,71 trên RSD (bảng IV, tr. 10).
- Trong 12 công cụ, 4 công cụ lỗi 100% trên RSD, là bộ dùng cú pháp Solidity mới (bảng IV, tr. 10).
- **Hạn chế tác giả nêu:** nhãn gán tay vẫn có thể sai; LLM có hỗ trợ rà nhãn nên đáp án có thể nghiêng về phía LLM, nhất là o3-mini; hai bộ đề không đại diện cho toàn bộ Ethereum (mục VII, tr. 12).

**Nhận xét của người đọc:** Vài con số trong paper không khớp nhau. Phần chữ ghi 122 contract có lỗi và 314 an toàn, cộng lại là 436, còn bảng II ghi 120 và 312, cộng lại đúng 432 (tr. 5). Phần tóm tắt ghi F1 cao nhất của công cụ và học máy là 0,87, còn bảng IV ghi Slither đạt 0,92. Ghi chép này lấy số theo bảng.

## 3. Dùng được gì cho đồ án

- Bộ RSD giống cách nhóm làm đề: contract nhỏ, tự viết, mỗi đề nhắm một kiểu lỗi. Cặp bản an toàn và bản có lỗi giúp đo báo nhầm, nên nhóm có thể cho AI chấm cả bản đã sửa.
- Kết quả Slither trên RSD là mốc tham khảo khi nhóm chạy Slither trên đề reentrancy.
- Khi Slither không biên dịch được đề, cần ghi riêng là "lỗi chạy" thay vì tính là không tìm thấy lỗi.
- **Khác phạm vi:** paper chỉ xét reentrancy và chỉ hỏi có lỗi hay không, còn đồ án có nhiều loại lỗi và chấm cả hàm lẫn dòng.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| Công cụ định nghĩa reentrancy khác nhau | Mục III, tr. 3-4 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| 432 contract, gán nhãn lại | Mục IV-A, tr. 4-5 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| 143 contract tự viết | Mục IV-B, bảng III, tr. 5-6 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| 12 công cụ, 10 model học máy, 9 LLM | Abstract, tr. 1 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| Temperature bằng 0 | Mục V-A, tr. 9 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| F1, Precision, Recall và tỷ lệ lỗi chạy | Bảng IV, tr. 10 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
| Hạn chế về nhãn và tính đại diện | Mục VII, tr. 12 | [arXiv v1](https://arxiv.org/pdf/2603.26497v1) |
