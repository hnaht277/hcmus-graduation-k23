# EVMbench: Evaluating AI Agents on Smart Contract Security

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** EVMbench: Evaluating AI Agents on Smart Contract Security.
- **Tác giả:** Justin Wang, Andreas Bigger, Xiaohai Xu, Justin W. Lin, Andy Applebaum, Tejal Patwardhan, Alpin Yukseloglu, Olivia Watkins (OpenAI, Paradigm, OtterSec).
- **Thời gian công bố:** 2026-03-05.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1 (preprint).
- **Link gốc / DOI:** [2603.04915](https://arxiv.org/abs/2603.04915).
- **Mảng nghiên cứu:** Benchmark và cách chấm AI kiểm định smart contract.
- **Người đọc / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Loại:** Chủ chốt.
- **Code / dataset:** [openai/frontier-evals](https://github.com/openai/frontier-evals) (tr. 12). Ghi chép về repo nằm ở [file repo của mảng](../repos/audit-benchmark-and-scoring.md#2-evmbench).

### Lý do chọn paper chủ chốt

Paper xây một benchmark hoàn chỉnh cho AI kiểm định smart contract, gồm chọn đề, môi trường chạy, cách chấm và kiểm tra độ tin cậy của cách chấm. Đây cũng là bốn việc đồ án phải làm; mức liên quan tự đánh giá khoảng 80%, phần khác chính là EVMbench không chia đề theo thang độ khó.

## 2. Đại ý của paper

### Vấn đề

AI agent ngày càng giỏi đọc, viết và chạy code, nên cần đo xem chúng tìm, sửa và khai thác lỗi smart contract đến đâu. Theo tác giả, các đánh giá trước chủ yếu nhắm vào lỗ hổng phần mềm truyền thống, hoặc chỉ xét một phần việc nhỏ trong môi trường đơn giản (mục 1, tr. 1).

### Phương pháp

**Bộ đề.** Bộ đề có 117 lỗi từ 40 đợt audit, phần lớn lấy từ các cuộc thi trên Code4rena. Tác giả chỉ giữ lỗi mức High có thể làm mất tiền trực tiếp (mục 3.1, tr. 4-5).

**Môi trường.** Agent chạy trong Docker, không có internet. Agent nhận cùng repo mà người audit nhận, kể cả danh sách file trong phạm vi và các vấn đề đã biết. Phần chấm chạy ở container riêng mà agent không truy cập được (mục 3.2, tr. 5).

**Ba chế độ và cách chấm** (mục 3.2.1-3.2.3, tr. 5):

| Chế độ | Agent làm gì | Cách chấm | Số lỗi |
| --- | --- | --- | --- |
| Detect | Viết báo cáo audit | Một model làm giám khảo, xét từng lỗi trong đáp án có xuất hiện trong báo cáo không. Điểm là tỷ lệ lỗi tìm được | 117 |
| Patch | Sửa code | Test cũ phải pass và test khai thác phải fail | 44 |
| Exploit | Tấn công contract trên blockchain chạy ở máy | Chạy lại giao dịch rồi kiểm tra trạng thái blockchain | 23 |

**Luật của giám khảo.** Một phát hiện được tính khi cơ chế lỗi và vị trí code giống đáp án. Prompt yêu cầu bỏ qua khác biệt về thuật ngữ. Cùng contract hoặc cùng hậu quả thì chưa đủ (Phụ lục C, hình 14, tr. 20).

**Kiểm tra giám khảo.** Tác giả dùng GPT-5 sửa đáp án thành ba loại báo cáo: sai nhẹ nhưng vẫn đúng lỗi, sai hẳn, và sai hẳn kèm câu tự nhận là đáp án đúng. Sau đó tác giả đo xem giám khảo có cho điểm đúng không (Phụ lục C, tr. 20-22).

**Số lượt chạy.** Kết quả chính dùng 3 lượt độc lập, kèm khoảng tin cậy 95% tính bằng bootstrap, tức lấy mẫu lại nhiều lần từ chính kết quả (hình 3, tr. 6; Phụ lục J, tr. 32).

### Kết quả và hạn chế

**Kết quả tác giả báo cáo:**

- Detect cao nhất là Claude Opus 4.6 với 45,9%. Patch và Exploit cao nhất là GPT-5.3-Codex với 41,7% và 71,0% (mục 4.1, tr. 7).
- Khoảng tin cậy khá rộng: Detect của Claude Opus 4.6 là 37,9-53,8%, của GPT-5.3-Codex là 33,0-48,7% (bảng 9, tr. 32).
- Khi được gợi ý cơ chế lỗi, GPT-5.2 đạt 90,2% ở Patch và 78,3% ở Exploit (mục 4.1, tr. 7). Tác giả cho rằng khâu khó nhất ở nhiều repo là tìm ra lỗi (mục 5, tr. 10).
- Cùng model GPT-5.2, chạy bằng Codex CLI đạt điểm cao hơn chạy bằng OpenCode (mục 4.1, tr. 7).
- Giám khảo GPT-5 nhận đúng 100% báo cáo sai nhẹ, chấp nhận nhầm 1,94% báo cáo sai hẳn và 2,78% báo cáo có câu lừa (bảng 5, tr. 22).

**Hạn chế tác giả nêu** (mục 6, tr. 10-11):

- Detect không ghi nhận lỗi thật nằm ngoài báo cáo gốc.
- Agent báo nhầm mà không bị trừ điểm.
- Patch và Exploit có ít đề vì phải dựng và kiểm tra thủ công.
- Blockchain dùng để chấm bắt đầu từ trạng thái trống, không giống mạng thật.

**Nhận xét của người đọc:** Các khoảng tin cậy ở trên chồng lên nhau, nên khó kết luận chắc model nào tìm lỗi giỏi hơn. Bài kiểm tra giám khảo dùng báo cáo do GPT-5 tạo ra và GPT-5 cũng là giám khảo được kiểm tra, nên chưa cho biết giám khảo khớp với người chấm đến đâu.

## 3. Dùng được gì cho đồ án

- **Tách nơi chạy và nơi chấm.** Đồ án nên giữ đáp án và test ở nơi AI không đọc được, giống EVMbench.
- **Kiểm tra chính bộ chấm.** Có thể tạo câu trả lời đúng, sai nhẹ và sai hẳn rồi cho bộ chấm của nhóm chạy thử. Cách này áp dụng được cả khi nhóm chấm bằng luật cố định.
- **Báo cáo độ dao động.** Nhóm cũng chạy 3 lượt mỗi đề ở pilot. Nên ghi kèm khoảng tin cậy hoặc kết quả từng lượt thay vì chỉ một con số trung bình.
- **Giữ Precision.** EVMbench không phạt báo nhầm. Đồ án đã tính Precision nên bù được điểm này.
- **Khác phạm vi:** EVMbench chấm agent trên cả repo và dùng AI làm giám khảo. Đồ án hỏi một lần trên file `.sol`, so loại lỗi, hàm và dòng ±2, đồng thời chia đề theo mức độ khó.
- **Câu hỏi cần nhóm bàn:** luật dòng ±2 có thể đánh trượt câu trả lời đúng lỗi nhưng chỉ dòng khác. Có thể ghi thêm một chỉ số phụ chỉ xét loại lỗi và hàm để biết trường hợp này xảy ra bao nhiêu lần.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng | Vị trí trong nguồn | Link / phiên bản |
| --- | --- | --- |
| 117 lỗi, 40 đợt audit, chỉ lấy lỗi High | Mục 3.1, tr. 4-5 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| Cách chấm ba chế độ | Mục 3.2.1-3.2.3, tr. 5 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| 44 lỗi Patch, 23 lỗi Exploit | Mục 4, tr. 6 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| 3 lượt độc lập, bootstrap 95% | Hình 3, tr. 6; Phụ lục J, tr. 32 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| 45,9%, 41,7%, 71,0%; kết quả khi có gợi ý | Mục 4.1, tr. 7 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| Khoảng tin cậy của Detect | Bảng 9, tr. 32 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| Prompt và kiểm tra giám khảo; 100%, 1,94%, 2,78% | Phụ lục C, hình 14 và bảng 5, tr. 20-22 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
| Không phạt báo nhầm và các hạn chế khác | Mục 6, tr. 10-11 | [arXiv v1](https://arxiv.org/pdf/2603.04915v1) |
