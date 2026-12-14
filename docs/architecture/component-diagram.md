# Kiến trúc thành phần của MVP

Phiên bản: v0.1 dự thảo, chờ nhóm review. Ticket [SCRUM-36](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36).

Tổng quan các thành phần trong toàn bộ hệ thống xem tại [kiến trúc hệ thống sơ khởi](initial-system-architecture.md).

## 1. Mục tiêu và phạm vi

Tài liệu mô tả các thành phần phần mềm của MVP, trách nhiệm, dữ liệu trao đổi và các ràng buộc khi phối hợp để thực hiện quy trình benchmark: nhập đề → kiểm chứng → chạy AI/Slither → chấm và review → xem kết quả.

Căn cứ: [đặc tả MVP](mvp-specification.md), [tổng quan đề tài](../project-overview.md), [góp ý của giảng viên](../Q&A.md), [ERD](../erd-usecase/ERD-diagram.md), [luồng đánh giá](../evaluation/scoring-workflow.md), [quy trình chạy](../evaluation/execution-protocol.md) và [luật chấm](../evaluation/scoring-rules.md).

Thiết kế gồm **6 component: một CLI và năm component nghiệp vụ**. Các component là module logic, có thể được triển khai bằng hàm/lớp trong cùng chương trình; không bắt buộc là tiến trình hoặc dịch vụ riêng. Tên và ranh giới component là đề xuất thiết kế, chờ nhóm review; tài liệu chưa mô tả phần mềm đã triển khai.

MVP dùng nội bộ, nhận đề một file `task.sol` (mức 1–3), model cấu hình sẵn và chế độ single prompt. Dữ liệu đề nằm trên Git; kết quả lưu bằng file JSON, log và CSV. Người dùng thao tác qua CLI. Bộ cấy lỗi, chế độ agent, giao diện web, chọn nhiều model và xuất PDF nằm ngoài MVP.

## 2. Sơ đồ

```mermaid
flowchart TB
    USER["Người ra đề / Nghiên cứu viên / Đội audit"]

    subgraph MVP["MVP - CLI và các module logic"]
        CLI["S01 - CLI<br/>Nhận lệnh và hiển thị kết quả"]
        BANK["S02 - Kho đề<br/>Nhập, kiểm tra, tra cứu"]
        VERIFY["S03 - Bộ kiểm chứng<br/>Chạy test, lưu bằng chứng"]
        EVAL["S04 - Bộ chạy đánh giá<br/>Đóng gói input, chạy AI và Slither"]
        SCORE["S05 - Bộ chấm và review<br/>Đọc output, chấm, ghi kết luận review"]
        REPORT["S06 - Báo cáo<br/>Tổng hợp, xem chi tiết, xuất CSV"]
    end

    subgraph TOOLS["Dịch vụ và công cụ ngoài"]
        FORGE["Foundry trong Docker"]
        AI["API nhà cung cấp AI"]
        SLITHER["Slither trong Docker"]
    end

    USER --> CLI
    CLI --> BANK
    CLI --> VERIFY
    CLI --> EVAL
    CLI --> SCORE
    CLI --> REPORT
    BANK -->|"Package và commit đề"| VERIFY
    VERIFY --> FORGE
    BANK -->|"Code, mô tả và metadata tối thiểu"| EVAL
    EVAL -->|"Chỉ prompt, mô tả và code"| AI
    EVAL -->|"Cùng snapshot code"| SLITHER
    EVAL -->|"Output gốc và trạng thái lượt"| SCORE
    BANK -->|"Code và đáp án theo revision"| SCORE
    SCORE -->|"Kết quả chấm và review"| REPORT
```

Mũi tên biểu diễn lời gọi hoặc dữ liệu chính, không phải thứ tự thời gian. Các component trả kết quả về CLI; báo cáo cũng có thể đọc lại kết quả đã lưu mà không chạy AI lần nữa. Thao tác lưu file và đọc bằng chứng kiểm chứng được mô tả tại mục 4 và mục 5. Các component sử dụng các hàm đọc/ghi file dùng chung.

Theo năm module trong [tổng quan đề tài](../project-overview.md): S02 thuộc **kho mẫu lỗi**, S03 thuộc **bộ kiểm chứng**, S04–S05 thuộc **bộ đánh giá**, S06 là phần CLI của **dashboard và báo cáo**. **Bộ cấy lỗi** làm sau MVP nên chưa có component trong luồng này. Web, PDF và chế độ agent cũng để sau MVP.

## 3. Trách nhiệm và đầu vào/đầu ra

