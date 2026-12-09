# ERD (mức conceptual)

```mermaid
erDiagram
    Task {
        string task_id PK "Mã đề theo mức + số thứ tự, vd: L1-001"
        text description "2-3 câu mô tả chức năng gửi AI (description.md)"
        int difficulty "Mức khó 1-4"
        json transformations "Phép biến đổi so với đề gốc; đề gốc là []"
        enum task_severity "Mức cao nhất trong các lỗi của đề"
        enum source "nguồn, vd: lab / final_lab / new_task / real_project"
        string author "Người soạn đề"
        string reviewer "Người review chéo"
        enum status "draft / changes_requested / reviewed / official; chỉ official được chạy"
        date created_at "Ngày tạo"
    }
    TaskFile {
        string file_name PK "Partial key; đường dẫn file, vd: task.sol"
        text content "Nội dung đã bỏ comment, đúng bản gửi AI"
    }
    Vulnerability {
        string id PK "Partial key; mã lỗi trong đề, vd: V1"
        json accepted_alt_types "Mã loại lỗi khác cũng tính đúng loại"
        string contract "Contract chứa lỗi"
        string function "Hàm chứa lỗi"
        int line_start "Dòng đầu đoạn lỗi"
        int line_end "Dòng cuối đoạn lỗi"
        enum impact "Mức thiệt hại: trục 1 ma trận"
        enum likelihood "Khả năng khai thác: trục 2 ma trận"
        enum severity "Tra ma trận; High/Medium vào điểm chính"
        text description "Mô tả lỗi + cách khai thác cho người chấm"
        string exploit_test "File test Foundry chứng minh khai thác được"
        string found_by "author, hoặc ai:tên-model nếu AI tìm thêm"
    }
    VulnType {
        string code PK "Mã loại lỗi của nhóm, vd: reentrancy"
        string name_vi "Tên tiếng Việt"
        string swc "Mã SWC tương ứng"
        string owasp_2026 "Mã OWASP SC Top 10 2026 tương ứng"
        json aliases "Tên gọi khác, để quy đổi tên lỗi AI báo"
    }
    Evaluator {
        string evaluator_id PK "Mã thí sinh"
        enum kind "llm / static_tool (Slither)"
        string name "Tên model / công cụ"
        string provider "Hãng cung cấp"
        string harness "Bộ khung cho chế độ agent (O6)"
        json config "Cấu hình cố định khi gọi"
    }
    EvaluationJob {
        string job_id PK "Mã đợt đánh giá"
        enum mode "single_prompt / agent"
        string prompt_version "Phiên bản prompt chuẩn hóa"
        int runs_per_task "Số lượt mỗi đề (3-5)"
        decimal budget "Ngân sách tối đa"
        decimal spent "Đã tiêu; chạm budget thì dừng"
        enum status "Trạng thái đợt (chưa chốt giá trị)"
        datetime created_at "Thời điểm tạo đợt"
    }
    Run {
        string run_id PK "Mã lượt"
        int run_number "Lượt thứ mấy của đề; tính độ ổn định 3/3"
        enum status "ok / invalid_format / no_response / budget_exceeded"
        string model_version "Phiên bản model API trả về"
        text prompt_text "Nguyên văn prompt đã gửi"
        string benchmark_version "Commit kho đề lúc chạy"
        text raw_output "Nguyên văn câu trả lời AI"
        text log "Nhật ký gửi / thử lại"
        int input_tokens "Token gửi đi"
        int output_tokens "Token nhận về"
        decimal cost "Chi phí lượt"
        datetime started_at "Bắt đầu"
        datetime finished_at "Kết thúc"
    }
    RunStep {
        int step_no PK "Partial key; thứ tự bước (chờ xác nhận O6)"
        string tool_name "Tool AI gọi"
        json tool_args "Tham số gọi tool"
        text tool_result "Kết quả tool trả về"
        int tokens "Token của bước"
    }
    Finding {
        string finding_id PK "Mã cảnh báo"
        string vuln_type_raw "Tên loại lỗi AI tự viết, chưa quy đổi"
        string file "File AI chỉ ra (đề nhiều file)"
        string contract "Contract AI chỉ ra"
        string function "Hàm AI chỉ ra"
        int line "Dòng AI chỉ ra, có thể trống"
        enum severity "High / Medium / Low / Informational"
        text description "Mô tả AI viết"
    }
    MatchResult {
        string match_id PK "Mã dòng chấm"
        enum result "TP / FP / FN / duplicate / pending_review / excluded"
        text reason "Mã lý do theo scoring-codes.md"
        string benchmark_version "Phiên bản đáp án dùng khi chấm"
    }
    ManualReview {
        string review_id PK "Mã lần review"
        string reviewer "Người review (người ra đề)"
        enum verdict "Kết luận rà soát (chưa chốt giá trị)"
        text note "Ghi chú"
        boolean suggest_level_up "Đề nghị chuyển Mức 2 lên 3"
    }

    %% Quan hệ xác định (identifying): nét liền --
    Task ||--|{ Vulnerability : "có lỗi"
    Task ||--|{ TaskFile : "gồm file"
    Run ||--o{ RunStep : "gồm bước"

    %% Quan hệ thường: nét đứt ..
    TaskFile ||..o{ Vulnerability : "chứa lỗi"
    Task |o..o{ Task : "biến đổi thành"
    VulnType ||..o{ Vulnerability : "phân loại"
    VulnType |o..o{ Finding : "quy đổi thành"
    Evaluator ||..o{ EvaluationJob : "được đánh giá trong"
    EvaluationJob ||..|{ Run : "gồm lượt"
    Task ||..o{ Run : "được giải trong"
    Run ||..o{ Finding : "báo cảnh báo"
    Run ||..o{ MatchResult : "có kết quả chấm"
    Finding |o..o| MatchResult : "được chấm"
    Vulnerability |o..o{ MatchResult : "được đối chiếu"
    Finding ||..o| ManualReview : "được review"
```

