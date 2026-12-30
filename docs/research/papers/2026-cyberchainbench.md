# CyberChainBench: Can AI Agents Secure Smart Contracts Against Real-World On-Chain Vulnerabilities?

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** CyberChainBench: Can AI Agents Secure Smart Contracts Against Real-World On-Chain Vulnerabilities?.
- **Tác giả:** Jintao Huang, Fengqing Jiang, Radha Poovendran, Zhiqiang Lin (The Ohio State University, University of Washington).
- **Thời gian công bố:** 2026-06-24.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1 (preprint).
- **Link gốc / DOI:** [2606.26216](https://arxiv.org/abs/2606.26216).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Liên quan.
- **Code / dataset:** [defai-labs/CyberChainBench](https://github.com/defai-labs/CyberChainBench) (tr. 1).

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

Theo tác giả, chưa có benchmark nào vừa cho agent làm việc với trạng thái blockchain thật, vừa đo đủ ba việc phát hiện, khai thác và vá lỗi (mục 1, tr. 1-2).

### Phương pháp

Bộ đề có 541 vụ tấn công thật lấy từ DeFiHackLabs. Một agent gán nhãn trước, sau đó người kiểm tra lại toàn bộ và sửa 141 chỗ sai (mục 3.2.1, tr. 4-5). Lỗi được chia thành 5 loại theo nguyên nhân gốc (mục 3.1, tr. 3). Ở phần phát hiện, agent trả về JSON gồm loại lỗi và hàm. Bộ chấm so với đáp án sau khi quy các tên gọi tương đương về một tên; đúng cả hai được 1 điểm, còn lại 0 điểm (mục 3.3, tr. 8). Phần khai thác và phần vá được chấm bằng cách chạy thật trên bản sao của blockchain (tr. 9).

### Kết quả và hạn chế

- Cấu hình tốt nhất đạt 37,5% ở phát hiện và 43,7% ở khai thác (bảng 4, tr. 7).
- Phát hiện giảm theo độ khó: GPT-5.5 đạt 43,2% ở đề dễ, 34,9% ở đề vừa và 27,9% ở đề khó (bảng 4, tr. 7).
- Điểm phát hiện giảm 12-16 điểm phần trăm trên các vụ xảy ra sau mốc kiến thức của model (mục 4.2, tr. 10).
- Khi chưa quy tên lỗi về một chuẩn, câu trả lời đúng ý nhưng khác tên bị 0 điểm (mục 4.3, tr. 11).
- **Hạn chế tác giả nêu:** model có thể đã đọc về các vụ này khi huấn luyện; phần vá chỉ có 94 đề; hầu hết vụ tấn công chỉ gồm một giao dịch (tr. 12).

**Nhận xét của người đọc:** Phần tóm tắt ghi điểm vá cao nhất là 23,4%, nhưng bảng 4 ghi GPT-5.2 đạt 24,5%, nên ghi chép này không dùng số liệu phần vá. Độ khó do GPT-5.4 gán theo độ phức tạp của cách khai thác (mục 3.2.1, tr. 5), không theo độ khó để nhận ra lỗi. Phần thiết lập thí nghiệm (mục 4.1) không nêu số lượt chạy lặp lại cho mỗi đề.

## 3. Dùng được gì cho đồ án

- Đây là cách chấm gần với nhóm nhất: AI trả lời theo cấu trúc cố định, bộ chấm so loại lỗi và hàm mà không cần AI làm giám khảo.
- Nhóm nên có bảng tên lỗi tương đương, để câu trả lời đúng ý nhưng khác tên không bị tính sai. Bảng này cần chốt trước khi chạy.
- Nên định nghĩa rõ "hàm có lỗi" khi lỗi đi qua nhiều hàm. Paper chọn hàm cần sửa để hết lỗi (mục 3.2.3, tr. 6).
- **Khác phạm vi:** đồ án chấm thêm số dòng, có tính báo nhầm, và tăng độ khó từ cùng một lỗi gốc thay vì gán độ khó cho các vụ khác nhau.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| 541 vụ, kiểm tra tay, sửa 141 chỗ | Mục 3.2.1, tr. 4-5 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| 5 loại lỗi theo nguyên nhân gốc | Mục 3.1, tr. 3 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Luật chấm loại lỗi và hàm | Mục 3.3, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| 37,5%, 43,7% và điểm theo độ khó | Bảng 4, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Giảm 12-16 điểm sau mốc kiến thức | Mục 4.2, tr. 10 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Quy tên lỗi về một chuẩn | Mục 4.3, tr. 11 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Cách gán độ khó | Mục 3.2.1, bước 5, tr. 5 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Định nghĩa hàm có lỗi | Mục 3.2.3, tr. 6 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
| Hạn chế | Phần Limitations, tr. 12 | [arXiv v1](https://arxiv.org/pdf/2606.26216v1) |