| Component | Trách nhiệm | Đầu vào | Đầu ra |
| --- | --- | --- | --- |
| **S01 — CLI** | Nhận lệnh nhập đề, kiểm chứng, chạy, review hoặc xem báo cáo; chuyển tới module tương ứng. | Thư mục đề, bộ lọc, danh sách đề/số lượt, đợt kết quả hoặc kết luận của người review. | Kết quả, tiến độ/lỗi và đường dẫn file. MVP chưa có đăng nhập hoặc chọn model/API key/ngân sách tương tác. |
| **S02 — Kho đề** | Đọc package trên Git; kiểm tra cấu trúc và schema; lọc/tra cứu; cung cấp đúng phần dữ liệu cho từng module. | `benchmark/`, JSON Schema và revision được chọn. | Đề hợp lệ/lỗi kiểm tra; cấp code/mô tả và metadata chỉ gồm `task_id`, `status`, `task_commit` cho S04, đáp án cấp riêng cho S05. Không tự sửa kho đề hay `status`. |
| **S03 — Bộ kiểm chứng** | Chạy các `exploit_test` bằng Foundry/Docker; ghi kết quả từng test, phiên bản công cụ, commit và log. | Package đề gồm code, đáp án chỉ ra test cần chạy và `reference/`. | `result.json`, `forge.log` cho mỗi lần kiểm chứng, kể cả fail. Người review quyết định đổi `status` trên Git. |
| **S04 — Bộ chạy đánh giá** | Nhận xác nhận thủ công đề đủ điều kiện; tạo snapshot và payload sạch; điều phối AI/Slither, số lượt, retry và quota. Các hàm đóng gói và adapter nằm bên trong module này. | Code/mô tả, metadata chỉ gồm `task_id`, `status`, `task_commit`, xác nhận hiệu lực bằng chứng qua `input_review_evidence`, prompt và cấu hình sẵn. Không nhận đáp án hay `reference/`. | Snapshot/hash, phản hồi gốc, metadata/attempts, log, trạng thái đợt và phần chưa chạy; chuyển output cho S05. |
| **S05 — Bộ chấm và review** | Đọc/kiểm tra định dạng output, chuẩn hóa cảnh báo, ghép với đáp án và ghi dòng chấm. Liệt kê cảnh báo chờ review và ghi kết luận do người review nhập qua CLI. | Output và trạng thái lượt, code/đáp án theo revision, bảng mã và luật chấm, kết luận review. | Findings lưu riêng với output gốc, TP/FP/FN, trạng thái lượt hỏng, phần chờ review và kết quả đã chốt. Có thể chấm lại phản hồi cũ. |
| **S06 — Báo cáo** | Đọc kết quả đã lưu, hiển thị chi tiết, tổng hợp chỉ số theo mức khó/loại lỗi/severity và so AI với Slither. | Kết quả chấm/review, metadata đề/lượt và trạng thái đợt. | Bảng terminal và CSV; Recall/Precision cộng dồn, số đếm, FP trung bình, độ ổn định, lượt hỏng và chi phí/token. Điểm chính thức của đề chờ xử lý hết `pending_review`. |

## 4. Ràng buộc dữ liệu và xử lý

