# Ghi chép repo: Bộ đề và cách chấm

## 1. Thông tin mảng

- **Mảng / phạm vi:** Bộ đề và cách chấm. Bộ dữ liệu lỗ hổng, chỉ số và cách chấm khi đánh giá LLM kiểm định smart contract, gồm cả vấn đề nhiễm dữ liệu.
- **Người khảo sát / ticket:** Quang, [SCRUM-57](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-57).

## 2. Block-Bench/blockbench-artifact

### Thông tin nguồn

- **GitHub URL:** https://github.com/Block-Bench/blockbench-artifact
- **Số sao:** 1 (0 fork).
- **Commit gần nhất:** 30/09/2026, [`bc976d0`](https://github.com/Block-Bench/blockbench-artifact/commit/bc976d098c6039d0f23c1bc1afca255327f0cff7), branch `main`.
- **Ngày kiểm tra:** 2026-12-30.
- **Phiên bản tham chiếu:** commit `bc976d0`; repo chưa có tag.
- **Giấy phép:** code MIT, nhãn và metadata CC BY 4.0. Contract Solidity giữ giấy phép gốc, không đồng nhất (`NOTICE.md`).
- **Lý do chọn:** repo chính thức chứa kết quả chạy và code tính số liệu của paper chủ chốt [BlockBench](../papers/2026-blockbench.md). Repo ít sao và cả 5 commit đều trong ngày 30/09/2026, nên được chọn vì gắn trực tiếp với paper, không phải vì mức phổ biến.

### Repo làm gì

- **Vấn đề giải quyết:** cho phép người khác tính lại các bảng số liệu của paper từ kết quả chạy thô.
- **Đầu vào:** câu trả lời của 7 model và nhận xét của các LLM chấm, lưu dạng JSON.
- **Đầu ra:** các bảng trong `results/`: tỷ lệ phát hiện, báo động giả, độ đồng thuận, CodeActs.
- **Không có trong repo:** bộ contract đầy đủ và code biến đổi. README của repo ghi hai phần này nằm ở [Block-Bench/base](https://github.com/Block-Bench/base).

### Cách hoạt động

Chỉ đọc README, code và một phần dữ liệu; **chưa chạy** các script của repo.

1. **Lưu kết quả theo lần chạy:** `runs/2026-01` có DS, TC và 34 mẫu GS; `runs/2026-05` có 106 mẫu GS và tập sạch. Mỗi lần chạy có `MANIFEST.json` ghi model, số mẫu đã chạy và phần còn thiếu.
2. **Lưu từng mẫu:** mỗi cặp model–contract có một file câu trả lời (`detection/`) và một file cho mỗi LLM chấm (`judge/`).
3. **Quyết định "tìm đúng lỗi":** quy tắc nằm trong `config/analysis.yaml` và `analysis/judge_rules.py`, khác nhau giữa các tập:

   | Tập    | LLM chấm                                             | Tính là đúng khi                          |
   | ------ | ---------------------------------------------------- | ----------------------------------------- |
   | DS, TC | GLM-4.7, MIMO-v2-Flash, Mistral-Large; lấy đa số 2/3 | `complete_found` **hoặc** `partial_found` |
   | GS     | Chỉ GLM-4.7                                          | Chỉ `complete_found`                      |

4. **Tính thống kê:** bootstrap 1.000 lần, kiểm định McNemar, hiệu chỉnh Holm (`analysis/stats.py`).
5. **Xuất bảng:** `analysis/build_tables.py` và `analysis/build_appendix.py` ghi ra `results/`. README ghi chỉ cần Python 3.9 trở lên, không cần cài thêm thư viện.

### Điểm cần cẩn thận khi dùng số liệu

**1. Đầu vào GS của lần chạy tháng 5 nhiều khả năng đã chứa sẵn đáp án.** Đây là phân tích của người khảo sát, không phải tuyên bố của tác giả.

Repo ghi 34 contract GS được chạy hai lần với cùng prompt, model và LLM chấm, chỉ khác ngày (`results/table4_and_10_gs.md`). Điểm lại chênh rất lớn:

| Model            | 01/2026 | 05/2026 |
| ---------------- | ------- | ------- |
| Claude Opus 4.5  | 8,8     | 97,1    |
| Llama 4 Maverick | 0,0     | 97,1    |
| GPT-5.2          | 5,9     | 76,5    |

Kiểm tra bản ghi `gs/direct` của ba model này trên cả 34 contract:

- **Đầu vào không giống nhau:** ở 33/34 contract, lần chạy tháng 5 dài hơn khoảng 230–1.110 token (`api_metrics.input_tokens`).
- **Phần dài thêm khớp với phần chú thích đáp án:** `Block-Bench/base` có hai bản của mỗi contract GS. Bản `original` có khối chú thích ghi loại lỗi, mô tả, hàm lỗi, dòng lỗi và cách sửa; bản `cleaned` đã xóa. Số token tăng thêm tương quan 0,98–0,99 với chênh lệch độ dài giữa hai bản.
- **Mẫu đối chứng `gs_030`:** hai bản dài bằng nhau, đầu vào gần như không đổi, và cả ba model đều trượt ở tháng 5. Đây là mẫu duy nhất Claude và Llama trượt.

Cách giải thích hợp lý nhất là tháng 1 dùng bản `cleaned`, còn tháng 5 dùng bản `original`. Nếu đúng, mức 84,7% của GS-Orig trong paper phản ánh việc đọc đáp án trong chú thích, không phải tác động của thời gian công khai. **Chưa thể khẳng định**, vì các bản ghi đã xem không lưu prompt, dù README của repo nói có.

**2. DS và GS dùng hai quy tắc chấm khác nhau** (bảng ở trên), nên không nên so trực tiếp 86,5% với 27,6%. Tác giả ghi rằng nếu chấm GS theo quy tắc của DS/TC thì Claude được 34,9% thay vì 33,0% (`docs/OPEN_QUESTIONS.md`, mục 1).

**3. Điểm DS và TC có thể thấp hơn thực tế.** Theo tác giả, 8.054 trong 15.776 file chấm DS/TC dùng khóa cũ `found` thay cho `complete_found`, và bị tính là không tìm ra lỗi (`docs/OPEN_QUESTIONS.md`, mục 2).

**4. Một số bảng của repo lệch với paper.** Ví dụ GS-Orig của GPT-5.2 là 76,5 trong repo và 78,8 trong paper; của DeepSeek là 82,4 và 84,8.

> `docs/OPEN_QUESTIONS.md` đã bị xóa khỏi bản hiện tại, chỉ còn trong commit cũ `137c0a2`, nhưng code vẫn nhắc tới file này.

### Tài liệu và code đã xem

| Nội dung dùng làm căn cứ                        | File / mục                                                                       | Link tham chiếu                                                                                                                                     |
| ----------------------------------------------- | -------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mục đích, cấu trúc, cách chạy                   | `README.md`                                                                      | [README](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/README.md)                                |
| LLM chấm, quy tắc gộp phiếu                     | `config/analysis.yaml`                                                           | [analysis.yaml](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/config/analysis.yaml)              |
| Quy tắc "tìm đúng lỗi"                          | `analysis/judge_rules.py`                                                        | [judge_rules.py](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/analysis/judge_rules.py)          |
| Bootstrap, McNemar, Holm, kappa                 | `analysis/stats.py`                                                              | [stats.py](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/analysis/stats.py)                      |
| Điểm GS của hai lần chạy                        | `results/table4_and_10_gs.md`                                                    | [table4_and_10_gs.md](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/results/table4_and_10_gs.md) |
| Điểm DS và TC                                   | `results/table3_ds_tc.md`                                                        | [table3_ds_tc.md](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/results/table3_ds_tc.md)         |
| Số mẫu đã chạy và phần thiếu                    | `runs/2026-05/MANIFEST.json`                                                     | [MANIFEST.json](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/runs/2026-05/MANIFEST.json)        |
| Bản ghi GS của 3 model, 34 contract, 2 lần chạy | `runs/*/detection/<model>/gs/direct/`, `runs/*/judge/glm-4.7/<model>/gs/direct/` | [runs](https://github.com/Block-Bench/blockbench-artifact/tree/bc976d098c6039d0f23c1bc1afca255327f0cff7/runs)                                       |
| Các vấn đề tác giả tự ghi nhận                  | `docs/OPEN_QUESTIONS.md` (commit cũ)                                             | [OPEN_QUESTIONS.md](https://github.com/Block-Bench/blockbench-artifact/blob/137c0a2bb3b47c58d5bf78c8aaeb9aa162fc7c80/docs/OPEN_QUESTIONS.md)        |
| Giấy phép từng nguồn contract                   | `NOTICE.md`                                                                      | [NOTICE.md](https://github.com/Block-Bench/blockbench-artifact/blob/bc976d098c6039d0f23c1bc1afca255327f0cff7/NOTICE.md)                             |
| Hai bản `original` và `cleaned` của contract GS | `dataset/gold_standard/` trong `Block-Bench/base`                                | [gold_standard](https://github.com/Block-Bench/base/tree/ed3e52800e2b0a171a69aeb9eee95a8eb068e54a/dataset/gold_standard)                            |

### Dùng được gì cho đồ án

**Có thể học:**

- **Đặt quy tắc chấm trong một file cấu hình:** hợp với module "Bộ đánh giá", giúp mọi bảng số liệu dùng cùng một quy tắc.
- **Lưu riêng câu trả lời của model và kết quả chấm:** có thể chấm lại khi đổi quy tắc mà không tốn tiền gọi lại model.
- **Ghi rõ mẫu số và mẫu bị thiếu cho từng lần chạy:** ví dụ Gemini chỉ được đánh giá trên 52/100 contract sạch.
- **Tách ba mức:** đúng vị trí, đúng loại lỗi, đúng nguyên nhân gốc. Cách này giúp trả lời câu hỏi AI hiểu lỗi hay chỉ nhớ mẫu.

**Cần tránh:**

- **Để lộ đáp án trong đề:** xóa chú thích, tên hàm và tên file gợi ý trước khi gửi cho model, và có bước kiểm tra tự động.
- **Không lưu đầu vào:** nên lưu nguyên prompt, hoặc mã hash của prompt và contract, cho mỗi lần gọi.
- **Dùng quy tắc chấm khác nhau giữa các mức:** sẽ không so sánh được Mức 1 với Mức 2.

**Khác với đồ án:** BlockBench chấm bằng LLM và lấy lỗi có sẵn. Đồ án cấy lỗi bằng mẫu viết tay và chứng minh lỗi bằng test Foundry, nên biết chắc vị trí và loại lỗi, có thể bớt phụ thuộc vào LLM chấm.

**Gợi ý cho Mức 2:** phép Chameleon đổi từ vựng sang lĩnh vực khác, gần với cách Mức 2 đổi bối cảnh nghiệp vụ. Trên TC, Claude giảm từ 71,7% (Minimal Sanitization) xuống 43,5% (Chameleon). Có thể so Mức 1 với Mức 2 theo cặp cùng lỗi như vậy.

### Điều chưa xác minh

- Nội dung chính xác của đầu vào GS tháng 5; cần hỏi tác giả hoặc tìm được prompt gốc.
- 72 mẫu GS-New dùng bản contract nào, và bốn model còn lại có cùng hiện tượng hay không.
- Đầu vào của DS và TC có lẫn chú thích đáp án hay không.
- Chưa chạy script để tái tạo các bảng.

## 3. Tổng hợp các repo trong mảng

Mới khảo sát một repo nên chưa có so sánh. Bổ sung khi có thêm repo.
