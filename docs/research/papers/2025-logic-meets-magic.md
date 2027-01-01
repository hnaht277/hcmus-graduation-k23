# Logic Meets Magic: LLMs Cracking Smart Contract Vulnerabilities

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** Logic Meets Magic: LLMs Cracking Smart Contract Vulnerabilities.
- **Tác giả:** ZeKe Xiao, Qin Wang, Hammond Pearce, Shiping Chen (UNSW Sydney & CSIRO Data61).
- **Thời gian công bố:** 2025-01-13.
- **Phiên bản đang đọc / nơi công bố:** arXiv:2501.07058v1 (`cs.CR`); có ghi nhận bản hội nghị tại IEEE International Conference on Blockchain (ICBC 2025) theo DBLP (chưa xác minh DOI và số trang bản chính thức khi kiểm tra ngày 31/12/2026).
- **Link gốc / DOI:** https://arxiv.org/abs/2501.07058
- **Mảng nghiên cứu:** Bộ đề và cách chấm.
- **Người đọc / ticket:** My, [SCRUM-58](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-58).
- **Loại:** Liên quan.
- **Code / dataset:** Paper không công bố mã nguồn/dataset riêng (chỉ dùng 3 bộ dữ liệu công khai; kiểm tra trên arXiv:2501.07058v1 ngày 01/01/2027).

### Lý do chọn paper chủ chốt

Không áp dụng.

## 2. Đại ý của paper

### Vấn đề

Các nghiên cứu dùng LLM để phát hiện lỗ hổng smart contract trước đây gặp nút thắt lớn về tỷ lệ báo nhầm (false-positive rate - FPR) cao và phần lớn chỉ đánh giá trên các phiên bản Solidity cũ (như v0.4) thay vì môi trường Solidity hiện đại (v0.8) (Abstract, §I).

### Phương pháp

- Tác giả đánh giá 5 LLM đa hãng (`GPT-4o-mini`, `Gemini 1.5 Pro`, `Claude 3.5 Sonnet`, `Yi-large`, `Qwen-plus`, cấu hình `temperature = 0.7`, các tham số khác mặc định) tập trung trên smart contract viết bằng Solidity v0.8 và đối chiếu với v0.4 (§III.A, §III.C, Table I, §IV.A.1).
- Nghiên cứu sử dụng 3 bộ dữ liệu công khai (§III.B):
  - `TOP200`: 303 dự án mã nguồn mở, ~1.000 contract (gồm cả v0.4 và v0.8), giả định không có lỗ hổng đáng kể để đo FPR (§III.B.1, §IV.A).
  - `Web3Bugs`: trích từ Code4rena, chủ yếu v0.8, ~10 dự án/nhóm để đo khả năng phát hiện 6 loại lỗi: Re-entrancy, Arithmetic issues, DoS, Access control, Manipulated price, Oracle issues (§III.B.2, §IV.B, Table III).
  - `M.Q-Smart-Contract-Dataset`: 48 contract Solidity v0.4, gồm 12 contract có lỗi cho từng loại Arithmetic Issue và Re-entrancy để đối chứng v0.4 với v0.8 (§III.B.3, §IV.C.2).
- Để giảm FPR mà không cần fine-tune/huấn luyện lại model, tác giả đổi từ prompt hỏi mở chung (contract có lỗi nào không) sang prompt phân loại nhị phân hỏi tập trung từng loại lỗi cụ thể (có/không có lỗi X) (§IV.A.1, §IV.B.1).
- **Cách chấm và các chỉ số đánh giá (§IV.A.1, §IV.B.1, công thức (1)–(4)):** chấm phân loại nhị phân (`yes`/`no`) ở mức toàn bộ contract (`TP`: có lỗi, AI trả lời đúng có lỗi; `TN`: không lỗi, AI trả lời đúng không lỗi; `FP`: không lỗi nhưng AI báo có lỗi; `FN`: có lỗi nhưng AI bỏ sót hoặc từ chối đánh giá):
  - `FPR = FP / (FP + TN)`: tỷ lệ báo nhầm trên các contract không có lỗi.
  - `Recall = TP / (TP + FN)`: tỷ lệ phát hiện đúng trên tổng số contract thực sự có lỗi.
  - `Precision = TP / (TP + FP)`: tỷ lệ đoán đúng trong số các contract AI báo có lỗi.
  - `Accuracy = (TP + TN) / (TP + FP + TN + FN)`: tỷ lệ trả lời đúng trên tổng số contract.

### Kết quả và hạn chế

