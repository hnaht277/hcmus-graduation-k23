# Repo đánh giá công cụ và AI kiểm định smart contract

## 1. Thông tin mảng

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Mảng / phạm vi:** Chưa chốt với nhóm. Tên tạm là "Đánh giá công cụ và AI kiểm định smart contract", gồm cách chạy, lưu và chấm kết quả của AI hoặc công cụ phân tích. Tên mảng và tên file sẽ đổi theo mảng được đăng ký ở SCRUM-59.
- **Người khảo sát / ticket:** Khang, [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59).
- **Cách khảo sát:** Đọc tài liệu và code tại đúng commit ghi bên dưới. Chưa cài đặt hay chạy thử repo nào.

## 2. evmbench

### Thông tin nguồn

- **GitHub URL:** <https://github.com/paradigmxyz/evmbench>
- **Số sao:** 475.
- **Commit gần nhất:** 18/09/2026, [`fe75a2d`](https://github.com/paradigmxyz/evmbench/commit/fe75a2d68df89a30f12218e419fc33dc7b5a92e5), branch `main`.
- **Ngày kiểm tra:** 2026-12-25.
- **Phiên bản tham chiếu:** Giao diện và backend tại `fe75a2d`. Code chấm điểm nằm ở submodule [`openai/frontier-evals`](https://github.com/openai/frontier-evals/tree/8ea5c659b5232d3c520c5ca2a018fe65dc5e1988/project/evmbench), commit `8ea5c65`.
- **Lý do chọn:** Đây là repo gần đồ án nhất về hệ thống: người dùng đưa contract vào, chọn model, AI tìm lỗi, kết quả hiện trên web. Repo còn được bảo trì nhưng cập nhật thưa: từ 01/06/2026 đến ngày kiểm tra có 2 commit.

### Repo làm gì

EVMbench là benchmark của OpenAI, Paradigm và OtterSec, đo khả năng của AI agent với lỗi smart contract. Bộ đề có 117 lỗi từ 40 đợt audit, phần lớn lấy từ Code4rena ([paper, mục 3.1](https://arxiv.org/html/2603.04915v1)). Benchmark có ba chế độ:

| Chế độ | AI phải làm gì | Số lỗi dùng để chấm |
| --- | --- | --- |
| Detect | Viết báo cáo các lỗi tìm được | 117 |
| Patch | Sửa code để hết lỗi | 44 |
| Exploit | Tạo giao dịch tấn công chạy được | 23 |

Hai phần cần phân biệt:

- **Web app trong `paradigmxyz/evmbench`** chỉ làm chế độ Detect. Đầu vào là file zip chứa contract, API key và model. Đầu ra là danh sách lỗi. Web app không có đáp án nên không chấm điểm.
- **Code đánh giá trong `frontier-evals`** chạy agent trên bộ đề có đáp án và tính điểm.

### Cách hoạt động

**Web app:**

1. Frontend Next.js gửi file zip, model và API key đến backend FastAPI.
2. Backend kiểm tra file zip (đường dẫn, symlink, dung lượng, có file `.sol`), lưu job vào PostgreSQL rồi đẩy vào hàng đợi RabbitMQ.
3. Mỗi job chạy trong một container Docker riêng, giới hạn 1 GB RAM và 0,3 CPU. Agent Codex chạy tối đa 3 giờ theo mặc định.
4. Agent ghi báo cáo JSON gồm tiêu đề, mức nghiêm trọng, file, dòng đầu, dòng cuối, tác động và cách sửa.
5. Dịch vụ nhận kết quả kiểm tra cấu trúc JSON. JSON sai cấu trúc thì job chuyển sang `failed`.
6. Frontend hiện cây thư mục, danh sách lỗi, code và chi tiết từng lỗi.

**Cách chấm chế độ Detect:** với mỗi lỗi trong đáp án, một model khác làm giám khảo và trả lời báo cáo có nêu đúng lỗi đó không. Giám khảo xét cùng cơ chế lỗi, cùng hàm hoặc luồng code, và cùng cách sửa. Điểm là số lỗi tìm được trên tổng số lỗi trong đáp án, tương đương Recall. Không có kiểm tra số dòng.

**Kết quả tác giả báo cáo:** điểm Detect cao nhất là 45,9%, của Claude Opus 4.6 chạy qua Claude Code (paper, mục 4.1). Khoảng tin cậy được tính trên 3 lượt chạy độc lập (paper, Hình 3).

**Hạn chế tác giả nêu:** chế độ Detect không cộng điểm cho lỗi thật nằm ngoài đáp án, và AI báo nhầm cũng không bị trừ điểm (paper, mục 6).

### Tài liệu và code đã xem

| Nội dung dùng làm căn cứ | File / mục / đường dẫn nguồn | Link tham chiếu |
| --- | --- | --- |
| Kiến trúc và luồng chạy | `README.md`, mục How it works | [README](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/README.md) |
| Kiểm tra file zip | `backend/api/util/zip_validate.py` | [zip_validate.py](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/backend/api/util/zip_validate.py) |
| Giới hạn tài nguyên container | `backend/instancer/backends/docker.py` | [docker.py](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/backend/instancer/backends/docker.py) |
| Prompt và định dạng báo cáo | `backend/worker_runner/detect.md` | [detect.md](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/backend/worker_runner/detect.md) |
| Lệnh chạy agent, giới hạn thời gian | `backend/worker_runner/run_codex_detect.sh` | [run_codex_detect.sh](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/backend/worker_runner/run_codex_detect.sh) |
| Kiểm tra JSON kết quả | `backend/resultsvc/routers/v1.py` | [v1.py](https://github.com/paradigmxyz/evmbench/blob/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/backend/resultsvc/routers/v1.py) |
| Các khung của trang kết quả | `frontend/src/components/panels/` | [panels](https://github.com/paradigmxyz/evmbench/tree/fe75a2d68df89a30f12218e419fc33dc7b5a92e5/frontend/src/components/panels) |
| Cách chấm chế độ Detect | `evmbench/nano/grade/detect.py` trong `frontier-evals` | [detect.py](https://github.com/openai/frontier-evals/blob/8ea5c659b5232d3c520c5ca2a018fe65dc5e1988/project/evmbench/evmbench/nano/grade/detect.py) |
| Bộ đề, kết quả, hạn chế | Paper EVMbench, mục 3.1, 3.2.1, 4, 4.1, 6 | [arXiv 2603.04915v1](https://arxiv.org/html/2603.04915v1) |

### Dùng được gì cho đồ án

- **Kiến trúc cho giai đoạn web:** FastAPI, PostgreSQL, hàng đợi job và mỗi lượt một container trùng với công nghệ gợi ý trong [tổng quan đề tài](../../project-overview.md). MVP chạy CLI nên chưa cần đủ các dịch vụ này.
- **Giao diện xem kết quả:** Bố cục cây thư mục, danh sách lỗi, code và chi tiết lỗi hợp với phần xem chi tiết từng mẫu. Đồ án cần thêm phần so câu trả lời của AI với đáp án và biểu đồ theo mức độ khó.
- **Luật chấm của nhóm chặt hơn ở hai điểm:** nhóm yêu cầu dòng lệch tối đa 2, và tính cả báo nhầm qua Precision. Cách chấm bằng giám khảo AI linh hoạt hơn khi AI diễn đạt khác đáp án, nhưng kết quả phụ thuộc vào model giám khảo.
- **Số lượt chạy:** EVMbench cũng dùng 3 lượt độc lập, giống đợt pilot của nhóm. Khi có nhiều đề hơn, nhóm có thể báo thêm khoảng tin cậy.
- **Điểm khác:** EVMbench lấy đề từ audit thật và không chia mức độ khó. Đồ án giữ cùng lỗi qua nhiều mức để xem AI hiểu lỗi hay nhớ mẫu.
- **Gợi ý cho Mức 2:** Không có gợi ý trực tiếp, vì EVMbench không tạo biến thể của cùng một lỗi.

### Điều chưa xác minh

- Chưa chạy web app và code chấm điểm, nên các bước trên mô tả theo tài liệu và code.
- Chưa xem trang kết quả với dữ liệu thật. Bố cục được mô tả theo code frontend.

## 3. SmartBugs

### Thông tin nguồn

- **GitHub URL:** <https://github.com/smartbugs/smartbugs>
- **Số sao:** 687.
- **Commit gần nhất:** 11/12/2026, [`27d5de6`](https://github.com/smartbugs/smartbugs/commit/27d5de6aea4c2be7489d279b368f74111edf8c91), branch `master`.
- **Ngày kiểm tra:** 2026-12-25.
- **Phiên bản tham chiếu:** Commit `27d5de6`, SmartBugs 2.2.1.
- **Lý do chọn:** Đồ án cần chạy Slither trên nhiều đề và đưa cảnh báo về định dạng chung, đúng việc SmartBugs đang làm. Repo hoạt động đều: từ 01/06/2026 đến ngày kiểm tra có 29 commit.

### Repo làm gì

SmartBugs là bộ chạy chung cho 30 công cụ phân tích smart contract, trong đó có Slither và Mythril. Người dùng chọn công cụ và thư mục contract. SmartBugs chạy từng cặp công cụ và contract trong Docker, rồi xuất kết quả ra JSON, SARIF hoặc CSV.

SmartBugs không tự tìm lỗi. Mình cũng không thấy phần so cảnh báo với đáp án hay tính Recall, Precision trong code và tài liệu đã xem. Phần đó người dùng phải tự làm, ví dụ dựa trên các bộ dữ liệu có nhãn liệt kê trong `doc/datasets.md`.

Không phải công cụ nào trong SmartBugs cũng phân tích theo luật cố định. GPTScan và LLMSmartAudit gọi API của LLM và cần API key.

### Cách hoạt động

1. Mỗi công cụ có một thư mục riêng trong `tools/`. File `config.yaml` khai báo Docker image, lệnh chạy và file output. File `parser.py` đọc output.
2. SmartBugs ghép mỗi contract với mỗi công cụ thành một task và chạy nhiều task song song theo `--processes`.
3. SmartBugs chọn bản `solc` hợp với contract rồi đưa vào container. Container mặc định không có mạng. Công cụ dùng LLM phải khai báo mạng và tên biến chứa API key trong `config.yaml`.
4. Mỗi task lưu riêng metadata (`smartbugs.json`), log (`result.log`) và output gốc (`result.tar`). Task đã có kết quả sẽ được bỏ qua khi chạy lại, trừ khi dùng `--overwrite`.
5. `parser.py` đổi output gốc thành danh sách `findings`. Lệnh `reparse` đọc lại output cũ mà không chạy lại công cụ.
6. Lệnh `results2csv` gom kết quả thành CSV.

**Parser của Slither** lấy `check`, `impact`, `confidence`, mô tả, file, contract, hàm và dòng. Dòng được lấy từ vị trí đầu tiên trong mô tả của cảnh báo. Vị trí này có thể là cả khoảng dòng của hàm, không phải câu lệnh gây lỗi.

### Tài liệu và code đã xem

| Nội dung dùng làm căn cứ | File / mục / đường dẫn nguồn | Link tham chiếu |
| --- | --- | --- |
| Danh sách công cụ, ghi chú công cụ LLM | `README.md`, mục Supported Tools | [README](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/README.md) |
| Lệnh chạy, `reparse`, `results2csv` | `doc/usage.md` | [usage.md](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/doc/usage.md) |
| Chạy task, lưu kết quả, bỏ qua task đã xong | `sb/analysis.py` | [analysis.py](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/sb/analysis.py) |
| Chạy container, chặn mạng, biến môi trường | `sb/docker.py` | [docker.py](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/sb/docker.py) |
| Gọi parser và định dạng kết quả chung | `sb/parsing.py` | [parsing.py](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/sb/parsing.py) |
| Cấu hình và parser của Slither | `tools/slither-0.11.6/` | [slither-0.11.6](https://github.com/smartbugs/smartbugs/tree/27d5de6aea4c2be7489d279b368f74111edf8c91/tools/slither-0.11.6) |
| Cấu hình công cụ dùng LLM | `tools/gptscan/config.yaml` | [config.yaml](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/tools/gptscan/config.yaml) |
| Các bộ dữ liệu liên quan | `doc/datasets.md` | [datasets.md](https://github.com/smartbugs/smartbugs/blob/27d5de6aea4c2be7489d279b368f74111edf8c91/doc/datasets.md) |

### Dùng được gì cho đồ án

- **Mẫu cho lớp adapter:** Mỗi công cụ gồm một file cấu hình và một parser. Nhóm có thể làm tương tự cho Slither và từng hãng AI, để thêm model mới mà không sửa phần chạy chung.
- **Tách chạy và đọc kết quả:** [Quy trình chạy](../../evaluation/execution-protocol.md) của nhóm đã yêu cầu giữ output gốc. Một lệnh kiểu `reparse` giúp sửa parser rồi chấm lại mà không tốn thêm quota API.
- **Chạy tiếp khi bị ngắt:** Bỏ qua lượt đã có kết quả hợp với giới hạn quota của Free Tier.
- **Chặn mạng mặc định:** Nên áp dụng cho container chạy Slither và Foundry.
- **Không dùng nguyên parser Slither:** Quy trình của nhóm không cho mặc định lấy dòng đầu hàm, còn luật chấm chỉ cho lệch 2 dòng. Parser của nhóm phải đọc `elements` và `source_mapping` để tìm đúng câu lệnh, hoặc chuyển sang review thủ công.
- **Điểm khác:** SmartBugs dừng ở bước gom cảnh báo. Đồ án chấm theo đáp án và so AI với Slither theo mức độ khó.
- **Gợi ý cho Mức 2:** Không có gợi ý trực tiếp, vì SmartBugs không tạo đề.

### Điều chưa xác minh

- Chưa chạy SmartBugs với các đề của nhóm.
- Chưa kiểm tra từng công cụ trong 30 công cụ có hỗ trợ Solidity 0.8.24 không. README cảnh báo một số công cụ không còn bảo trì và có thể không hợp với bản Solidity hiện tại.

## 4. Tổng hợp các repo trong mảng

| Tiêu chí | evmbench | SmartBugs | Đồ án |
| --- | --- | --- | --- |
| Đối tượng chạy | AI agent | Công cụ phân tích, có 2 công cụ dùng LLM | AI và Slither |
| Nguồn đề | 117 lỗi từ audit thật | Người dùng tự đưa contract | Đề nhóm tự soạn theo mức độ khó |
| Cách chấm | Giám khảo AI, tính Recall | Không chấm | So loại lỗi, hàm, dòng; tính Recall và Precision |
| Chia mức độ khó | Không | Không | Có, 4 mức |
| Giao diện | Web | Dòng lệnh | MVP dòng lệnh, sau đó là web |

Hai repo bổ sung cho nhau. SmartBugs hợp để tham khảo phần chạy và lưu kết quả trong MVP. evmbench hợp để tham khảo phần web và chế độ agent ở giai đoạn sau. Phần chia mức độ khó và so sánh cùng một lỗi qua các mức là phần đồ án phải tự làm.
