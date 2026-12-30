# FORGE: An LLM-driven Framework for Large-Scale Smart Contract Vulnerability Dataset Construction

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** FORGE: An LLM-driven Framework for Large-Scale Smart Contract Vulnerability Dataset Construction.
- **Tác giả:** Jiachi Chen, Yiming Shen, Jiashuo Zhang, Zihao Li, John Grundy, Zhenzhe Shao, Yanlin Wang, Jiashui Wang, Ting Chen, Zibin Zheng.
- **Thời gian công bố:** 2025-06-23.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1, bài được nhận tại ICSE 2026.
- **Link gốc / DOI:** [2506.18795](https://arxiv.org/abs/2506.18795).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Liên quan.
- **Code / dataset:** [shenyimings/FORGE-Artifacts](https://github.com/shenyimings/FORGE-Artifacts) (tr. 2).

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

Làm bộ dữ liệu lỗi smart contract bằng tay tốn nhiều công, và mỗi bộ lại đặt tên lỗi một kiểu (mục 1, tr. 1-2).

### Phương pháp

FORGE dùng LLM đọc báo cáo audit, tách từng lỗi, xếp loại theo CWE (danh mục điểm yếu phần mềm dùng chung), rồi lấy mã nguồn tương ứng (mục 3.1, tr. 3). Để kiểm tra chất lượng, hai tác giả độc lập đối chiếu 96 mẫu ngẫu nhiên, người thứ ba tham gia khi hai người không thống nhất (mục 4.2, tr. 7). Sau đó tác giả dùng SmartBugs chạy 13 công cụ trên bộ dữ liệu. Phần này chấm ở mức contract: công cụ báo bất kỳ lỗi nào trong contract có lỗi thì được tính là đúng (mục 4.4, tr. 8).

### Kết quả và hạn chế

- Từ 6.454 báo cáo audit, FORGE tạo ra 27.497 lỗi thuộc 296 loại CWE, trong 81.390 file Solidity (tr. 1; bảng 1, tr. 6).
- Khâu tách thông tin có Precision 95,6% và Recall 78,4% (bảng 2, tr. 7). Mức đồng thuận với người khi xếp loại lỗi là 0,87 theo Krippendorff's alpha (mục 4.3, tr. 8).
- F1 cao nhất trong 13 công cụ là 18,59% của Semgrep. Slither đạt F1 12,66%, với Precision 9,03% và Recall 21,19% (bảng 3, tr. 8).
- **Hạn chế tác giả nêu:** nhãn do LLM tạo nên không chính xác tuyệt đối; CWE không được thiết kế riêng cho smart contract; dữ liệu chỉ lấy từ báo cáo audit (mục 5.2, tr. 10).

**Nhận xét của người đọc:** Cách chấm ở mức contract khá dễ, vì công cụ có thể được tính đúng dù báo sai loại lỗi hoặc sai chỗ. Điểm vẫn thấp, nhưng không nên so trực tiếp với điểm của nhóm vì luật chấm và bộ đề khác nhau.

## 3. Dùng được gì cho đồ án

- Paper là ví dụ rõ về việc luật chấm quyết định ý nghĩa của điểm số. Báo cáo của nhóm cần ghi luật chấm ngay cạnh kết quả.
- Nhóm có thể học cách kiểm tra nhãn: hai người làm độc lập, người thứ ba xử lý khi khác ý, rồi báo mức đồng thuận.
- Mỗi lỗi trong FORGE có loại, mức nghiêm trọng, mô tả và vị trí (mục 4.1, tr. 6-7). Có thể đối chiếu các trường này với đáp án của nhóm.
- **Khác phạm vi:** FORGE lấy lỗi có sẵn từ báo cáo audit với nhãn do LLM tạo. Nhóm tự viết đề, có test chứng minh lỗi và không để LLM tạo lỗi.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| Hai vấn đề của bộ dữ liệu làm tay | Mục 1, tr. 1-2 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| 6.454 báo cáo, 27.497 lỗi, 296 loại CWE, 81.390 file | Abstract, tr. 1; bảng 1, tr. 6 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| Kiểm tra 96 mẫu | Mục 4.2, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| Precision 95,6%, Recall 78,4% | Bảng 2, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| Mức đồng thuận 0,87 | Mục 4.3, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| Chấm ở mức contract, dùng SmartBugs | Mục 4.4, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| F1 của 13 công cụ | Bảng 3, tr. 8 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
| Hạn chế | Mục 5.2, tr. 10 | [arXiv v1](https://arxiv.org/pdf/2506.18795v1) |
