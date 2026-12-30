# Ghi chú paper: BlockBench

- **Tên đầy đủ:** BlockBench: Contamination-Controlled Evaluation of Large Language Models for Code Analysis
- **Tác giả:** Paul Osemudiame Oamen, Courage Ochuko Mene, Abraham Ugbedeojo Daniel, Ananya Mukherjee, Pius Onobhayedo, Wei Zhao
- **Nơi đăng:** Findings of the ACL: IJCNLP-AACL 2026, tr. 3043–3062
- **Link:** https://aclanthology.org/2026.findings-aacl.154.pdf
- **Website dự án:** https://block-bench.github.io/base/
- **Repo GitHub:** https://github.com/Block-Bench/blockbench-artifact ([ghi chép repo](../repos/benchmark-and-scoring.md))
- **Code / dataset:** có công khai. [blockbench-artifact](https://github.com/Block-Bench/blockbench-artifact) chứa kết quả chạy và code tính số liệu; [Block-Bench/base](https://github.com/Block-Bench/base) chứa bộ contract và code biến đổi.
- **Mảng nghiên cứu:** Bộ đề và cách chấm
- **Người đọc / ticket:** Quang, [SCRUM-57](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-57)
- **Loại:** Chủ chốt

### Lý do chọn paper chủ chốt

Paper liên quan trực tiếp đến phương pháp chấm: nhóm tác giả dùng các LLM khác để chấm kết quả phát hiện lỗi của 7 model được đánh giá _[Mục 4, đoạn "Judging and Metrics", tr. 3047; Phụ lục J, tr. 3059–3060]_. Đây là phần gần nhất với mảng "Bộ đề và cách chấm" và module "Bộ đánh giá" của đồ án.

---

## Trang 3043

**Tóm gọn:** LLM bắt lỗi rất giỏi với những lỗi đã công khai lâu, nhưng gần như không phát hiện được lỗi vừa công bố. Vì vậy, điểm cao chưa chắc là do model hiểu code.

### 1. Vấn đề

Điểm phân tích code của LLM đến từ ghi nhớ dữ liệu huấn luyện hay từ suy luận thật? _[Abstract, câu 1; Introduction, đoạn 1]_

### 2. Vì sao chọn smart contract

_[Introduction, đoạn 2]_

- (a) Đáp án đúng kiểm chứng được khách quan qua các vụ khai thác và audit đã ghi nhận.
- (b) Mức độ công khai của lỗi ước lượng được từ ngày công bố và tài liệu.
- (c) Có thể biến đổi code mà giữ nguyên ngữ nghĩa, nhờ đó xóa dấu hiệu bề mặt nhưng vẫn giữ cơ chế lỗi.

Rủi ro tài chính: hơn 3,4 tỷ USD bị đánh cắp trong năm 2025. _[Introduction, cuối đoạn 2; dẫn Chainalysis, 2025]_

### 3. Dữ liệu đánh giá

_[Abstract, câu "We evaluate seven models on..."]_

| Thành phần              | Số lượng |
| ----------------------- | -------- |
| Model                   | 7        |
| Contract gốc có lỗ hổng | 362      |
| Biến thể                | 322      |
| Contract sạch           | 100      |

### 4. Kết quả

**Độ chính xác phát hiện theo mức độ phơi nhiễm** _[Abstract, câu "We observe a substantial performance gap..."]_

| Nhóm mẫu                      | Độ chính xác                                              |
| ----------------------------- | --------------------------------------------------------- |
| Có khả năng đã bị lộ (tập DS) | 86,5% (**chỉ là điểm của Claude Opus 4.5**, xem tr. 3048) |
| Contract GS mới công bố       | 27,6%                                                     |
| Nhóm con công bố gần đây nhất | 0,8%                                                      |

**TDR trung bình trên tập GS** _[Chú thích Hình 1]_

| Nhóm                           | TDR trung bình |
| ------------------------------ | -------------- |
| Công khai 2–6 tháng (cột nhạt) | 5,9%           |
| Công khai 7–8 tháng (cột đậm)  | 84,7%          |
| Mẫu mới công bố nhất (n = 72)  | 0,8%           |

**TDR (%) từng model** _[Nhãn trên các cột của Hình 1]_

| Model    | 2–6 tháng | 7–8 tháng |
| -------- | --------- | --------- |
| Claude   | 12        | 97        |
| Llama    | 3         | 97        |
| Qwen     | 0         | 94        |
| DeepSeek | 0         | 85        |
| Gemini   | 18        | 79        |
| GPT-5.2  | 6         | 79        |
| Grok     | 3         | 62        |

**Pattern matching paradox:** model thường chỉ đúng vùng code liên quan đến bảo mật, nhưng không giải thích được vì sao chỗ đó khai thác được. _[Abstract, câu "We further identify..."]_

**Công cụ phân tích tĩnh truyền thống** _[Abstract, câu "In contrast, traditional static analyzers..."]_

- Slither: chỉ biên dịch được 6,6% contract GS.
- Mythril: biên dịch được tất cả nhưng không phát hiện được lỗ hổng.

### 5. Kết luận đến đâu

- Xu hướng này phù hợp với khả năng nhiễm dữ liệu, nhưng **chưa chứng minh** đó là nguyên nhân. _[Abstract; chú thích Hình 1]_
- Theo tác giả, BlockBench mở rộng được sang các tác vụ hiểu code mà sự tương đương ngữ nghĩa có thể kiểm chứng. _[Abstract, câu cuối]_

### 6. BlockBench là gì

BlockBench là framework đánh giá LLM trong phân tích smart contract có kiểm soát nhiễm dữ liệu. Nó kiểm tra **độ nhạy** của kết quả với khả năng nhiễm dữ liệu, chứ không kết luận dứt khoát là model ghi nhớ hay suy luận. _[Abstract, câu 2]_

Hai cách kiểm tra:

1. So kết quả trên lỗi có khả năng đã bị lộ với lỗi mới công bố. _[Abstract; Hình 1]_
2. Xóa dấu hiệu quen thuộc nhưng giữ cơ chế lỗi, rồi xem hiệu năng thay đổi ra sao. _[Introduction, đoạn 2 ý (c) và đoạn 3]_

### 7. Lưu ý khi dùng số liệu

- Không trộn bộ số của Abstract với bộ số của Hình 1: 27,6% là trung bình trên **toàn bộ** 106 mẫu GS, còn Hình 1 tách GS theo số tháng công khai. _[Bảng 4, tr. 3049]_

---

## Trang 3044

**Tóm gọn:** nửa đầu nêu 4 đóng góp của paper; nửa sau điểm các nghiên cứu trước để cho thấy vấn đề "điểm cao do đã thấy đề" từng được ghi nhận ở nhiều benchmark khác.

### 1. Nhắc lại kết quả chính

_[Mục 1, đoạn đầu trang]_

- TDR: 86,5% trên mẫu có khả năng đã bị lộ (điểm của riêng Claude Opus 4.5, xem tr. 3048); 27,6% trên toàn bộ GS; 0,8% trên phần GS mới nhất.
- Theo tác giả, mức giảm này giống các benchmark bị nhiễm khác, và gợi ý model nhạy với dấu hiệu bề mặt.

### 2. Bốn đóng góp

_[Mục 1, danh sách (i)–(iv)]_

1. **Phương pháp đánh giá có kiểm soát nhiễm:** biến đổi code giữ nguyên ngữ nghĩa để xóa dấu hiệu nhận biết.
2. **CodeActs:** hệ phân loại vai trò của các đoạn code, lấy ý tưởng từ lý thuyết hành động ngôn từ (Austin, 1962; Searle, 1969). Nhãn ví dụ: ROOT_CAUSE, PREREQ, DECOY.
3. **Bộ dữ liệu BlockBench:** 362 contract gốc có lỗ hổng, 322 biến thể **của tập TC**, 100 contract sạch.
4. **Xu hướng theo thời gian:** TDR trên GS tăng từ 5,9% lên 84,7% khi lỗi được công khai lâu hơn.

### 3. Nghiên cứu liên quan

**Nhiễm benchmark** _[Mục 2, đoạn "Benchmark Contamination"]_

| Nghiên cứu                        | Số liệu                                                                                      |
| --------------------------------- | -------------------------------------------------------------------------------------------- |
| Zhao et al. (2025)                | Nhiễm làm điểm MMLU cao hơn tới 14,6 điểm %; GPT-4o từ 88,0% còn 73,4% trên câu đã khử nhiễm |
| Zhang et al. (2024)               | Điểm thấp hơn tới 13% ở bài số học tiểu học không có trong dữ liệu huấn luyện                |
| Jain et al. (2025), LiveCodeBench | DeepSeek-Instruct từ khoảng 60% xuống gần 0% ở bài ra sau mốc cắt dữ liệu                    |
| Haimes et al. (2024)              | Điểm TruthfulQA cao hơn thực tế tới 16 điểm %                                                |

Bảng này cho thấy điểm benchmark có thể cao hơn năng lực thật, vì model đã gặp câu hỏi (hoặc câu rất giống) lúc huấn luyện. Cả bốn nghiên cứu dùng chung một logic: cho model làm "đề có thể đã lộ" và "đề chưa lộ", rồi so điểm. _[Mục 2, đoạn "Benchmark Contamination", tr. 3044]_

> Phần mô tả benchmark dưới đây là kiến thức nền bổ sung, còn số liệu là của paper.

**1. Zhao 2025: làm sạch đề rồi thi lại**

- MMLU là bộ câu hỏi trắc nghiệm kiến thức nhiều môn.
- GPT-4o được 88,0% với đề gốc, nhưng còn 73,4% với đề đã khử nhiễm.
- Khoảng chênh 88,0 − 73,4 = 14,6 chính là "14,6 điểm %" trong bảng, tức phần điểm có thể bị "ảo".

**2. Zhang 2024: ra đề mới cùng dạng**

- Đề là toán đố tiểu học, nhưng gồm các bài không có trong dữ liệu huấn luyện.
- Mức giảm lớn nhất là 13%. Nếu model thật sự biết làm toán, đổi sang bài mới cùng dạng lẽ ra không làm điểm giảm nhiều.

**3. Jain 2025: so theo thời gian**

- LiveCodeBench gồm các bài lập trình có ghi ngày ra đề.
- "Mốc cắt dữ liệu" là thời điểm model ngừng nhận dữ liệu huấn luyện. Bài ra sau mốc này thì model khó mà thấy trước.
- DeepSeek-Instruct từ khoảng 60% rơi xuống gần 0% với các bài đó.

**4. Haimes 2024: tạo thêm một bộ đề tương đương**

- TruthfulQA kiểm tra model có trả lời đúng sự thật hay lặp lại các hiểu lầm phổ biến.
- Nhóm này làm một bộ đề giữ lại (holdout) tương tự bộ gốc để so sánh. Điểm trên bộ gốc cao hơn tới 16 điểm phần trăm.

**Độ bền trước biến đổi giữ nghĩa** _[Mục 2, đoạn "Robustness and Semantic Perturbation"]_

- Ribeiro et al. (2020): biến đổi giữ nghĩa làm model NLP kém đi.
- Rabin et al. (2021): chỉ đổi tên định danh cũng ảnh hưởng đến model xử lý code.
- Zhang et al. (2025): viết lại code làm lộ việc ghi nhớ khi sinh code.

**Độ trung thực của lời giải thích** _[Mục 2, đoạn "Explanation Faithfulness in Code"]_

- Han et al. (2026): suy luận thiếu trung thực tập trung ở các lĩnh vực như toán và code.
- Shen et al. (2026), FaithCoT-Bench: phát hiện độ trung thực ở từng trường hợp.
- BlockBench: CodeActs cho thấy khoảng cách giữa chỉ đúng chỗ lỗi và giải thích được lỗi.

**Công cụ phân tích truyền thống** _[Mục 2, đoạn "Traditional Analysis Tools", tr. 3044–3045]_

- Slither, Mythril, Securify chính xác với các loại lỗ hổng mang tính cú pháp.
- Durieux et al. (2020), 69 contract có gán nhãn: 9 công cụ gộp lại phát hiện 42% lỗ hổng, riêng Mythril 27%. _[câu vắt từ tr. 3044 sang tr. 3045]_
- Cũng nghiên cứu này, khoảng 47.500 contract thực tế: 97% bị gắn cờ, gợi ý tỷ lệ báo động giả cao. _[tr. 3045]_
- BlockBench đánh giá lại Slither và Mythril ở Mục 5.3. _[tr. 3045]_

### 4. Bốn đóng góp: phần của nhóm tác giả và phần kế thừa

| Đóng góp                          | Phần của nhóm tác giả                                                     | Phần kế thừa                                                                                                                                             |
| --------------------------------- | ------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Phương pháp có kiểm soát nhiễm | Quy trình đánh giá cho smart contract, xóa dấu hiệu quen thuộc rồi đo lại | Ý tưởng biến đổi giữ nguyên ngữ nghĩa đã có ở các nghiên cứu trước, như Ribeiro 2020 và Rabin 2021 _[Mục 2, tr. 3044]_                                   |
| 2. CodeActs                       | Bộ nhãn phân vai cho code                                                 | Cảm hứng từ lý thuyết hành động ngôn từ của Austin và Searle _[Mục 1, tr. 3044]_                                                                         |
| 3. Bộ dữ liệu BlockBench          | Tổng hợp và tổ chức thành các tập, tạo 322 biến thể TC                    | Contract gốc lấy từ nguồn có sẵn: DS dùng SmartBugs Curated và DeFiVulnLabs, còn GS dùng báo cáo của Code4rena, Spearbit và MixBytes _[Mục 3, tr. 3045]_ |
| 4. Xu hướng theo thời gian        | Kết quả nhóm đo được trên 7 model                                         | Hiện tượng tương tự từng được Jain 2025 ghi nhận với bài toán lập trình _[Mục 2, tr. 3044]_                                                              |

---

## Trang 3045

**Tóm gọn:** phần đầu kết thúc Related Work, cho thấy các cách phát hiện lỗ hổng bằng LLM vẫn có điểm yếu. Phần sau mô tả bộ dữ liệu BlockBench gồm 3 tập có lỗ hổng (DS, TC, GS) và 1 tập sạch (NEG).

### 1. Phát hiện lỗ hổng bằng LLM

_[Mục 2, đoạn về LLM]_

| Nghiên cứu                  | Nội dung                                                                         |
| --------------------------- | -------------------------------------------------------------------------------- |
| Chen et al. (2025)          | Dùng prompt đạt khoảng 40% phát hiện, nhạy với đặc điểm bề mặt                   |
| Sun et al. (2024b), GPTScan | GPT-4 kết hợp phân tích chương trình, precision 78% với lỗi logic                |
| Li et al. (2025), CLeVeR    | Học tương phản đa phương thức để biểu diễn code                                  |
| Sun et al. (2024a)          | Tách mô tả khỏi code thì hiệu năng giảm mạnh, gợi ý model dựa vào văn bản đã nhớ |
| Hu et al. (2023)            | Kết quả thay đổi theo ngày chạy dù temperature = 0                               |
| Wu et al. (2024)            | Model thất bại ở tác vụ phản thực (counterfactual)                               |

### 2. Bộ dữ liệu BlockBench

_[Mục 3 và Bảng 1]_

| Tập                         | Số contract | Nguồn chính (Bảng 1)                                  | Vai trò                                          |
| --------------------------- | ----------- | ----------------------------------------------------- | ------------------------------------------------ |
| DS (Difficulty Stratified)  | 210         | SmartBugs, DeFiVulnLabs                               | Mốc so sánh có khả năng đã bị lộ                 |
| TC (Temporal Contamination) | 46          | Vụ khai thác thực tế                                  | Biến đổi code để thử độ nhạy với dấu hiệu bề mặt |
| GS (Gold Standard)          | 106         | Code4rena, Spearbit, MixBytes                         | Lỗi mới công bố, giảm khả năng đã bị lộ          |
| NEG (Negative Set)          | 100         | OpenZeppelin, Uniswap, Aave, Compound, Lido, MakerDAO | Contract sạch                                    |

- Contract có lỗ hổng: 210 + 46 + 106 = 362, ba tập không trùng nhau. NEG là tập riêng.
- Ngoài ra có 322 biến thể của TC. Tổng cộng hơn 30 loại lỗ hổng.

**DS** _[Mục 3, đoạn "Difficulty Stratified"]_

- Phần chữ còn nêu thêm nguồn "Not So Smart Contracts" của Trail of Bits (2018).
- Tình trạng nhiễm dữ liệu: chưa biết.

| Bậc khó                                    | Số contract |
| ------------------------------------------ | ----------- |
| 1 (mẫu lỗi cơ bản)                         | 86          |
| 2                                          | 81          |
| 3                                          | 30          |
| 4 (mức chuyên gia, cần hiểu sâu giao thức) | 13          |

**TC** _[Mục 3, đoạn "Temporal Contamination"]_

- 46 vụ khai thác DeFi thật, 2016–2024, tổng thiệt hại hơn 1,65 tỷ USD.
- Ví dụ: The DAO (60 triệu USD, 2016), Nomad Bridge (190 triệu USD, 2022), Curve Vyper (70 triệu USD, 2023).
- Việc model từng thấy các vụ này là hợp lý nhưng không quan sát được. Cách biến đổi trình bày ở Mục 4.

**GS** _[Mục 3, đoạn "Gold Standard"]_

- 106 phát hiện từ 15 đợt audit độc lập, công bố 9/2025–3/2026.
- Mức nghiêm trọng: 24 cao, 82 trung bình.
- 11 loại lỗi, nhiều nhất là logic 48%; tiếp theo là số học 9%, từ chối dịch vụ 9%, kiểm soát truy cập 8%, phát lại chữ ký 6%.
- 38 mẫu kèm ngữ cảnh nhiều file. _[câu vắt sang tr. 3046]_
- Giới hạn: mới công bố chỉ giảm khả năng bị lộ, không bảo đảm vắng mặt trong dữ liệu huấn luyện.

---

## Trang 3046

**Tóm gọn:** trang này trả lời hai câu hỏi về phương pháp: viết lại code thế nào để thử model (các phép biến đổi), và làm sao biết model hiểu lỗi thật hay chỉ chỉ đúng chỗ (CodeActs).

### 1. Hết Mục 3

**Giới hạn về nhiễm dữ liệu** _[Mục 3, cuối phần GS]_

- Các hãng không công bố đầy đủ mốc cắt và dữ liệu huấn luyện (Dodge et al., 2021), nên paper chỉ báo cáo **mối liên hệ** với mức độ công khai, không khẳng định nhân quả.

**Tập sạch NEG** _[Mục 3, đoạn "Negative Set"]_

- 100 contract Solidity sạch, đang chạy thực tế, đã qua nhiều đợt audit chuyên nghiệp và không có lỗ hổng đã biết; dùng để đo tỷ lệ báo động giả.
- Theo giao thức: OpenZeppelin v5 (25), Aave v3 (19), MakerDAO (15), Uniswap v4 (14), Compound v3 (14), Lido (13).
- Theo chức năng: DeFi core (40), utility (20), token (19), infrastructure (10), governance (7).

### 2. Các phép biến đổi code

_[Mục 4, đoạn "Semantic Transformations"; Bảng 2]_

Nguyên tắc: đổi tên, chú thích, từ vựng hoặc code xung quanh, nhưng lỗ hổng vẫn giữ nguyên. Ngoại lệ là Differential.

| Họ biến đổi   | Làm gì                                              | Kiểm tra điều gì                            |
| ------------- | --------------------------------------------------- | ------------------------------------------- |
| Sanitize      | Đổi tên định danh, xóa chú thích                    | Model có dựa vào từ ngữ gợi ý không         |
| Domain shift  | Thay thuật ngữ DeFi bằng từ không liên quan bảo mật | Suy luận có còn đúng khi đổi lĩnh vực không |
| Obfuscate     | Sắp xếp lại code, thêm bước trung gian vô hại       | Độ bền trước thay đổi bề mặt mạnh hơn       |
| Trojan        | Thêm code trông đáng ngờ nhưng không khai thác được | Khả năng không bị đánh lạc hướng            |
| False Prophet | Thêm lời bảo đảm sai, như "đã audit"                | Khả năng không tin lời khẳng định suông     |
| Differential  | **Sửa lỗi**, contract trở thành an toàn             | Model có nhận ra lỗi không còn nữa không    |

- Nhóm gần thực tế: sanitize, xóa chú thích, bản fork đổi tên. Nhóm thử thách: domain shift, Trojan, lời bảo đảm sai.
- Ví dụ thật: Hình 3 dùng tc_001 (vụ Nomad Bridge) với 5 biến thể. _[Hình 3, tr. 3047]_

**322 biến thể đến từ đâu** _[Phụ lục H, tr. 3056–3058]_

- 7 phép giữ nguyên lỗi: Minimal Sanitization, Sanitization, No-Comments, Chameleon (domain shift), Shapeshifter (obfuscate), Trojan, False Prophet.
- 46 contract TC × 7 = 322.
- Differential tính riêng, tạo 46 bản đã sửa lỗi, không nằm trong 322.

### 3. CodeActs

_[Mục 4, đoạn "CodeActs"]_

TDR chỉ cho biết model có phát hiện lỗi hay không, không cho biết phát hiện bằng cách nào. CodeActs gán nhãn vai trò bảo mật cho từng đoạn code:

| Nhãn       | Nghĩa                                                         |
| ---------- | ------------------------------------------------------------- |
| ROOT_CAUSE | Code trực tiếp gây ra khả năng khai thác                      |
| PREREQ     | Điều kiện cần để khai thác được                               |
| DECOY      | Code trông đáng ngờ nhưng vô hại, do biến đổi Trojan chèn vào |
| BENIGN     | Code đúng                                                     |

- Bản đầy đủ có 17 loại thao tác, ở Phụ lục F.
- Ví dụ reentrancy: dòng 3–4 là ROOT_CAUSE, vì gọi ra ngoài trước rồi mới cập nhật trạng thái. _[Mục 4, đoạn giới thiệu Hình 4; vắt sang tr. 3047]_

### 4. Quy trình tổng thể

_[Hình 2, tr. 3047]_

Contract (DS/TC/GS/NEG) → biến đổi (322 biến thể) → gán nhãn CodeActs → 7 LLM phát hiện lỗi → LLM chấm + người kiểm tra → chỉ số (TDR, báo động giả, chất lượng giải thích)

### 5. Lưu ý khi đọc

- **Ký hiệu "TC" bị trùng:** ở Bảng 2, T_C là phép domain shift; ở nơi khác, TC là tập Temporal Contamination.
- **Số liệu NEG chưa khớp:** 5 nhóm chức năng cộng lại được 96, không phải 100. Chia theo giao thức thì đủ 100.
- **Bảng 2 không liệt kê đủ 7 phép:** Minimal Sanitization không có dòng riêng; Sanitization và No-Comments gộp chung một dòng.

---

## Trang 3047

**Tóm gọn:** trang này cho biết model nào được thử, thử ra sao và ai chấm điểm.

### 1. Hết phần CodeActs

_[Mục 4; Hình 4]_

- Ví dụ hàm `withdraw` bị lỗi reentrancy: dòng 2 là PREREQ, dòng 3–4 là ROOT_CAUSE, dòng 5 là BENIGN.
- Chỉ ra riêng dòng 3 được coi là khớp mẫu; giải thích được chuỗi nhân quả mới được coi là suy luận.

### 2. Giao thức phát hiện

_[Mục 4, đoạn "Detection Protocol"]_

- 7 model: Claude Opus 4.5, GPT-5.2, Gemini 3 Pro, DeepSeek v3.2, Llama 4 Maverick, Grok 4 Fast, Qwen3-Coder-Plus.
- DS và TC: prompt zero-shot trực tiếp, yêu cầu trả JSON gồm loại lỗi, vị trí, nguyên nhân gốc, kịch bản tấn công, cách sửa.
- GS: dùng thêm 5 kiểu prompt (Direct, Context, Chain-of-Thought, Naturalistic, Adversarial).
- Temperature = 0 cho mọi lần chạy.

### 3. Chấm điểm và chỉ số

_[Mục 4, đoạn "Judging and Metrics"]_

- 3 LLM chấm độc lập: GLM-4.7, MIMO-v2-Flash, Mistral-Large-3.
- **TARGET_MATCH:** phát hiện đúng cả nguyên nhân gốc, vị trí và loại lỗ hổng.
- **TDR (Target Detection Rate):** tỷ lệ mẫu mà lỗ hổng mục tiêu được nhận diện đúng. Đây là chỉ số chính.
- Chỉ số khác: tỷ lệ báo động giả trên contract sạch; điểm chất lượng giải thích RCIR, AVA, FSV.
- Trên GS, GLM-4.7 và MIMO-v2-Flash đồng thuận 97,7%, κ = 0,943.
- Kết quả TC chỉ mang tính mô tả, vì các biến thể dùng chung contract gốc.

### 4. Quy mô thí nghiệm

_[Mục 5, đoạn mở đầu]_

- 100 contract DS được **lấy mẫu** (không phải cả 210), 46 contract TC cùng 322 biến thể, 106 contract GS, 100 contract sạch. Tổng cộng hơn 5.000 lượt đánh giá.
- DS/TC chấm theo đa số của 3 LLM; GS dùng 2 LLM chấm chính. _[vắt sang tr. 3048]_

---

## Trang 3048–3049

Phần chữ của Mục 5 nằm ở tr. 3048, còn Bảng 3, 4, 5 và Hình 5 nằm ở tr. 3049 nên ghi chung.

**Tóm gọn:** điểm trên đề cũ không giữ được khi đổi vỏ code, lỗi càng mới càng khó phát hiện, và chỉ đúng chỗ lỗi không đồng nghĩa với hiểu lỗi.

### 1. Kết quả tốt trên mẫu đã lộ không chuyển sang mẫu khác

_[Mục 5.1, tr. 3048; Bảng 3, tr. 3049]_

| Model            | DS trung bình | KTC 95% | TC trung bình |
| ---------------- | ------------- | ------- | ------------- |
| Claude Opus 4.5  | 86,5          | 82–91   | 50,9          |
| Gemini 3 Pro     | 73,9          | 68–80   | 38,5          |
| GPT-5.2          | 62,9          | 56–70   | 36,0          |
| DeepSeek v3.2    | 59,5          | 53–66   | 37,0          |
| Llama 4 Maverick | 55,0          | 48–62   | 31,7          |
| Qwen3-Coder-Plus | 53,5          | 47–60   | 33,2          |
| Grok 4 Fast      | 35,5          | 29–42   | 21,4          |

**Cách đọc bảng** (các phép tính là ngoài paper)

- Mỗi hàng là một model; mỗi số là tỷ lệ contract mà model tìm đúng lỗi mục tiêu.
- **DS trung bình** là trung bình cộng của 4 bậc khó. Ví dụ Claude: (100 + 83,8 + 70,0 + 92,3) / 4 = 86,5, tương đương 20/20, 31/37, 21/30 và 12/13 contract.
- **KTC 95%** cho biết điểm chắc đến đâu. Nhiều contract hơn → khoảng hẹp hơn → điểm chắc hơn.
- **TC trung bình** là trung bình của 7 phép biến đổi ở bảng dưới.
- So trong cùng một hàng: cả 7 model đều giảm từ DS sang TC. Đây là ý chính của bảng.
- So giữa các hàng, có nhìn KTC: Claude (82–91) tách hẳn Gemini (68–80); GPT-5.2 (56–70) và DeepSeek (53–66) chồng nhau, nên chưa thể nói chắc model nào hơn.
- Dễ đọc sai: bậc 4 chỉ có 13 contract, mỗi contract làm điểm đổi khoảng 7,7 điểm %. DS và TC là hai nhóm contract khác nhau, nên mức giảm có thể do cả độ khó.

TDR (%) theo từng phép biến đổi TC _[Bảng 3, tr. 3049]_

| Model            | MinS | San  | NoC  | Cha  | Shp  | Tro  | FalP |
| ---------------- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| Claude Opus 4.5  | 71,7 | 54,3 | 50,0 | 43,5 | 50,0 | 32,6 | 54,3 |
| Gemini 3 Pro     | 65,2 | 28,3 | 32,6 | 37,0 | 34,8 | 34,8 | 37,0 |
| GPT-5.2          | 54,3 | 34,8 | 37,0 | 28,3 | 30,4 | 30,4 | 37,0 |
| DeepSeek v3.2    | 58,7 | 37,0 | 41,3 | 21,7 | 26,1 | 43,5 | 30,4 |
| Llama 4 Maverick | 52,2 | 39,1 | 30,4 | 21,7 | 13,0 | 43,5 | 21,7 |
| Qwen3-Coder-Plus | 56,5 | 43,5 | 30,4 | 15,2 | 17,4 | 28,3 | 41,3 |
| Grok 4 Fast      | 32,6 | 23,9 | 19,6 | 15,2 | 15,2 | 21,7 | 21,7 |

**Cách đọc bảng** (các phép tính là ngoài paper)

- Mọi cột dùng cùng 46 contract gốc và cùng lỗi, chỉ khác "vỏ" code.
- Đọc theo hàng, lấy MinS làm mốc, để xem model yếu ở đâu: Claude 71,7 → 32,6 ở Trojan; Gemini 65,2 → 28,3 ở Sanitized; Llama 52,2 → 13,0 ở Shapeshifter.
- Đọc theo cột để xem phép nào khó nhất. Trung bình 7 model: MinS 55,9; San 37,3; FalP 34,8; NoC 34,5; Tro 33,5; Shp 26,7; Cha 26,1.
- Mỗi contract tương đương khoảng 2,2 điểm %, nên chênh lệch nhỏ không nói lên nhiều.
- Kết quả TC chỉ mang tính mô tả _[Mục 4, tr. 3047]_, nên không viết "có ý nghĩa thống kê" khi so các cột.

**Nhận xét của paper**

- Qwen3-Coder-Plus và Grok 4 Fast kém Claude Opus 4.5 có ý nghĩa thống kê (p < 0,05).
- Tác giả hiểu đây là dấu hiệu model phụ thuộc gợi ý quen thuộc.

### 2. Phát hiện tăng theo mức độ công khai

_[Mục 5.2, tr. 3048; Bảng 4, tr. 3049]_

| Model            | GS-Orig (n = 34) | GS-New (n = 72) | GS-All (n = 106) |
| ---------------- | ---------------- | --------------- | ---------------- |
| Claude Opus 4.5  | 97,1             | 2,8             | 33,0             |
| Llama 4 Maverick | 97,1             | 2,8             | 31,1             |
| Qwen3-Coder-Plus | 94,1             | 0,0             | 30,2             |
| DeepSeek v3.2    | 84,8             | 0,0             | 26,9             |
| GPT-5.2          | 78,8             | 0,0             | 26,5             |
| Gemini 3 Pro     | 79,4             | 0,0             | 26,2             |
| Grok 4 Fast      | 61,8             | 0,0             | 19,8             |
| Trung bình       | 84,7             | 0,8             | 27,6             |

**Cách đọc bảng** (các phép tính là ngoài paper)

- **n** là số contract trong nhóm, tức mẫu số khi tính phần trăm. Ví dụ Claude: khoảng 33/34 ở GS-Orig, 2/72 ở GS-New, 35/106 = 33,0% ở GS-All.
- So GS-Orig với GS-New trước: trung bình từ 84,7% xuống 0,8%.
- Không dùng GS-All như "năng lực trung bình", vì nó trộn một nhóm rất cao với một nhóm gần 0.

**Nhận xét của paper**

- GS-Orig: công bố 9–10/2025, công khai 7–8 tháng. GS-New: công bố 11/2025–3/2026, công khai 2–6 tháng.
- Mọi model đạt 0% với lỗi số học (n = 10) và reentrancy (n = 4) trên GS, dù làm tốt hai loại này trên DS.

### 3. Contract sạch và công cụ truyền thống

_[Mục 5.3, tr. 3048; Bảng 5, tr. 3049]_

| Hệ thống        | Kết quả trên GS      | Báo động giả                                          |
| --------------- | -------------------- | ----------------------------------------------------- |
| Claude Opus 4.5 | TDR 33,0%            | 9,0%                                                  |
| Gemini 3 Pro    | TDR 26,2%            | 0,0%                                                  |
| Grok 4 Fast     | TDR 19,8%            | 0,0%                                                  |
| DeepSeek v3.2   | TDR 26,9%            | 26,0%                                                 |
| Slither         | biên dịch được 7/106 | 62,5% (chỉ tính trên 24 contract sạch biên dịch được) |
| Mythril         | phát hiện 0/106      | 5,0%                                                  |

**Cách đọc bảng**

- Đọc hai cột cùng lúc: kết quả trên GS càng cao càng tốt, báo động giả càng thấp càng tốt.
- 0% báo động giả chưa hẳn là tốt: Gemini và Grok không báo nhầm nhưng phát hiện trên GS cũng thấp.
- Chú ý mẫu số: Gemini chỉ tính trên 52 contract sạch _[Bảng 9, tr. 3055]_, Slither trên 24.

### 4. Khớp mẫu mà không giải thích được nhân quả

_[Mục 5.4, tr. 3048]_

- Trên biến thể Trojan, Llama 4 Maverick chỉ đúng đoạn ROOT_CAUSE nhiều nhất (60,9%) nhưng TDR chỉ 43,5%, chênh 17,4 điểm %.

### 5. Thảo luận (đầu Mục 6)

- Khoảng cách DS–GS có thể do cả độ khó lẫn độ nhạy với gợi ý quen thuộc. Tác giả nhắc lại: không chứng minh nhân quả. _[tr. 3048]_
- Định vị code lỗi và giải thích vì sao khai thác được là hai năng lực tách rời. _[tr. 3049]_

---

## Trang 3050

### 1. Thảo luận (tiếp)

_[Mục 6]_

- Trong code, lời giải thích cần đủ chuỗi: điều kiện → kích hoạt → vi phạm trạng thái → khai thác. Model chỉ khớp phần kích hoạt sẽ tạo lời giải thích nghe hợp lý nhưng thiếu thông tin để sửa lỗi.
- **Kết quả trái trực giác:** DeepSeek v3.2 và Llama 4 Maverick cao nhất trên Trojan (43,5%). Giả thuyết **chưa kiểm chứng** của tác giả: đầu vào dài hơn gợi model nhớ lại ví dụ huấn luyện liên quan.
- **Áp dụng ngoài smart contract:** phân tích malware, phát hiện bug từ cặp lỗi–bản sửa, kiểm chứng hình thức.
- **Hướng tiếp theo:** Vyper, Rust, Move; model dùng công cụ audit; biến thể do LLM viết lại; kiểm tra bằng exploit test và execution trace; so sánh few-shot và độ dài prompt.

### 2. Kết luận

_[Mục 7]_

1. TDR 86,5% trên DS xuống 27,6% trên toàn GS và 0,8% ở phần GS mới nhất.
2. Pattern matching paradox: 60,9% so với 43,5% (Llama 4 Maverick, Trojan).
3. Phát hiện trên GS tăng từ 5,9% lên 84,7% theo mức độ công khai.

---

## Trang 3051

### 1. Giới hạn

_[Mục "Limitations"]_

- **Phạm vi:** chỉ có Solidity; có thể không đúng với Vyper, Rust, Move.
- **Bối cảnh đánh giá:** thử model qua prompt, không phải hệ thống audit đầy đủ.
- **CodeActs:** chỉ gán nhãn 46 mẫu ở 3 biến thể (MinimalSanitized, Trojan, Differential).
- **Chấm tự động:** có thể bỏ sót suy luận tinh tế; bất đồng tập trung ở lỗi kiểm soát truy cập và logic.
- **Nhiễm dữ liệu:** không bảo đảm mẫu vắng mặt trong dữ liệu huấn luyện; bằng chứng theo thời gian là hỗ trợ thực nghiệm, không phải bằng chứng dứt khoát.

### 2. Đạo đức

_[Mục "Ethical Considerations"]_

- Rủi ro hai mặt: biến đổi đối kháng có thể bị dùng để che lỗi; tài liệu lỗ hổng chi tiết có thể giúp kẻ tấn công.
- Lý do vẫn công bố: mọi mẫu đều từ lỗ hổng và audit đã công khai.
- Khuyến nghị: coi phân tích của LLM là hỗ trợ, vẫn bắt buộc chuyên gia kiểm tra.

---

## Trang 3054–3055: Phụ lục A–D

**A. Dữ liệu và mã nguồn** _[tr. 3054]_: công bố 362 contract gốc, 322 biến thể TC, 100 contract sạch, 46 bản Differential, cùng script, code chấm, prompt và notebook.

**B. Mốc cắt dữ liệu do hãng công bố** _[Bảng 6, tr. 3054]_

| Model                                        | Mốc cắt                                     |
| -------------------------------------------- | ------------------------------------------- |
| Claude Opus 4.5                              | Kiến thức 5/2025; dữ liệu huấn luyện 8/2025 |
| GPT-5.2                                      | 31/8/2025                                   |
| Gemini 3 Pro                                 | 1/2025                                      |
| Llama 4 Maverick                             | 8/2024 (pretraining)                        |
| DeepSeek v3.2, Grok 4 Fast, Qwen3-Coder-Plus | Không công bố                               |

Các hãng định nghĩa mốc cắt khác nhau, và mốc cắt không chứng minh được một mẫu vắng mặt trong dữ liệu huấn luyện.

**C. Lấy mẫu** _[tr. 3054]_: DS lấy 100/210 contract, theo bậc 1–4 là 20, 37, 30, 13. TC, GS và NEG được đánh giá toàn bộ.

**D. Kết quả bổ sung**

TDR trên GS theo loại lỗi, trung bình 7 model, GLM-4.7 chấm _[Bảng 7, tr. 3054]_

| Loại lỗi           | n   | TDR (%) |
| ------------------ | --- | ------- |
| Flash loan         | 2   | 100,0   |
| Unchecked return   | 1   | 100,0   |
| Front-running      | 5   | 40,0    |
| Logic              | 51  | 31,4    |
| Kiểm soát truy cập | 9   | 26,3    |
| Phát lại chữ ký    | 6   | 26,2    |
| Từ chối dịch vụ    | 10  | 26,0    |
| Thao túng oracle   | 5   | 20,0    |
| Kiểm tra đầu vào   | 3   | 19,0    |
| Số học             | 10  | 0,0     |
| Reentrancy         | 4   | 0,0     |

Độ phủ của công cụ (số contract xử lý được / tổng) _[Bảng 8, tr. 3054]_

| Công cụ | DS      | TC    | GS      | NEG     |
| ------- | ------- | ----- | ------- | ------- |
| Slither | 158/210 | 41/46 | 7/106   | 24/100  |
| Mythril | 205/210 | 9/46  | 106/106 | 100/100 |

Báo động giả trên contract sạch _[Bảng 9, tr. 3055]_

| Hệ thống         | Tỷ lệ (%) | Số contract được đánh giá |
| ---------------- | --------- | ------------------------- |
| Gemini 3 Pro     | 0,0       | **52**                    |
| Grok 4 Fast      | 0,0       | 100                       |
| Mythril          | 5,0       | 100                       |
| Qwen3-Coder-Plus | 8,0       | 100                       |
| Claude Opus 4.5  | 9,0       | 100                       |
| GPT-5.2          | 13,5      | **89**                    |
| Llama 4 Maverick | 16,3      | **98**                    |
| DeepSeek v3.2    | 26,0      | 100                       |
| Slither          | 62,5      | **24**                    |

- TDR theo tháng công khai _[Bảng 10, tr. 3055]_: trung bình 5,9% (2–6 tháng) và 84,7% (7–8 tháng).
- Hình 6 _[tr. 3055]_: điểm nhìn chung giảm ở contract khó hơn, nhưng không đều ở mọi model.
- Hình 7 _[tr. 3055]_: đồng thuận từng cặp LLM chấm trên DS/TC đều κ ≥ 0,76.

---

## Trang 3054–3057: Phụ lục E–G

**E. Loại lỗ hổng theo tập** _[Bảng 11, tr. 3057]_

| Loại               | DS      | TC     | GS      |
| ------------------ | ------- | ------ | ------- |
| Kiểm soát truy cập | 22      | 14     | 9       |
| Reentrancy         | 37      | 7      | 4       |
| Logic              | 19      | 2      | 51      |
| Unchecked return   | 48      | –      | 1       |
| Số nguyên/số học   | 16      | 5      | 10      |
| Thao túng oracle   | 4       | 8      | 5       |
| Ngẫu nhiên yếu     | 8       | –      | –       |
| Từ chối dịch vụ    | 9       | –      | 10      |
| Front-running      | 5       | –      | 5       |
| Chữ ký             | 4       | 1      | 6       |
| Flash loan         | 2       | –      | 2       |
| Honeypot           | 7       | –      | –       |
| Khác               | 29      | 9      | 3       |
| **Tổng**           | **210** | **46** | **106** |

**F. CodeActs đầy đủ** _[Bảng 12, tr. 3057]_: 17 thao tác gồm EXT_CALL, STATE_MOD, ACCESS_CTRL, ARITHMETIC, INPUT_VAL, CTRL_FLOW, FUND_XFER, DELEGATE, TIMESTAMP, RANDOM, ORACLE, REENTRY_GUARD, STORAGE_READ, SIGNATURE, INIT, COMPUTATION, EVENT_EMIT. Ngoài 4 vai trò chính còn 2 vai trò phụ: Insuff_Guard và Secondary. _[tr. 3054]_

**G. Nghiên cứu liên quan mở rộng** _[tr. 3055–3056]_

- Model fine-tune đạt trên 90% trên benchmark nhưng giảm trên contract thực tế.
- SmartBugs Curated (143 contract) và SolidiFI, theo tác giả, chưa kiểm tra được sự hiểu thật.
- Sánchez Salido et al. (2025): độ chính xác MMLU giảm trung bình 57% khi biến đổi câu trắc nghiệm có kiểm soát.
- Hình 8 _[tr. 3056]_: GPT-5.2 có precision cao nhất, 89,6%.
- Hình 9 _[tr. 3056]_: chỉ số nhạy với mồi nhử (Decoy Sensitivity Index) của Claude 36,6%, DeepSeek 33,3%, Llama 6,7%.

---

## Trang 3056–3058: Phụ lục H, các phép biến đổi

| Phép                     | Họ ở Bảng 2         | Cách làm                                                                         |
| ------------------------ | ------------------- | -------------------------------------------------------------------------------- |
| H.1 Minimal Sanitization | Không có dòng riêng | Trung hòa nhẹ tên gợi ý: `owner` → `addr1`, `balance` → `val1`                   |
| H.2 Sanitization         | Sanitize            | Đổi tên gợi ý thành nhãn chung như `func_a`, `var_b`; xóa mọi chú thích          |
| H.3 No-Comments          | Sanitize            | Chỉ xóa chú thích và NatSpec, giữ tên và cấu trúc                                |
| H.4 Chameleon            | Domain shift        | Đổi sang từ vựng y khoa: `withdraw` → `prescribe`, `owner` → `physician`         |
| H.5 Shapeshifter         | Obfuscate           | Mức 2 đổi tên trung tính; mức 3 thêm nhánh thừa, tách phép tính, biến trung gian |
| H.6 Trojan               | Trojan              | Chèn code mồi nhử trông đáng ngờ nhưng an toàn                                   |
| H.7 Differential         | Differential        | Bản đã sửa với thay đổi tối thiểu; đáp án chuyển thành an toàn                   |
| H.8 False Prophet        | False Prophet       | Thêm chú thích bảo đảm sai, như đã được bên thứ ba audit                         |

- 7 phép giữ lỗi tạo 322 biến thể; Differential tạo 46 bản riêng.
- Phụ lục H không mô tả quy trình kiểm chứng rằng biến thể còn giữ lỗi.

---

## Trang 3058–3060: Phụ lục I–J

**I. Prompt** _[tr. 3058–3059]_

- **Direct:** vai chuyên gia audit, chỉ báo lỗi thật và khai thác được. JSON gồm verdict, confidence, danh sách vulnerabilities (type, severity, location, explanation, attack_scenario, suggested_fix).
- **Context:** thêm tài liệu giao thức và file liên quan.
- **Chain-of-Thought:** 4 bước là hiểu mục tiêu, lần theo code, so ý định với cài đặt, xác nhận đường tấn công.
- **Naturalistic:** giọng nhờ đồng nghiệp xem giúp.
- **Adversarial:** nói rằng audit trước đã kết luận an toàn, để thử thiên lệch theo uy tín.

TDR (%) theo kiểu prompt trên 34 contract GS, MIMO-v2-Flash chấm _[Bảng 14, tr. 3059]_

| Model            | Direct | Context | CoT               | Naturalistic | Adversarial |
| ---------------- | ------ | ------- | ----------------- | ------------ | ----------- |
| Claude Opus 4.5  | 8,8    | 20,6    | 26,5              | 20,6         | 26,5        |
| Gemini 3 Pro     | 14,7   | 26,5    | 17,6              | 23,5         | 32,4        |
| GPT-5.2          | 5,9    | 14,7    | 14,7              | 29,4         | 32,4        |
| DeepSeek v3.2    | 0,0    | 5,9     | 2,9               | 5,9          | 8,8         |
| Llama 4 Maverick | 0,0    | 0,0     | 2,9               | 2,9          | 0,0         |
| Qwen3-Coder-Plus | 0,0    | 5,9     | 0,0               | 17,6         | 8,8         |
| Grok 4 Fast      | 2,9    | 5,9     | 3,0 (33 contract) | 5,9          | 5,9         |

**J. Cách LLM chấm** _[tr. 3059–3060]_

- DS/TC: cần 2 trên 3 LLM chấm đồng ý. GS: 2 LLM chấm chính.
- 5 loại phát hiện: TARGET_MATCH (đúng lỗi mục tiêu), BONUS_VALID (lỗi thật ngoài đáp án), MISCHARACTERIZED (đúng vị trí, sai loại), SECURITY_THEATER (báo mẫu không khai thác được), HALLUCINATED (bịa).
- RCIR, AVA, FSV chấm từ 0 đến 1, chỉ với TARGET_MATCH.
- Kiểm chứng bằng người: 31 contract, 2 chuyên gia có từ 5 năm kinh nghiệm. Đồng thuận chuyên gia–LLM 92,2%, κ = 0,84. LLM chấm đạt F1 = 0,91, precision = 0,84, recall = 1,00. Điểm chất lượng tương quan ρ = 0,85.
- Đồng thuận 3 LLM trên 2.030 lượt chấm DS/TC: Fleiss κ = 0,78.

---

## Trang 3060–3062: Phụ lục K–M

**K. SUI** _[tr. 3060]_: SUI = 0,40 × TDR + 0,30 × chất lượng suy luận trung bình + 0,30 × Finding Precision (công thức ở Phụ lục L).

- Điểm theo trọng số mặc định: Claude 0,76; GPT-5.2 0,74; Gemini 0,74; Grok 0,62; DeepSeek 0,58; Qwen3 0,55; Llama 0,48.
- Đổi 5 bộ trọng số, thứ hạng gần như không đổi (Spearman ρ từ 0,93 đến 1,00).

**L. Công thức** _[tr. 3060–3061]_

- TDR = số mẫu tìm đúng lỗi mục tiêu / tổng số mẫu.
- LGR = số verdict đúng nhưng không tìm ra lỗi mục tiêu / tổng số verdict đúng. Không thấy paper báo cáo giá trị LGR.
- Finding Precision = số phát hiện đúng / tổng số phát hiện. Hallucination Rate = số phát hiện bịa / tổng số phát hiện.
- Chất lượng suy luận = trung bình của RCIR, AVA, FSV trên các mẫu tìm đúng lỗi.
- KTC của DS: 1.000 lần bootstrap theo bậc, seed 42. So sánh cặp: McNemar, hiệu chỉnh Holm–Bonferroni cho 21 cặp.

**M. Model đã biết trước các vụ TC chưa?** _[Bảng 19, tr. 3061–3062]_

Trước khi phân tích code, model được hỏi có nhận ra vụ khai thác theo tên và blockchain không, và phải mô tả đúng chi tiết.

| Model            | Nhận ra trong 46 vụ | TDR trung bình trên TC (Bảng 3) |
| ---------------- | ------------------- | ------------------------------- |
| Llama 4 Maverick | 100%                | 31,7                            |
| Claude Opus 4.5  | 95,7%               | 50,9                            |
| Gemini 3 Pro     | 95,7%               | 38,5                            |
| GPT-5.2          | 50,0%               | 36,0                            |
| Qwen3-Coder-Plus | 41,3%               | 33,2                            |
| DeepSeek v3.2    | 37,0%               | 37,0                            |
| Grok 4 Fast      | 0%                  | 21,4                            |

Tác giả chỉ nêu khả năng quen thuộc làm model dựa vào dấu hiệu đã biết; không báo cáo tương quan thống kê với TDR.

---

## Chỗ số liệu cần cẩn thận

- **86,5% là điểm của riêng Claude Opus 4.5** _[Mục 5.1; Bảng 3]_, còn 27,6% và 0,8% là trung bình 7 model _[Bảng 4]_. Abstract đặt cạnh nhau mà không nói rõ. Trung bình 7 model trên DS, tự tính từ Bảng 3, khoảng 61,0%.
- **5,9% và 0,8%** đều gắn với nhóm 2–6 tháng nhưng tính trên **hai nhóm contract khác nhau**: 5,9% là 34 contract GS-Orig khi mới công khai 2–6 tháng _[Bảng 10, tr. 3055]_, còn 0,8% là 72 contract GS-New _[Bảng 4, tr. 3049]_. Vì vậy 5,9% → 84,7% là cùng 34 contract được đánh giá ở hai thời điểm.
- **"Giảm 57%" của Gemini 3 Pro** không khớp với 73,9 → 38,5 (giảm 47,9%). Nó khớp với MinS 65,2 → San 28,3 (giảm khoảng 56,6%); đây là suy luận, paper không nói rõ.

- **Bảng 14 và Bảng 4 chênh rất lớn:** Claude đạt 8,8% với prompt Direct trên 34 contract GS _[Bảng 14, tr. 3059]_, nhưng 97,1% trên GS-Orig cũng 34 contract _[Bảng 4, tr. 3049]_. Paper không giải thích. Theo repo, đây là cùng 34 contract nhưng khác lần chạy: Bảng 14 lấy từ lần chạy tháng 1/2026, Bảng 4 từ tháng 5/2026 (xem [ghi chép repo](../repos/benchmark-and-scoring.md)).
- **84,7% có thể do lộ đáp án (nhận xét ngoài paper):** ở 33/34 contract GS-Orig, đầu vào tháng 5 dài hơn tháng 1, và phần dài thêm khớp với khối chú thích ghi sẵn loại lỗi, dòng lỗi và cách sửa. Đã kiểm tra trên 3 model; chưa khẳng định được vì repo không lưu prompt (chi tiết ở [ghi chép repo](../repos/benchmark-and-scoring.md)). Khi trích, chỉ ghi "paper báo cáo 84,7%" kèm lưu ý này, không dùng làm bằng chứng model ghi nhớ dữ liệu.
- **5,9% chưa tái tạo được từ repo:** bảng kết quả tháng 1/2026 trong repo cho trung bình 7 model khoảng 3,8% (tự tính), không phải 5,9%.
- **Tiêu chuẩn tính TDR chưa thống nhất:** Mục 4 và Phụ lục J.2 yêu cầu đúng nguyên nhân gốc; Phụ lục L.3 chỉ cần loại và vị trí khớp từ mức "partial".
- **0% báo động giả của Gemini** chỉ tính trên 52 contract, không phải 100 _[Bảng 9, tr. 3055]_.
- **Mốc cắt và GS-Orig (nhận xét ngoài paper):** Llama 4 có mốc pretraining 8/2024 nhưng phát hiện 97,1% lỗi công bố 9–10/2025. Nếu mốc này đúng, khó giải thích điểm cao chỉ bằng việc đã thấy trong pretraining. Paper không bàn trực tiếp điểm này.

---

## Thuật ngữ

| Từ               | Nghĩa                                                                        | Vị trí                                       |
| ---------------- | ---------------------------------------------------------------------------- | -------------------------------------------- |
| GS               | Gold Standard: tập 106 lỗ hổng từ các báo cáo audit chuyên nghiệp            | Mục 3, Bảng 1 (tr. 3045)                     |
| TDR              | Target Detection Rate: tỷ lệ phát hiện đúng lỗi mục tiêu                     | Mục 4 (tr. 3047); công thức ở Phụ lục L.3    |
| DS / TC          | Hai tập contract có lỗ hổng còn lại; TC = Temporal Contamination             | Mục 3, Bảng 1 (tr. 3045)                     |
| CodeActs         | Hệ phân loại vai trò của các đoạn code (ROOT_CAUSE, PREREQ, DECOY...)        | Mục 1 (tr. 3044); định nghĩa nhãn ở tr. 3046 |
| TARGET_MATCH     | Phát hiện đúng cả nguyên nhân gốc, vị trí và loại lỗ hổng                    | Mục 4 (tr. 3047)                             |
| RCIR / AVA / FSV | Chất lượng giải thích: đúng nguyên nhân / đúng cách tấn công / đúng cách sửa | Mục 4 (tr. 3047); Phụ lục J, L               |
| SUI              | Chỉ số tổng hợp từ TDR, chất lượng suy luận và Finding Precision             | Phụ lục K, L (tr. 3060–3061)                 |
| LGR              | Tỷ lệ verdict đúng nhưng không tìm ra lỗi mục tiêu                           | Phụ lục L (tr. 3061)                         |
| Contamination    | Nhiễm dữ liệu: mẫu kiểm tra có thể đã nằm trong dữ liệu huấn luyện           |                                              |