- **Kết quả:**
  - Khi dùng prompt hỏi mở trên `TOP200` (997 contract), FPR của cả 5 model đều cao, từ 0,45 (`Yi-large`) đến 0,85 (`GPT-4o-mini`) (§IV.A.2, Table II).
  - Khi đổi sang prompt hỏi từng loại lỗi cụ thể trên `Web3Bugs`, FPR giảm hơn 60% trên các model (vd `GPT-4o-mini` giảm từ 0,85 xuống 0,07–0,37 tùy loại lỗi) (Abstract, §IV.B.2, Table IV, Fig. 2(a)).
  - Recall của một số loại lỗi trên Solidity v0.8 giảm mạnh so với v0.4, xuống chỉ còn 13% (cụ thể `GPT-4o-mini` trên Re-entrancy giảm từ 0,92 ở v0.4 xuống 0,13 ở v0.8; Arithmetic Issue giảm từ 0,75 xuống 0,20; `Claude 3.5 Sonnet` trên Re-entrancy từ 1,00 xuống 0,20) (Abstract, Table IV, Fig. 2(b)–(c)).
  - Tồn tại đánh đổi giữa khả năng phát hiện và FPR: model có recall cao nhất (`Gemini 1.5 Pro`: recall 0,92–1,00 trên v0.8) cũng có FPR cao nhất (0,38–0,65), trong khi `Yi-large` và `Qwen-plus` giữ FPR rất thấp (0–0,18) nhưng bỏ sót phần lớn lỗi (§IV.C.3, Table IV).
- **Hạn chế tác giả nêu:**
  - Với **Arithmetic Issue** (§IV.C.1): LLM thấy contract dùng Solidity v0.8 (compiler tự kiểm tra overflow/underflow) liền kết luận không có lỗi và bỏ qua các lỗi tính toán sai, còn ở v0.4 thì cứ thiếu thư viện như `SafeMath` là báo lỗi.
  - Với **Re-entrancy** (§IV.C.2): LLM chủ yếu dựa vào việc kiểm tra sự hiện diện của thư viện/framework bảo vệ (như OpenZeppelin `ReentrancyGuard`, `TimelockController`) rồi mặc định đánh dấu an toàn, bỏ qua trường hợp cơ chế bảo vệ yếu hoặc bị vượt qua; ngoài ra còn kiểm tra sai mẫu _checks-effects-interactions_ và gặp khó với các thiết kế tấn công phức tạp.
  - Đánh đổi giữa recall cao và FPR cao giữa các model (§IV.C.3).
- **Nhận xét người đọc:** Bộ đánh giá dựa trên dataset công khai nên chưa loại trừ rủi ro data contamination/rò rỉ dữ liệu kiểm thử; paper chỉ yêu cầu AI trả lời `yes`/`no` xem file `.sol` có lỗi hay không chứ không yêu cầu chỉ rõ hàm hay dòng chứa lỗi; chưa chia thang độ khó theo mức biến đổi đề và dù đặt `temperature = 0.7`, paper không thấy chạy lặp nhiều lượt để đo độ ổn định.

## 3. Dùng được gì cho đồ án

_Lưu ý: Các điểm dưới đây là nhận xét và đề xuất của người đọc, chưa phải quyết định đã được nhóm duyệt._

### 3.1. Áp dụng vào thiết kế bộ đề và đề Mức 2

- **Củng cố lựa chọn Solidity 0.8.24 cho benchmark (Abstract, Table IV):**
  - _Thực tế từ paper:_ recall của LLM tụt mạnh xuống còn 13% trên Solidity v0.8 so với v0.4, cho thấy đánh giá trên phiên bản Solidity cũ dễ tạo ảo giác về năng lực thật của AI.
  - _Áp dụng:_ củng cố cơ sở cho quyết định cố định bộ đề của đồ án trên Solidity 0.8.24 để phản ánh sát môi trường thực tế hiện nay.
- **Gợi ý phép biến đổi cho đề Mức 2 - gắn với giả thuyết "hiểu lỗi hay nhớ mẫu" (§IV.C.1–§IV.C.2):**
  - _Thực tế từ paper:_ LLM hay dựa vào dấu hiệu bề mặt của compiler và thư viện (như kiểm tra overflow mặc định ở v0.8, `SafeMath`, OpenZeppelin `ReentrancyGuard`, `TimelockController`) để kết luận nhanh thay vì phân tích sâu logic lỗi.
  - _Áp dụng:_ Khi tạo đề Mức 2, có thể ưu tiên kiểm thử các phép biến đổi lợi dụng đặc trưng cú pháp/thư viện quen thuộc của Solidity 0.8 như `use_library`, `use_modifier` hoặc thay đổi cách viết phép tính - Ví dụ:
    - (1) tách phần logic gây lỗi vào thư viện/helper (`use_library`) hoặc dùng `modifier` kiểm tra không kín để xem AI có thấy cấu trúc bảo vệ quen mặt là vội kết luận an toàn không;
    - (2) với lỗi tính toán sai trên Solidity 0.8 (như chia trước nhân - `arithmetic-precision`, hoặc đặt phép tính trong khối `unchecked { ... }`), kiểm tra xem AI có chủ quan vì nghĩ compiler v0.8 đã tự chống lỗi số học hay không.

### 3.2. Áp dụng vào thiết kế prompt và cách đánh giá