1. **Chỉ chạy đề đủ điều kiện:** Người chạy kiểm tra `official` và xác nhận bằng chứng pass còn hiệu lực theo [MVP mục 7.5](mvp-specification.md#75-kết-quả-kiểm-chứng); S04 nhận xác nhận này, không tự so commit bằng nhau trong MVP. Thiếu bằng chứng, commit sai/không tìm được hoặc không chắc thay đổi thì kiểm chứng lại: pass lưu bản mới, fail chưa chạy. `task_commit` của bằng chứng giữ commit đã test; không bỏ qua fail mới bằng pass cũ.
2. **AI không thấy đáp án:** S02 đọc đáp án rồi tạo đối tượng riêng bằng danh sách cho phép (`task_id`, `status`, `task_commit`), kèm code/mô tả cho S04; không truyền nguyên `answer_key.json`, `vulnerabilities`, `reference/` hoặc quyền đọc đáp án. Đáp án cấp riêng cho S05. Bên trong S04, hàm tạo payload chỉ nhận prompt + code + mô tả; adapter chỉ nhận payload đã chốt và cấu hình API. Metadata, đáp án, test, log và kết quả lượt trước không vào request. Không trao quyền đọc repo/kho kết quả cho adapter. Giao diện hàm phải tách dữ liệu nội bộ khỏi payload gửi AI.
3. **Không sửa code khi chạy:** S04 kiểm tra checklist, giữ nguyên bytes/số dòng và lưu snapshot/hash. Vi phạm thì chặn, trả người soạn sửa và kiểm chứng lại. AI dùng các request độc lập; Slither chạy trên cùng snapshot code.
4. **Giữ bằng chứng:** S03–S06 dùng các hàm đọc/ghi file chung theo cấu trúc lưu trữ tại mục 5. Kết quả chạy nằm trong `results/<batch-id>/`, tách khỏi kiểm chứng. S04 lưu metadata theo [mẫu hiện tại](../evaluation/run-metadata-template.json); S05 giữ output gốc và lịch sử chấm. API key chỉ dùng xác thực, không được lưu trong artifact.
5. **Phân biệt lượt hỏng và lượt chưa chạy:** S04 retry tối đa ba lần sau lần gửi đầu khi không có nội dung. S05 tính `no_response` và `invalid_format` là lượt hỏng, sinh FN theo luật chấm. Hết quota/ngân sách thì S04 dừng, ghi `incomplete`; lượt chưa gửi không được chấm. Không hỏi AI sửa JSON hay chạy bù lượt sai định dạng.
6. **Review là quyết định của người:** S05 không tự kết luận lỗi thật và không sửa đáp án. Đáp án bổ sung qua PR rồi chấm lại mọi phản hồi của đề bằng cùng `answer_key_revision`, giữ nguyên `benchmark_revision` của lần chạy. `task_commit` phục vụ đối chiếu kiểm chứng; ba thông tin phiên bản giữ đúng ý nghĩa trong đặc tả MVP.

### Ví dụ giao diện S02 → S04 và payload AI

Ví dụ minh họa, không phải dữ liệu chạy thật. `task_commit` dưới đây là commit nguồn lúc nhập đề, không phải xác nhận đã kiểm chứng; S04 nhận ghi chú xác nhận riêng từ người chạy.

```json
{
  "metadata": {
    "task_id": "L1-099",
    "status": "official",
    "task_commit": "<commit nguồn khi nhập đề>"
  },
  "code": "<nguyên văn task.sol>",
  "description": "<2–3 câu mô tả chức năng>"
}
```

Payload nội dung gửi AI chỉ có ba phần sau trong một thông điệp user (cấu hình model và header xác thực xử lý riêng):

```text
<prompt chuẩn hóa>
Functional description:
<nguyên văn description.md>
Source file: task.sol
<code fence chứa nguyên văn task.sol>
```

Không có đối tượng `metadata`, `vulnerabilities`, test, log hoặc revision trong nội dung gửi AI.

## 5. Lưu trữ dữ liệu

| Dữ liệu | Nơi lưu | Thành phần sử dụng |
| --- | --- | --- |
| Code, mô tả, đáp án và `reference/` | `benchmark/` trên Git, theo [quy ước kho đề](../benchmark-conventions/naming-and-folder-structure.md). | S02 đọc và cung cấp phần dữ liệu phù hợp cho S03–S06. Chỉ người soạn/reviewer sửa qua Git/PR. |
| Kết quả kiểm chứng | `results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/`: `result.json`, `forge.log`. | S03 ghi mỗi lần chạy, kể cả fail; người chạy đọc để xác nhận hiệu lực, S04 nhận xác nhận trước đánh giá. Người dùng xem qua CLI. |
| Snapshot, phản hồi gốc, metadata và log mỗi lượt | `results/<batch-id>/<model-slug>/<task_id>/run-<n>/`, theo [quy trình lưu kết quả](../evaluation/execution-protocol.md#6-lưu-và-bàn-giao-kết-quả). | S04 ghi; S05 đọc để chấm/review; S06 đọc để xem chi tiết và thống kê. Phản hồi gốc không bị chỉnh sửa. |
| Findings, kết quả chấm/review, nhật ký đợt và báo cáo | Trong `results/<batch-id>/`, tách dữ liệu phân tích khỏi output gốc. | S04 ghi nhật ký đợt; S05 ghi findings và kết quả chấm/review; S06 xuất CSV/bảng tổng hợp theo định dạng hiện có. |

Slither dùng `slither-output.json` và `findings.json` theo [quy trình Slither](../evaluation/execution-protocol.md#chạy-slither): S05 đọc `results.detectors`, quy đổi detector/impact và vị trí có căn cứ, giữ confidence làm thông tin phụ. Lỗi công cụ ghi riêng, không thay bằng findings rỗng hay FN. Ánh xạ `Run.status` theo [bảng trạng thái](../evaluation/execution-protocol.md#ánh-xạ-trạng-thái-lượt-chạy). Schema/tên file review, findings AI và lịch sử chấm còn cần chốt khi triển khai. Cấu trúc lượt chạy, mẫu metadata và các cột CSV đã có tiếp tục được giữ theo quy trình. Chưa yêu cầu database trong MVP.

## 6. Đối chiếu use case

| Use case trong đặc tả MVP | Component chịu trách nhiệm |
| --- | --- |
| UC-01 — Nhập đề vào kho | S01, S02 |
| UC-02 — Kiểm chứng đề | S01, S03; S02 cung cấp package |
| UC-03 — Duyệt và xem đề | S01, S02; đọc thêm kết quả kiểm chứng do S03 lưu |
| UC-04 — Chạy đánh giá AI | S01, S04; S02 cung cấp đề |
| UC-05 — Chạy Slither | S01, S04; dùng cùng snapshot code với AI |
| UC-06 — Chấm và rà soát cảnh báo | S01, S05; S02 cung cấp code/đáp án, S04 cung cấp output và trạng thái lượt |
| UC-07 — Xem và xuất kết quả | S01, S06; đọc dữ liệu đề, lượt chạy và kết quả đã lưu |

Trình tự tương tác và các nhánh điều kiện được mô tả trong [Sequence/Activity của luồng đánh giá](../evaluation/scoring-workflow.md). Mô hình entity và quan hệ được mô tả trong [ERD](../erd-usecase/ERD-diagram.md).
