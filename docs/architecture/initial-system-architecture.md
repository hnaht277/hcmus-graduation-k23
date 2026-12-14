# Kiến trúc hệ thống sơ khởi

Phiên bản: v0.1 dự thảo, chờ nhóm và giảng viên review.
Ticket: [SCRUM-36 — Draft System Architecture and Data Model](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36).

## 1. Mục tiêu và tài liệu liên quan

Hệ thống hỗ trợ nghiên cứu khả năng AI kiểm định bảo mật smart contract theo thang độ khó: AI có hiểu lỗi hay chỉ nhận ra mẫu quen thuộc? Kiến trúc sơ khởi cần nối được quy trình **nhập đề → kiểm chứng → chạy AI và Slither → chấm và review → xem kết quả**, đồng thời giữ đầu vào đánh giá công bằng và có đủ bằng chứng để kiểm tra lại.

Tài liệu này là điểm đọc tổng hợp cho kiến trúc MVP. Các sơ đồ và quy tắc chi tiết được duy trì tại nguồn bên dưới để tránh có nhiều bản khác nhau của cùng một thiết kế.

| Tài liệu | Vai trò trong bộ kiến trúc |
| --- | --- |
| [Tổng quan đề tài](../project-overview.md), [biên bản 22/11](../../meeting/22-11-2026/Meeting_22_11_2026.md), [phân công](../../meeting/22-11-2026/phan_cong.md), [góp ý của giảng viên](../Q&A.md) | Mục tiêu nghiên cứu, năm module, định hướng và ràng buộc của nhóm/thầy. |
| [Đặc tả MVP — SCRUM-35](mvp-specification.md) | Phạm vi, actor, UC-01–07, input/output và ranh giới dữ liệu. |
| [Component diagram](component-diagram.md#2-sơ-đồ) | Sáu thành phần và quan hệ gọi/trao đổi dữ liệu. |
| [ERD conceptual](../erd-usecase/ERD-diagram.md) | Entity, thuộc tính và quan hệ dữ liệu. |
| [Activity diagram](../evaluation/scoring-workflow.md#1-sơ-đồ-hoạt-động-activity-diagram), [Sequence diagram](../evaluation/scoring-workflow.md#2-sơ-đồ-tuần-tự-sequence-diagram) | Luồng đánh giá và nhánh xử lý ngoại lệ. |
| [Quy ước kho đề](../benchmark-conventions/naming-and-folder-structure.md), [quy ước đáp án và severity](../benchmark-conventions/answer-schema-and-severity-matrix.md), [JSON Schema](../benchmark-conventions/schema/answer_key.schema.json) | Quy ước v1 mà mô hình dữ liệu phải tuân theo. |
| [Quy trình chạy](../evaluation/execution-protocol.md), [prompt](../evaluation/evaluation-prompt.md), [metadata](../evaluation/run-metadata-template.json), [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md) | Cách tạo input, gọi model và lưu bằng chứng thực tế. |
| [Luật chấm](../evaluation/scoring-rules.md), [mã chấm](../evaluation/scoring-codes.md), [CSV mẫu](../evaluation/examples/sample-scoring.csv) | Chuẩn hóa cảnh báo, đối chiếu đáp án, review và tổng hợp. |

Tài liệu kế thừa yêu cầu hiện tại, không ghi nhận thêm phê duyệt. Tên và cách chia component là đề xuất thiết kế; các nội dung còn mang nhãn dự thảo ở tài liệu nguồn tiếp tục chờ review. Đây chưa phải bằng chứng runner hay hệ thống đã được triển khai, kiểm thử hoặc nghiệm thu.

## 2. Phạm vi và người sử dụng

| Module của đề tài | Trong MVP | Sau MVP |
| --- | --- | --- |
| Kho mẫu lỗi | Đọc package trên Git, kiểm tra cấu trúc/schema, tra cứu bằng CLI. | Giao diện web duyệt đề. |
| Bộ cấy lỗi | Đề do thành viên soạn và đưa lên Git theo quy ước. | Công cụ cấy lỗi theo mẫu viết tay. |
| Bộ kiểm chứng | Foundry trong Docker, lưu bằng chứng theo phiên bản đề. | Hỗ trợ đề mức 4 có project nhiều file. |
| Bộ đánh giá | Một model cấu hình sẵn, single prompt, 3–5 lượt/đề; pilot 3 lượt. Slither chạy trên cùng code, một lượt/đề theo đề xuất hiện tại. | Chọn nhiều model, nhập API key/ngân sách trên giao diện, chế độ agent và xử lý nền theo hướng mở rộng. |
| Dashboard và báo cáo | Xem chi tiết qua CLI/file, tổng hợp và xuất CSV. | Web, biểu đồ, tô sáng code và PDF. |

MVP dùng đề một file `task.sol` ở mức 1–3. Code kèm mô tả chức năng là đầu vào nghiệp vụ; model và cấu hình nằm trong thiết lập hệ thống, API key lấy từ biến môi trường. Cấu hình pilot cụ thể theo quy trình SCRUM-19, không chép lại ở đây để tránh lệch giữa hai tài liệu.

Người ra đề/quản lý kho đề nhập, kiểm chứng và cùng nghiên cứu viên review. Nghiên cứu viên chạy đánh giá và xem báo cáo; đội audit tra cứu đề và kết quả. Người học nằm ngoài MVP. Nhóm dùng nội bộ, chưa thiết kế đăng nhập hay phân quyền người dùng.

## 3. Kiến trúc thành phần và môi trường chạy

[Sơ đồ component và bảng input/output](component-diagram.md) mô tả sáu module logic:

| Mã | Component | Trách nhiệm trong kiến trúc |
| --- | --- | --- |
| S01 | CLI | Nhận lệnh, chuyển yêu cầu tới module và hiển thị kết quả/lỗi. |
| S02 | Kho đề | Kiểm tra, đọc, lọc đề; cấp riêng dữ liệu code/mô tả và đáp án cho đúng nơi sử dụng. |
| S03 | Bộ kiểm chứng | Gọi Foundry/Docker, ghi kết quả từng test, commit, môi trường và log. |
| S04 | Bộ chạy đánh giá | Nhận xác nhận thủ công điều kiện chạy, đóng gói input, gọi AI/Slither, xử lý số lượt, retry/quota và lưu bằng chứng. |
| S05 | Bộ chấm và review | Đọc output, chuẩn hóa cảnh báo, chấm và ghi kết luận của người review; hỗ trợ chấm lại. |
| S06 | Báo cáo | Đọc dữ liệu đã lưu, tính chỉ số và xuất terminal/CSV. |

Đề xuất hiện tại tổ chức các module bằng hàm/lớp trong chương trình CLI; không yêu cầu sáu tiến trình hay sáu dịch vụ. Các hàm đọc/ghi file dùng chung hỗ trợ S03–S06. Máy chạy cần truy cập repo, Docker và API của provider; Foundry/Slither chạy trong Docker, còn model là dịch vụ ngoài.

React, FastAPI, PostgreSQL và hàng đợi job là gợi ý cho hệ thống về sau trong tổng quan, chưa phải hạ tầng bắt buộc của MVP. Bước này chưa chốt lệnh CLI, tên package mã nguồn, cơ chế triển khai web hay schema database.

## 4. Mô hình dữ liệu

[ERD hiện tại](../erd-usecase/ERD-diagram.md) ở mức conceptual. Một entity không bắt buộc tương ứng một bảng database hoặc một file trong MVP.

| Nhóm | Entity và quan hệ chính | Component sử dụng |
| --- | --- | --- |
| Đề và đáp án | `Task` có một hoặc nhiều `TaskFile` và `Vulnerability`; lỗi phân loại bằng `VulnType`. Quan hệ đề gốc/biến thể thể hiện bằng `origin_task_id` và `transformations` trong quy ước v1. | S02; S03 nhận package; S04 nhận phần được phép; S05 nhận đáp án. |
| Kiểm chứng | `Task` có nhiều `Verification` theo các lần chạy/commit. Mỗi lần có các `VerificationTest` gắn với lỗi cần kiểm chứng. | S03 ghi, người chạy đối chiếu bằng chứng, S04 nhận xác nhận trước khi chạy. |
| Đánh giá | `Evaluator` là AI hoặc công cụ tĩnh; `EvaluationJob` chứa các `Run`, mỗi lượt giải một đề. | S04; S06 đọc metadata. |
| Phản hồi và cảnh báo | `Run.raw_output` giữ nguyên văn; `Finding` là các cảnh báo đã đọc từ output. Lượt không phản hồi không có nội dung output giả. | S04 ghi bản gốc, S05 đọc/chuẩn hóa. |
| Chấm và review | `MatchResult` đối chiếu `Finding` với `Vulnerability`; TP có cả hai, FP chỉ có cảnh báo, FN chỉ có lỗi đáp án. `ManualReview` ghi kết luận của người review. | S05 ghi, S06 đọc. |

`difficulty` khác `severity`: độ khó mô tả cấu trúc đề; độ nghiêm trọng của lỗi lấy từ ma trận `impact × likelihood`, còn `task_severity` là mức cao nhất trong đáp án. Tên trường, enum và cấu trúc nhiều lỗi theo schema v1; không tự đổi schema để khớp tên component.

ERD có các thuộc tính cho hướng mở rộng như `harness`, chế độ agent và `RunStep`; chúng chưa nằm trong luồng MVP. Cách ánh xạ trạng thái conceptual sang metadata/CSV cần giữ phân biệt: `execution_result` ghi có/không có nội dung, `format_check` ghi kết quả đọc định dạng, còn TP/FP/FN và dòng trạng thái lượt hỏng nằm trong kết quả chấm.

## 5. Luồng xử lý tổng thể

Activity/Sequence tại [luồng đánh giá](../evaluation/scoring-workflow.md) là nguồn sơ đồ chi tiết. Các participant Runner/API/Slither thuộc S04; Parser và Bộ chấm thuộc S05; phần CSV/tổng hợp thuộc S06.

| Bước | Component | Xử lý và điều kiện chuyển bước |
| --- | --- | --- |
| 1. Nhập và tra cứu | S01 → S02 | Đọc package đã đưa vào `dev`, kiểm tra cấu trúc/schema và các mục checklist tự động kiểm tra được. Lỗi thì báo để người soạn sửa. |
| 2. Kiểm chứng | S01 → S03 | Chạy Foundry/Docker trên test có sẵn, lưu kết quả và log mỗi lần. Người review dựa vào bằng chứng để quyết định `status` trên Git; hệ thống không tự đổi trạng thái. |
| 3. Chuẩn bị đánh giá | S01 → S04, đọc S02 và kết quả S03 | Chỉ nhận đề `official` có bằng chứng pass được người chạy xác nhận còn hiệu lực theo [MVP mục 7.5](mvp-specification.md#75-kết-quả-kiểm-chứng). Không xác minh được thì kiểm chứng lại, không so sánh commit bằng nhau. Kiểm tra lại đầu vào không lộ đề, chốt snapshot/hash; không sửa code hoặc số dòng lúc chạy. |
| 4. Chạy AI/Slither | S04 → provider và Docker | AI nhận request độc lập mỗi lượt; Slither chạy song song trên cùng code. Lưu input, output gốc, attempts, metadata, thời gian và usage trước khi đọc/chấm. |
| 5. Đọc, chấm và review | S05 | Đọc định dạng output, chuẩn hóa tên lỗi, ghép một-một theo loại lỗi + contract/hàm + vị trí ±2 dòng. Điểm chính xét High/Medium; phần chưa rõ và cảnh báo phụ chuyển review. |
| 6. Xem và xuất kết quả | S01 → S06 | Đọc kết quả đã lưu, tổng hợp theo đề/mức/loại lỗi/severity, đặt AI cạnh Slither. Điểm chính thức của đề chỉ có khi hết `pending_review`. |

Nếu review xác nhận lỗi thật ngoài đáp án, người làm đề bổ sung qua PR, xét lại độ khó nếu cần rồi S05 chấm lại các phản hồi đã lưu bằng cùng phiên bản đáp án mới. Giữ nguyên phản hồi gốc và lịch sử chấm; không gọi AI lại chỉ để đổi đáp án chấm. Không sửa đáp án giữa lúc đang chạy đánh giá.

### Ngoại lệ và trách nhiệm

| Tình huống | Xử lý theo tài liệu hiện tại |
| --- | --- |
| Sai schema, input chưa sạch, test fail hoặc chưa xác nhận được hiệu lực bằng chứng | S02/S03 báo lỗi; S04 chặn đánh giá đến khi đủ điều kiện. Nếu không xác minh được thì kiểm chứng lại: pass lưu bản mới, fail chưa chạy. Không sửa commit của bằng chứng cũ hoặc bỏ qua fail mới bằng một bản pass cũ. |
| Không có nội dung do API/kết nối, timeout hoặc rỗng | S04 thử lại tối đa ba lần sau lần đầu, cùng lượt và cấu hình. Hết bốn lần gửi ghi `no_response`; S05 sinh FN cho mỗi lỗi High/Medium, tính lượt hỏng và tiếp tục lượt sau nếu còn quota. |
| Có nội dung nhưng sai định dạng cả lượt | S05 ghi `invalid_format`, giữ nguyên bản gốc, chấm như không có cảnh báo và sinh FN. Không hỏi AI sửa JSON hoặc chạy bù. Phần tử thiếu trường xử lý theo quy trình parser, không mặc nhiên làm hỏng cả lượt. |
| Hết quota/ngân sách | S04 dừng gửi, ghi phần chưa chạy và đợt `incomplete`; không đổi model/tài khoản/billing. Lượt đã thực hiện vẫn chấm; lượt chưa gửi không sinh FN/`no_response`, không tính là lượt hỏng. |
| Cảnh báo chưa khớp hoặc ngoài điểm chính | S05 ghi phần cần review; người review kết luận FP, excluded hoặc lỗi thật cần bổ sung đáp án. |

Chạy tiếp trong cùng đợt chỉ khi giữ nguyên cấu hình và snapshot; nếu thay cấu hình hoặc đề thì mở đợt mới theo [quy trình quota/resume](../evaluation/execution-protocol.md#hết-ngân-sách-hoặc-quota).

## 6. Lưu trữ, phiên bản và khả năng kiểm tra lại

| Dữ liệu | Nơi lưu theo quy ước |
| --- | --- |
| Đề và đáp án chính | `benchmark/level-N/<task_id>/` trên Git: `task.sol`, `description.md`, `answer_key.json`, `reference/`. Hệ thống chỉ đọc. |
| Bằng chứng kiểm chứng | `results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/`: `result.json`, `forge.log`; giữ từng lần chạy, kể cả fail. |
| Bằng chứng từng lượt đánh giá | `results/<batch-id>/<model-slug>/<task_id>/run-<n>/`: snapshot `input/`, `metadata.json`, `run_<n>.json` khi có nội dung, log khi lỗi/retry và response provider nếu có. |
| Dữ liệu phân tích và báo cáo | Findings, kết quả chấm/review và CSV trong đợt kết quả, tách khỏi bản phản hồi gốc. Slither chốt `slither-output.json` cho bản gốc và `findings.json` cho dữ liệu chuẩn hóa; schema/tên file review, findings AI và lịch sử chấm còn cần chốt khi triển khai. |

Chi tiết cây thư mục và trường dữ liệu theo [MVP mục 7](mvp-specification.md#7-đầu-ra) và [quy trình lưu kết quả](../evaluation/execution-protocol.md#6-lưu-và-bàn-giao-kết-quả). Tài liệu/template nằm trên nhánh từ `documentation`; kết quả chạy thực tế theo các ticket đánh giá trên nhánh từ `dev`.

Ba thông tin phiên bản không thay thế nhau:

| Trường | Ý nghĩa |
| --- | --- |
| `task_commit` | Trong `Verification`/`result.json`: commit nguồn đầy đủ thực sự dùng khi kiểm chứng, đường dẫn dùng mã ngắn; không tự đổi theo commit hiện tại. Trong `Task`: commit nguồn khi nhập đề. Hai giá trị không được so bằng nhau để tự động cho phép chạy. |
| `benchmark_revision` | Commit đầy đủ của kho đề khớp snapshot thực sự gửi AI/Slither; giữ nguyên khi chấm lại phản hồi cũ. |
| `answer_key_revision` | Commit đầy đủ chứa đáp án dùng chấm; có thể thay đổi sau review khi chấm lại, đồng thời giữ lịch sử kết quả cũ. |

Metadata còn ghi model ID/phiên bản trả về, prompt/protocol, cấu hình thực tế, thời gian, attempts, token và chi phí có bằng chứng. Provider không trả model version thì giữ null và giải thích, không suy đoán. Snapshot và SHA-256 giữ đúng bytes đầu vào, không chỉ lưu đường dẫn repo có thể thay đổi. Bản đề chưa khớp commit vì còn sửa chưa commit không được dùng cho benchmark chính thức.

## 7. Ranh giới dữ liệu gửi AI

S02 đọc đáp án rồi tạo đối tượng riêng theo danh sách trường cho phép: metadata chỉ có `task_id`, `status`, `task_commit`, kèm code/mô tả cho S04; không truyền nguyên `answer_key.json`, `vulnerabilities`, `reference/` hoặc quyền đọc đáp án. Đáp án cấp riêng cho S05. [Ví dụ giao diện và payload](component-diagram.md#ví-dụ-giao-diện-s02--s04-và-payload-ai) thể hiện metadata giữ nội bộ, chỉ prompt/code/mô tả đi vào request AI. Hàm tạo input bên trong S04 chỉ nhận prompt chung, `description.md` và `task.sol`; adapter nhận payload đã chốt và cấu hình API. Metadata cần điều phối không được trộn vào payload.

AI chỉ thấy prompt chuẩn hóa, code và 2–3 câu mô tả chức năng. Không gửi đáp án, test, bản sửa, `reference/`, comment, đường dẫn/mã đề, độ khó/severity, bảng mã lỗi, log kiểm chứng/Slither hoặc kết quả lượt trước. Tên AI thấy phải trung tính; code và mô tả dùng cùng bản cho mọi lượt/model của đề. Chi tiết theo [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md).

Adapter không nhận quyền đọc repo hay kho kết quả và không bật công cụ đọc file cho AI. Chưa có cơ chế sandbox agent trong MVP; ranh giới giao diện hàm và payload phải được kiểm tra khi triển khai, sơ đồ không tự chứng minh đã cách ly filesystem. API key chỉ dùng xác thực, không xuất hiện trong nội dung AI, request đã lưu, metadata hoặc log.

### Truy vết kiểm chứng trước mỗi đợt

Người chạy ghi commit nguồn đã kiểm chứng, revision hiện tại, đường dẫn `result.json`/`forge.log`, người/ngày và kết luận đối chiếu vào ghi chú kiểm tra đầu vào, được `input_review_evidence` tham chiếu. Chỉ đổi status/reviewer/ghi chú không tự làm mất hiệu lực; đổi mô tả cần review đầu vào AI. Code/test, danh sách exploit_test, cấu hình hoặc dependency thay đổi thì phải xét lại kiểm chứng. Squash/rebase chỉ đổi ID không tự buộc chạy lại nếu đối chiếu được nội dung; commit sai/không tìm được, thiếu bằng chứng hoặc không chắc thì kiểm chứng lại. Không thêm fingerprint hay manifest kiểm chứng. [MVP mục 7.5](mvp-specification.md#75-kết-quả-kiểm-chứng) là định nghĩa chính.

### Output Slither và trạng thái lượt

S04 lưu `slither-output.json` nguyên bản tại `results/<batch-id>/slither/<task_id>/run-1/`. S05 đọc `results.detectors`, quy đổi `check` thành loại lỗi, `impact` thành severity, giữ `confidence` làm thông tin phụ; lấy vị trí có căn cứ từ phần tử/source mapping và lưu riêng `findings.json`. Không mặc định chọn dòng đầu hàm; phần chưa quy đổi được chuyển review. Slither phân tích thành công với mảng detector rỗng khác với lỗi biên dịch/thực thi/output không đọc được: lỗi ghi metadata/log và chưa chấm, không sinh findings rỗng hoặc FN thay thế. Quy ước file, metadata, ví dụ lệnh/output và xử lý lỗi theo [quy trình Slither](../evaluation/execution-protocol.md#chạy-slither).

[Bảng ánh xạ trạng thái](../evaluation/execution-protocol.md#ánh-xạ-trạng-thái-lượt-chạy) quy định `ok` ↔ `content_received`/`valid`, `invalid_format` ↔ `content_received`/`invalid`, `no_response` ↔ `no_response`/`not_checked`. `ok` không có nghĩa TP; chưa parse là trạng thái trung gian, lượt chưa gửi vì quota không là no_response. Lỗi công cụ Slither không ép thành lỗi phản hồi AI.

## 8. Kết quả đầu ra và nguyên tắc tổng hợp

S06 xuất bảng chi tiết/CSV theo [bảng mẫu](../evaluation/examples/sample-scoring.csv), gồm kết quả phát hiện, lỗi bỏ sót, trạng thái lượt hỏng và reviewer. Dòng trạng thái không được đếm thêm như một cảnh báo. Kết quả chính thức không còn `pending_review`.

Theo [luật chấm mục 4](../evaluation/scoring-rules.md#4-tính-và-tổng-hợp-điểm), cộng dồn TP/FP/FN trong phạm vi báo cáo rồi chia, không lấy trung bình Precision từng lượt. Lượt hỏng đóng góp FN; phần chưa chạy do quota không được coi là bỏ sót. Mẫu số bằng 0 ghi N/A theo từng chỉ số.

Báo cáo phải có số đếm kèm phần trăm, chia theo mức khó, loại lỗi và severity; mức chưa có dữ liệu ghi rõ chưa có dữ liệu. Báo thêm FP trung bình mỗi đề, độ ổn định 3/3, 1–2/3, 0/3, lượt hỏng, chi phí/token trên mỗi đề tìm đúng và phần chưa chạy. Đề chưa đủ lượt báo riêng. Một lượt tìm được đề khi mọi lỗi High/Medium của đề đều có TP. Slither dùng cùng tiêu chí đối chiếu và phạm vi High/Medium để so sánh.

## 9. Quyết định thiết kế kế thừa

Các lựa chọn dưới đây theo tài liệu hiện tại, vẫn chịu trạng thái review của nguồn:

| Lựa chọn | Mục đích | Tham chiếu |
| --- | --- | --- |
| Sáu module logic, CLI và lưu file | Phù hợp giai đoạn script, đủ đầu vào/đầu ra mà chưa đưa hạ tầng web vào MVP. | Component, đặc tả MVP, góp ý giảng viên. |
| Tách trạng thái review và bằng chứng kiểm chứng | Trạng thái do reviewer quyết định; người chạy đối chiếu bằng chứng pass với bản hiện tại, không yêu cầu commit ID bằng nhau. Thiếu bằng chứng hoặc không chắc thì chạy lại. | MVP UC-02 và mục 7.5; ERD. |
| Tách input AI khỏi đáp án | Đáp án chỉ phục vụ chấm/review; giữ tính công bằng của thí nghiệm. | MVP mục 8–9; checklist không lộ đề. |
| Lưu output gốc riêng với findings/kết quả chấm | Cho phép xem lại parser, review và chấm lại mà không mất bằng chứng hay gọi lại AI. | Quy trình chạy; luật chấm. |
| Cùng snapshot, cùng prompt, lượt độc lập và metadata có phiên bản | Truy vết điều kiện đánh giá và kiểm tra lại việc so sánh. | Quy trình chạy; mẫu metadata. |

## 10. Câu hỏi cần review

### Với giảng viên và nhóm

Q1 ghi hướng nhóm đã thống nhất theo trao đổi cho lần cập nhật này; thay đổi tài liệu vẫn cần review trên PR. Q2/Q3 tiếp tục là câu hỏi đề xuất, chưa phải kết luận của giảng viên.

| Mã | Câu hỏi | Ảnh hưởng thiết kế |
| --- | --- | --- |
| Q1 — nhóm đã thống nhất hướng xử lý | Dùng xác nhận thủ công hiệu lực bằng chứng theo MVP mục 7.5, thay yêu cầu khớp commit tuyệt đối. | Đề phải `official`; đối chiếu thay đổi ảnh hưởng kiểm chứng. Không xác minh được thì test lại; pass lưu bản ghi mới cùng commit nguồn thực tế, fail chưa đánh giá. Chưa coi là phê duyệt của giảng viên. |
| Q2 | Xác nhận giới hạn MVP single prompt, một model cấu hình sẵn, CLI và bộ cấy lỗi để sau đã đủ cho mốc nghiệm thu kiến trúc sơ khởi chưa? | Phạm vi component hiện tại và thứ tự mở rộng. |
| Q3 | Các định nghĩa báo cáo trong luật chấm dự thảo, gồm “một lượt tìm được mọi lỗi High/Medium” và chi phí trên đề tìm đúng ít nhất một lượt, đã phù hợp để trả lời câu hỏi nghiên cứu chưa? | Cách trình bày độ ổn định/chi phí; chưa tự đổi công thức của luật chấm. |

### Với nhóm trước khi triển khai

- Review giao diện S02/S04 theo danh sách trường cho phép ở mục 7 và ví dụ component; kiểm tra khi hiện thực rằng adapter không nhận package chứa đáp án.
- Review [bảng ánh xạ trạng thái lượt](../evaluation/execution-protocol.md#ánh-xạ-trạng-thái-lượt-chạy) đã bổ sung; trạng thái đợt ngoài `incomplete` vẫn còn mở trong ERD. Không tự thêm enum vào schema đáp án.
- Slither đã có tên output/findings và quy tắc chuẩn hóa. Tiếp tục chốt schema/tên file findings AI, review, lịch sử chấm lại và cách lưu dữ liệu nhập đề; giữ metadata/CSV hiện có và phản hồi gốc.
- Nếu bật hướng agent về sau, chốt sandbox và mô hình `RunStep`; chưa triển khai trong MVP hiện tại.

## 11. Đối chiếu đầu ra SCRUM-36 và review

| Yêu cầu ticket | Tài liệu cung cấp |
| --- | --- |
| Component diagram | [Sơ đồ sáu component](component-diagram.md#2-sơ-đồ) và trách nhiệm/input/output đi kèm. |
| ERD khớp quy ước v1 | [ERD conceptual](../erd-usecase/ERD-diagram.md), đối chiếu dữ liệu ở mục 4 và revision ở mục 6. |
| Sequence/Activity cho đánh giá | [Luồng đánh giá](../evaluation/scoring-workflow.md), ánh xạ component và ngoại lệ tại mục 5. |
| Kiến trúc tổng hợp, đủ nhập đề/kiểm chứng/chạy/chấm/xem kết quả | Tài liệu này, liên kết đặc tả UC-01–07 và các sơ đồ chuyên biệt. |
| Ghi nhận câu hỏi chưa giải quyết cho giảng viên | Mục 10; chờ kết luận review. |

Trước khi nghiệm thu, nhóm cần đối chiếu các sơ đồ, xử lý hoặc ghi nhận kết luận cho câu hỏi còn mở và lưu minh chứng review/PR. Việc tài liệu đã được viết hoặc commit không tự thay thế phê duyệt hay việc triển khai/chạy đánh giá thực tế.