- **Kiểm soát FPR khi dùng một prompt chuẩn hóa duy nhất (§IV.B.1–§IV.B.2):**
  - _Vấn đề paper chỉ ra:_ paper giảm hơn 60% FPR nhờ chuyển từ prompt hỏi mở sang prompt hỏi đích danh từng loại lỗi cụ thể.
  - _Áp dụng:_ đồ án dùng chung 1 prompt chuẩn hóa và **không** tiết lộ tên loại lỗi cho AI, nên việc kiểm soát báo nhầm (FPR) sẽ khó hơn. Cần thiết kế cấu trúc prompt chặt chẽ và chạy thử nghiệm trước để tránh làm nhiễu Precision và số báo nhầm trung bình/đề.
- **Không chỉ nhìn Recall mà phải đọc kèm báo nhầm (§IV.C.3, Table IV):**
  - _Thực tế từ paper:_ model có recall cao nhất (`Gemini 1.5 Pro`) đồng thời có FPR cao nhất (0,38–0,65), còn model ít báo nhầm nhất (`Yi-large`, `Qwen-plus`) lại bỏ sót gần hết lỗi.
  - _Áp dụng:_ phù hợp với cách báo cáo nhiều chỉ số của đồ án (Recall đi kèm Precision và số báo nhầm trung bình/đề) thay vì gộp thành một điểm duy nhất.

### 3.3. Khác biệt so với phạm vi đồ án

- **Nguồn đề và kiểm chứng (§III.B):** paper dùng dataset công khai (`TOP200`, `Web3Bugs`, `M.Q-Smart-Contract-Dataset`) và không có bước kiểm chứng khai thác được bằng Foundry test trong Docker như kho đề tự tạo của đồ án.
- **Thang độ khó và cách chấm (§IV.A–§IV.B):** paper chỉ yêu cầu AI trả lời `yes`/`no` xem file `.sol` có lỗi hay không chứ không yêu cầu chỉ rõ hàm hay dòng chứa lỗi; không chia 4 mức độ khó, không áp dụng tiêu chí chấm theo hàm + dòng (`±2`) và mức nghiêm trọng (High/Medium), và không chạy lặp 3–5 lần/model để đo độ ổn định.

## 4. Nguồn dẫn để đối chiếu

| Nhận định hoặc số liệu đã dùng                                                                                                                                | Vị trí trong nguồn                                                                                                                                   | Link / phiên bản                                              |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| Tác giả (ZeKe Xiao, Qin Wang, Hammond Pearce, Shiping Chen), ngày nộp 2025-01-13, chuyên mục `cs.CR`                                                          | Trang 1 (tiêu đề, lề dọc arXiv)                                                                                                                      | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| Bản hội nghị tại IEEE International Conference on Blockchain (ICBC 2025)                                                                                      | Mục tra cứu DBLP (bản PDF arXiv v1 không ghi DOI/số trang bản hội nghị)                                                                              | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058) / DBLP |
| Trọng tâm Solidity v0.8 (so với v0.4), đánh giá 5 LLM đa hãng                                                                                                 | Abstract (trang 1), Mục I (trang 1–2), Mục III.A (trang 2–3)                                                                                         | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| Danh sách 5 LLM (`GPT-4o-mini`, `Gemini 1.5 Pro`, `Claude 3.5 Sonnet`, `Yi-large`, `Qwen-plus`), `temperature = 0.7`                                          | Mục III.C, Table I (trang 3), Mục IV.A.1 (trang 4)                                                                                                   | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| 3 bộ dữ liệu (`TOP200`, `Web3Bugs`, `M.Q-Smart-Contract-Dataset`) và 6 nhóm lỗi thử nghiệm                                                                    | Mục III.B (trang 3), Mục IV.A (trang 4), Mục IV.B.1, Table III (trang 5), Mục IV.C.2 (trang 6–7)                                                     | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| FPR ở RQ1 (0,45–0,85 trên 997 contract TOP200), công thức FPR / Recall / Precision / Accuracy và thiết kế prompt hỏi từng loại lỗi giảm FPR hơn 60% ở RQ2     | Abstract (trang 1), Mục IV.A.1–IV.A.2, Table II (trang 4), Mục IV.B.1–IV.B.2, công thức (1)–(4) (trang 4–5), Table IV (trang 6), Fig. 2(a) (trang 7) | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| Recall trên Solidity v0.8 giảm xuống 13% so với v0.4 (`GPT-4o-mini` Re-entrancy: 0,92 → 0,13) và đánh đổi recall–FPR giữa các model                           | Abstract (trang 1), Mục IV.C, Table IV (trang 6), Mục IV.C.3, Fig. 2(b)–(c) (trang 7)                                                                | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
| Nguyên nhân suy giảm: dựa vào kiểm tra overflow mặc định của v0.8 (bỏ qua tính toán sai) và dựa vào thư viện bảo vệ (`ReentrancyGuard`, `TimelockController`) | Abstract (trang 1), Mục I (trang 2), Mục IV.C.1–IV.C.2 (trang 5–7), Mục VI (trang 9)                                                                 | [arXiv:2501.07058v1](https://arxiv.org/abs/2501.07058)        |
