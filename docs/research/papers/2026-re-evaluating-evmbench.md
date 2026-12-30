# Re-Evaluating EVMBench: Are AI Agents Ready for Smart Contract Security?

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** Re-Evaluating EVMBench: Are AI Agents Ready for Smart Contract Security?.
- **Tác giả:** Chaoyuan Peng, Lei Wu, Yajin Zhou (Zhejiang University, BlockSec).
- **Thời gian công bố:** 2026-03-11.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1 (preprint).
- **Link gốc / DOI:** [2603.10795](https://arxiv.org/abs/2603.10795).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Liên quan.
- **Code / dataset:** [blocksecteam/ReEVMBench](https://github.com/blocksecteam/ReEVMBench) (tr. 1).

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

EVMbench chỉ thử 14 cấu hình agent, và đa số đề có trước ngày model ra mắt nên model có thể đã gặp khi huấn luyện (mục 1, tr. 1-2). Tác giả kiểm tra xem kết luận của EVMbench còn đúng khi mở rộng hai điểm này không.

### Phương pháp

Tác giả dùng lại đề và cách chấm của EVMbench, tăng lên 26 cấu hình cho Detect và 15 cho Exploit (mục 3.1, tr. 4). Tác giả thêm bộ Incidents gồm 22 vụ tấn công thật xảy ra sau khi các model được phát hành (mục 3.2, tr. 5-6). Giám khảo cũng được kiểm tra lại bằng ba model khác nhau (mục 3.3, tr. 6-7).

### Kết quả và hạn chế

- Điểm Detect cao nhất là 47,5%, gần với EVMbench, nhưng thứ hạng model thay đổi theo đề, theo nhiệm vụ và theo công cụ chạy agent (tr. 2; bảng 5, tr. 8).
- Cùng một model, đổi công cụ chạy agent có thể làm điểm Detect lệch tới 5 điểm phần trăm (mục 4.1, tr. 9).
- Trên 22 vụ thật, agent tốt nhất phát hiện 65% (13/20 vụ chấm được), nhưng không agent nào khai thác thành công trong 110 lượt thử (bảng 8, tr. 13; mục 5.2, tr. 14).
- GPT-5.2 và GPT-5.3-Codex làm giám khảo chỉ chấp nhận nhầm 0,83% báo cáo sai, so với 2,50% của GPT-5 (bảng 6, tr. 10).
- **Hạn chế tác giả nêu:** đa số cấu hình chỉ chạy một lượt, không có khoảng tin cậy; chỉ đo Recall và không phạt báo nhầm; bộ Incidents nhỏ (mục 8, tr. 17).

**Nhận xét của người đọc:** Paper ghi EVMbench có 120 lỗi, còn bản arXiv v1 của EVMbench ghi 117. Tác giả giải thích là họ trích bản chính thức, số liệu hơi khác bản arXiv (chú thích 1, tr. 1). Vì đa số cấu hình chỉ chạy một lượt, một phần thay đổi thứ hạng có thể do ngẫu nhiên.

## 3. Dùng được gì cho đồ án

- Đây là lý do rõ ràng để giữ nhiều lượt chạy cho mỗi đề và không xếp hạng model dựa trên chênh lệch nhỏ.
- Khi báo cáo, cần ghi đủ tên model, phiên bản, mức suy luận và cách gọi model, vì các yếu tố này làm đổi điểm.
- Nhóm nên tiếp tục tính Precision, đúng phần mà paper nói cả hai benchmark còn thiếu.
- **Khác phạm vi:** paper đánh giá agent trên repo thật và có phần Exploit; đồ án hiện hỏi một lần và chỉ chấm phần phát hiện lỗi.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| Hai điểm yếu của EVMbench | Mục 1, tr. 1-2 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| 26 và 15 cấu hình | Mục 3.1, tr. 4 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| 22 vụ thật và tiêu chí chọn | Mục 3.2, tr. 5-6 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| Detect cao nhất 47,5% | Bảng 5, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| Công cụ chạy agent làm lệch tới 5 điểm | Mục 4.1, hình 1, tr. 9 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| Tỷ lệ giám khảo chấp nhận nhầm | Bảng 6, tr. 10 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| 65% (13/20) | Bảng 8, tr. 13 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| 0/110 lượt khai thác thành công | Mục 5.2, tr. 14 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
| Một lượt chạy, chỉ đo Recall | Mục 8, tr. 17 | [arXiv v1](https://arxiv.org/pdf/2603.10795v1) |