## Đọc sơ đồ

| Ký hiệu                 | Nghĩa                                                                                                 |
| ----------------------- | ----------------------------------------------------------------------------------------------------- |
| Nét liền                | Quan hệ xác định (identifying): nối weak entity `TaskFile`, `Vulnerability`, `RunStep` với entity cha |
| Nét đứt                 | Quan hệ thường                                                                                        |
| `PK "Partial key; ..."` | Khóa riêng của weak entity.                                                                           |
| `RunStep`               | Chờ xác nhận (O6)                                                                                     |

## Giải thích quan hệ

Luồng dữ liệu: **Đề → Lượt chạy → Cảnh báo → Dòng chấm**, dòng chấm đối chiếu ngược với **Lỗi trong đáp án**.

| Cụm              | Quan hệ                                                                                                                                                                                                                                                                                                                           |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Kho đề        | `Task` gồm 1..N `TaskFile` (file `.sol`) và 1..N `Vulnerability` (lỗi trong đáp án). Mỗi `Vulnerability` nằm trong đúng 1 `TaskFile` và thuộc 1 `VulnType`. Đề gốc biến đổi thành 0..N biến thể (`Task` – `Task`). Kết quả kiểm chứng không lưu riêng: `status = official` nghĩa là test đã xanh, chi tiết ở `reference/notes.md` |
| 2. Chạy đánh giá | `Evaluator` (model AI hoặc Slither) tham gia 0..N `EvaluationJob` (đợt đánh giá). Mỗi đợt gồm 1..N `Run`, mỗi `Run` giải đúng 1 `Task`. Chế độ agent có thêm 0..N `RunStep`                                                                                                                                                       |
| 3. Chấm          | `Run` đọc ra 0..N `Finding` (cảnh báo của AI); `Finding` quy đổi sang `VulnType` nếu khớp. `MatchResult` là một dòng chấm của 1 `Run`: `TP` có cả `Finding` lẫn `Vulnerability`, `FP` chỉ có `Finding`, `FN` chỉ có `Vulnerability`. Mỗi `Finding` có tối đa 1 `ManualReview`                                                     |

## Lưu dữ liệu ở đâu

ERD ở mức conceptual, chưa gắn với cách lưu.

| Giai đoạn                       | Nơi lưu                                                                                                             |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Đề, đáp án                      | File trên Git (`benchmark/`); hệ thống chỉ đọc                                                                      |
| Kết quả chạy (giai đoạn script) | Thư mục `results/`: JSON, log, CSV chấm                                                                             |
| Khi có web                      | Database quan hệ (gợi ý PostgreSQL). Attribute `json` sẽ chốt ở bước logical design: cột JSONB hoặc tách bảng riêng |

## Đối chiếu

| Thầy gọi           | Entity                                                         |
| ------------------ | -------------------------------------------------------------- |
| Đề                 | `Task` (+ `TaskFile`)                                          |
| Đáp án             | `Vulnerability`                                                |
| Model              | `Evaluator`                                                    |
| Lần chạy           | `Run` (thuộc `EvaluationJob`)                                  |
| Câu trả lời của AI | `Run.raw_output` (nguyên văn) + `Finding` (cảnh báo đã đọc ra) |
| Kết quả chấm       | `MatchResult`                                                  |
