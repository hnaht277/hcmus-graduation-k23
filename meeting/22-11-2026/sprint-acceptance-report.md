# Báo cáo nghiệm thu sprint — Benchmark Dataset and Initial Evaluation

| Thông tin | Nội dung |
| -------------------------- | -------------------------------------------------------------------------------------------------- |
| Đề tài | Nền tảng đánh giá AI kiểm định bảo mật Smart Contract theo thang độ khó |
| Nhóm | My, Khang, Quang, Thanh |
| Ticket | [SCRUM-42 — Báo cáo nghiệm thu sprint](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-42) |
| Trạng thái báo cáo | Thanh, My, Quang và Khang đã điền phần được giao |
| Kỳ kế hoạch gốc | 23/11–06/12/2026; biểu mẫu dự kiến trước 04/12, báo cáo dự kiến trước 06/12 |
| Kỳ tổng hợp theo dàn ý mới | 23/11–13/12/2026; My xác nhận kỳ chính thức trước khi trình bày |
| Ngày cập nhật | 15/12/2026 |
| Người tạo biểu mẫu | Thanh |
| Người điền nội dung | Mỗi thành viên điền phần được giao bên dưới |
| Người trình bày | Ai phụ trách phần nào thì trình bày phần đó |

## Phạm vi báo cáo

Báo cáo tổng hợp quy ước benchmark, kho 13 đề, kiến trúc MVP và kế hoạch chạy Gemini theo [phân công](phan_cong.md) và [dàn ý](report_outline.md). Thanh phụ trách kiến trúc/component (SCRUM-36), Khang phụ trách đặc tả MVP/input/output (SCRUM-35).

Số liệu kho đề lấy tại [`dev` `723634a`](https://github.com/hnaht277/hcmus-graduation-k23/tree/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark); kết quả test trích từ hồ sơ từng đề. Tài liệu kiến trúc theo [PR #28](https://github.com/hnaht277/hcmus-graduation-k23/pull/28), đã merge vào `documentation`. Trạng thái Jira được cập nhật ngày 15/12/2026.

## 0. Mục tiêu và kết quả tổng quan

| Mục tiêu theo phân công | Kết quả kỳ vọng | Kết quả |
| ------------------------ | ----------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Chuẩn hóa quy ước bộ đề | Schema đáp án, severity, đặt tên, luật chấm, template mô tả | **Đạt.** Đủ 4 nhóm tài liệu (mục 1.1–1.4). |
| Soạn đề mức 1-2 | 5 lab + 4 bài cuối → 9 đề mức 1; 4 đề mức 2 | **Đạt.** 13 đề `official`: 5 lab (L1-002, L1-003, L1-005, L1-007, L1-008) + 4 bài cuối (L1-001, L1-004, L1-006, L2-001) + 4 đề mới (L2-002, L2-003, L2-004, L2-005). |
| Đặc tả kiến trúc sơ khởi | Component, ERD/use case, luồng đánh giá, input/output | **Đạt phần kiến trúc/component.** SCRUM-36 hoàn tất; đặc tả MVP của Khang (SCRUM-35) đang review. |
| Chạy thử Gemini và chấm | Theo pilot: 3 lượt/đề; kế hoạch 13 đề tương ứng 39 lượt | **Chưa đạt** Chưa chạy benchmark; Vấn đề: chưa xác nhận được ranh giới của mức 2 (câu hỏi “Ranh giới Mức 2” ở mục 5) |

## 1. Quy ước benchmark v1

### 1.1. Schema đáp án và ma trận nghiêm trọng

Mỗi đề có một file `answer_key.json` gồm 2 entity lồng nhau: **Task** (1 file = 1 đề) chứa 1..N **Vulnerability**. Kiểm tra tự động bằng JSON Schema; các ràng buộc schema không diễn tả được thì kiểm tay khi review (mục 3.5).

| Entity | Attribute |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Task | `schema_version`, `task_id` (`L<mức>-<số>`), `difficulty` (1–4), `origin_task_id`, `transformations`, `task_severity`, `source`, `author`, `reviewer`, `status`, `created_at`, `task_files`, `vulnerabilities` |
| Vulnerability | `id` (`V1`, `V2`…), `vuln_type` (17 mã, ánh xạ SWC + OWASP SC Top 10), `accepted_alt_types`, `file`, `contract`, `function`, `line_start`, `line_end`, `impact`, `likelihood`, `severity`, `description`, `exploit_test`, `found_by` |

- **Vị trí lỗi:** tính trên `task.sol` đã bỏ comment, chỉ bao câu lệnh gây lỗi, tối đa 5 dòng; chấm đúng hàm chứa lỗi và dòng lệch ±2.
- **Trạng thái đề:** `draft` → `reviewed` (đạt checklist review chéo) → `official` (mọi `exploit_test` pass bằng Foundry trong Docker); không đạt thì `changes_requested`. Chỉ đề `official` được cho AI chạy.
- **Ma trận nghiêm trọng:** `severity` = `impact` × `likelihood`. Impact là mức trần; likelihood chỉ hạ 1 bậc khi là Low (vd chỉ role tin cậy khai thác được). `task_severity` = mức cao nhất trong các lỗi; lỗi làm đáp án phải từ Low trở lên.

| Likelihood \ Impact | High | Medium | Low |
| ------------------- | ------ | ------ | ------------- |
| High | High | Medium | Low |
| Medium | High | Medium | Low |
| Low | Medium | Low | Informational |

### 1.2. Đặt tên và cấu trúc kho đề — Khang

Đã chốt quy ước đặt tên và cấu trúc kho đề cho [SCRUM-16 - Quy ước đặt tên và cấu trúc kho đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-16).

- **Mã đề:** `L<mức>-<số>`, số gồm 3 chữ số, mỗi mức đánh số riêng từ `001`; tên thư mục đề chính là mã đề, nằm trong `benchmark/level-<mức>/`. Mã không có tiền tố theo nguồn hay người soạn vì đã có `source`, `author` trong đáp án. Người soạn lấy số mới bằng cách thêm dòng đăng ký vào `benchmark/README.md` ngay trong PR của đề. Đề đổi mức thì đổi mã, dời thư mục và ghi bảng "Đổi mã"; mã cũ không dùng lại.
- **Package một đề:** AI chỉ thấy `task.sol` (đã bỏ comment) và `description.md`. `answer_key.json` và `reference/` (bản gốc có comment, bản sửa `<Contract>Fixed.sol`, test `<Contract>.t.sol`, `notes.md`) không bao giờ gửi AI. Số dòng đáp án tính trên `task.sol`. Tên file, contract, hàm và chuỗi `revert` trong phần AI thấy không được gợi ý lỗi; hậu tố `Fixed`/`Vulnerable` chỉ dùng trong `reference/`. Đề Mức 4 nhiều file dùng thư mục `task/` kèm `dependencies.md` và có Foundry project riêng.
- **Test bắt buộc:** mỗi lỗi có đủ 3 test cùng một kịch bản tấn công: thành công trên `task.sol`, thành công trên bản gốc, thất bại trên bản sửa; nên có thêm test luồng hợp lệ trên bản sửa. File chỉ test bản sửa thì chưa đạt dù `forge test` pass.
- **Đưa đề lên `dev`:** kho đề dùng một `foundry.toml` chung ở `benchmark/` (solc 0.8.24, `forge-std` v1.17.0 dạng submodule). Tài liệu nằm ở `documentation`, kho đề ở `dev` (kèm bản copy schema đáp án). Mỗi ticket một branch từ `dev` và một PR, chỉ commit thư mục đề và dòng đăng ký; merge khi test của đề pass, reviewer đã kiểm đủ các test bắt buộc và đồng ý.

**Kết quả:** cả 13 đề trong kho theo đúng cấu trúc này. Foundry setup và đề mẫu L1-001 merge qua [PR #4](https://github.com/hnaht277/hcmus-graduation-k23/pull/4) ngày 27/11; quy tắc branch qua [PR #3](https://github.com/hnaht277/hcmus-graduation-k23/pull/3); My rà và chỉnh quy ước sau review tuần 1 ([`9d342c5`](https://github.com/hnaht277/hcmus-graduation-k23/commit/9d342c5)); mục test bắt buộc bổ sung ngày 30/11 ([`2335106`](https://github.com/hnaht277/hcmus-graduation-k23/commit/2335106)). SCRUM-16 là **Done**.

Nguồn: [quy ước đặt tên](../../docs/benchmark-conventions/naming-and-folder-structure.md), [mục lục quy ước](../../docs/benchmark-conventions/README.md).

### 1.3. Luật chấm, mã chấm và ví dụ — Quang

Đã soạn luật chấm, bảng mã `result`/`reason` và ví dụ Lab 3. Điểm chính xét lỗi đáp án và cảnh báo AI/Slither ở mức **High/Medium**. Cảnh báo Low/Informational được lưu riêng và rà soát thủ công; nếu AI chỉ báo lỗi đáp án High/Medium ở mức này, lỗi đáp án vẫn là `FN` trong điểm chính.

| Mã kết quả       | Điều kiện / cách xử lý                                                                                    |
| ---------------- | --------------------------------------------------------------------------------------------------------- |
| `TP`             | Một cảnh báo High/Medium ghép được với một lỗi đáp án High/Medium; hai mức nghiêm trọng có thể khác nhau. |
| `FP`             | Cảnh báo High/Medium không ghép được, đã được rà soát và xác nhận là báo sai.                             |
| `FN`             | Một lỗi đáp án High/Medium chưa có `TP` trong lượt; lấy vị trí từ đáp án.                                 |
| `duplicate`      | Cảnh báo lặp lại lỗi đã được ghép; không cộng vào điểm chính.                                             |
| `pending_review` | Cảnh báo cần rà soát, kể cả cảnh báo phụ; chỉ chốt điểm sau khi xử lý hết.                                |
| `excluded`       | Đã rà soát và xác nhận ngoài điểm chính; ghi `secondary_warning` hoặc `severity_overrated`.               |

**Khớp vị trí:** đúng mã `vuln_type` hoặc `accepted_alt_types`, đúng `contract` và `function` trên file tương ứng, đồng thời `line_start − 2 ≤ line ≤ line_end + 2` (kể cả hai đầu). Ghép một-một phát hiện với lỗi đáp án; cảnh báo chưa khớp phải review trước khi kết luận FP. Khi xác nhận lỗi thật chưa có trong đáp án, bổ sung đáp án, gán severity theo ma trận và chấm lại mọi phản hồi của đề theo cùng phiên bản đáp án.

**Chỉ số:** Recall = `Σ TP / Σ (TP + FN)`; Precision = `Σ TP / Σ (TP + FP)`, cộng số đếm rồi chia, không lấy trung bình Precision từng lượt. Mẫu số bằng 0 ghi `N/A`. Tỷ lệ lượt hỏng = `(số lượt invalid_format + số lượt no_response) / tổng số lượt đã thực hiện`, đếm mỗi lượt một lần. Lượt hỏng sinh một `FN` cho mỗi lỗi High/Medium và vẫn tính vào Recall, độ ổn định. Độ ổn định từng lỗi = số lượt lỗi đó có `TP` / tổng lượt đã thực hiện; theo đề, một lượt tìm được đề khi mọi lỗi High/Medium đều có `TP`, phân nhóm `N/N`, `1–(N−1)/N`, `0/N` trên số đề có lỗi High/Medium đã chạy đủ cùng `N` lượt. Đề chưa đủ lượt hoặc không có lỗi High/Medium báo riêng.

**Ví dụ Lab 3 — TokenVault (dữ liệu giả lập):** qua 4 lượt, số đếm TP/FP/FN lần lượt là `1/0/0`, `1/1/0`, `0/1/1`, `0/0/1`; lượt 4 là `invalid_format`. Tổng `TP = 2`, `FP = 2`, `FN = 2`; Recall 2/4 lỗi (50%), Precision 2/4 cảnh báo (50%), báo nhầm trung bình 2/1 đề, độ ổn định lỗi 2/4 lượt (50%), lượt hỏng 1/4 (25%). Nhóm tìm được đề đủ 4/4, một phần 1–3/4, không lượt nào 0/4 lần lượt là 0/1, 1/1, 0/1 đề. Còn một cảnh báo Low ở lượt 1 chờ review; đây là minh họa cách tính, chưa phải kết quả Gemini benchmark hay điểm chính thức.

**Lịch sử và review:** các bản luật chấm của Quang gồm [`7c26268`](https://github.com/hnaht277/hcmus-graduation-k23/commit/7c26268), [`8b83fa0`](https://github.com/hnaht277/hcmus-graduation-k23/commit/8b83fa0), [`634c5a2`](https://github.com/hnaht277/hcmus-graduation-k23/commit/634c5a2), [`44b6e98`](https://github.com/hnaht277/hcmus-graduation-k23/commit/44b6e98); bổ sung luồng chấm tại [`0ac560d`](https://github.com/hnaht277/hcmus-graduation-k23/commit/0ac560d8886d058cbf59d6d1b01074baf76513e3). [PR #27](https://github.com/hnaht277/hcmus-graduation-k23/pull/27) (`a38c5f2`, sửa theo góp ý giảng viên) đã merge ngày 12/12; [PR #34](https://github.com/hnaht277/hcmus-graduation-k23/pull/34) (`d5d3063`, thêm `contract` trước `function` trong CSV) đã merge ngày 14/12.

**Trạng thái:** [SCRUM-17 — Luật chấm điểm](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-17) là **Done**. Luật chấm, bảng mã, ví dụ Lab 3 và luồng chấm đã được các thành viên duyệt; đã gỡ nhãn dự thảo và các ký hiệu đề xuất/bắt buộc khỏi tài liệu.

Nguồn: [luật chấm](../../docs/evaluation/scoring-rules.md), [mã chấm](../../docs/evaluation/scoring-codes.md), [ví dụ Lab 3](../../docs/evaluation/examples/lab-3-scoring-example.md), [CSV mẫu](../../docs/evaluation/examples/sample-scoring.csv).

### 1.4. Template mô tả đề — Thanh

Đã chuẩn bị bộ bốn tài liệu cho [SCRUM-18 — Template mô tả đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18): [template](../../docs/benchmark-description/template.md), [hướng dẫn](../../docs/benchmark-description/guidelines.md), [ví dụ](../../docs/benchmark-description/example.md) và [checklist không lộ đề](../../docs/benchmark-description/input-disclosure-checklist.md).

Mỗi đề dùng 2–3 câu tiếng Anh: đối tượng và mục đích quản lý; vai trò và thao tác chính; thêm một quy tắc nghiệp vụ khi cần. Mô tả trung tính, không nêu loại/số lượng/vị trí lỗi, kịch bản khai thác, cách sửa hay thông tin difficulty/severity. Cùng một đề dùng nguyên văn một mô tả cho mọi model và lượt chạy.

Checklist bao quát nội dung được gửi, tên file/code đã làm sạch, số dòng trên bản cuối cùng và cách chuyển input. Người soạn tự kiểm tra, reviewer kiểm tra đúng package AI thực sự nhận và ghi kết luận theo phiên bản. Việc một package đạt checklist và việc duyệt bộ template chung là hai bước riêng.

Bộ template mô tả đề v1 đã được nhóm thống nhất sử dụng.

## 2. Kho đề và kiểm chứng

### 2.1. Thống kê toàn kho — Cả nhóm; Quang rà severity, My tổng hợp

**[Mỗi tác giả xác nhận số đề và trạng thái của mình tại cùng một commit `dev`; My tổng hợp bảng dưới, Quang đối chiếu severity.]** My tổng hợp từ `answer_key.json` và `reference/notes.md` tại `dev` `723634a`.

| Chỉ tiêu | Số lượng thực tế | Minh chứng / ghi chú |
| ------------------------------------------------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Tổng đề đã đưa vào kho | 13 | L1-001 đến L1-008, L2-001 đến L2-005; danh sách tại [`benchmark/README.md`](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/README.md). Nguồn: 9 đề chuyển (5 `lab`, 4 `final_lab`), 4 đề Mức 2 mới (3 biến thể có `origin_task_id`, L2-005 là `new_task`) |
| Theo difficulty: Mức 1 / 2 / 3 / 4 | 8 / 5 / 0 / 0 | Chưa có đề Mức 3, Mức 4 (ngoài phạm vi kỳ này) |
| Theo task severity: High / Medium / Low / Informational | 9 / 4 / 0 / 0                                                                  | Severity của đề (`task_severity`) = mức cao nhất trong các lỗi của đề. Theo từng lỗi: 18 lỗi, High 9 / Medium 7 / Low 2 / Informational 0; 2 lỗi Low thuộc L2-001. Đề High: L1-001, L1-002, L1-003, L1-005, L1-007, L1-008, L2-001, L2-004, L2-005; đề Medium: L1-004, L1-006, L2-002, L2-003. Quang đối chiếu từ `answer_key.json` tại `dev` `723634a`. |
| Theo trạng thái: draft / reviewed / official | 0 / 0 / 13 | Mỗi đề có `reviewer` khác `author`; kết quả review ghi trong `reference/notes.md` |
| Đã đủ bằng chứng Docker đúng phiên bản | 13/13 có dòng ghi chạy Docker `ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24 | Trích notes, không chạy lại. |

Nguồn: [kho đề tại snapshot `dev`](https://github.com/hnaht277/hcmus-graduation-k23/tree/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark), đặc biệt `README.md`, `answer_key.json` và `reference/notes.md` từng đề.

### 2.2. Đóng góp soạn/chuyển đề — Mỗi người điền phần mình

| Thành viên | Mã đề / nguồn | Kết quả và trạng thái | Minh chứng |
| ---------- | ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| My | L1-002 — Bank, chuyển Lab 1 | Mức 1, task severity High (reentrancy, High × High), `official`; Thanh review. Hồ sơ ngày 06/12 ghi Docker chuẩn 3/3 test đề pass. | [SCRUM-20 — Chuyển đề Reentrancy Lab](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-20), [PR #5](https://github.com/hnaht277/hcmus-graduation-k23/pull/5), [notes L1-002](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-002/reference/notes.md) |
| My | L1-004 — TeamWallet, chuyển bài cuối | Mức 1, task severity Medium (vượt hạn mức chi, High × Low vì chỉ treasurer khai thác được), `official`; Thanh review. Hồ sơ ngày 06/12 ghi Docker chuẩn 3/3 test đề pass. | [SCRUM-26 — Chuyển đề TeamWallet](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-26), [PR #6](https://github.com/hnaht277/hcmus-graduation-k23/pull/6), [notes L1-004](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-004/reference/notes.md) |
| My | L2-002 — MaintenanceFund, biến thể từ L1-004 | Mức 2, task severity Medium, `official`; Khang review ngày 11/12. Biến đổi `rename`, `change_context`, `extract_internal`, `other`; ngày 09/12 sửa lại để giữ nguyên logic nghiệp vụ của L1-004. Hồ sơ ghi Docker chuẩn 3/3 pass ngày 11/12, 4/4 pass ngày 12/12 sau khi thêm test luồng hợp lệ theo góp ý của Khang. | [SCRUM-32 — Soạn đề Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-32), [PR #17](https://github.com/hnaht277/hcmus-graduation-k23/pull/17), [PR #25 (sửa giữ logic)](https://github.com/hnaht277/hcmus-graduation-k23/pull/25), [notes L2-002](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-002/reference/notes.md) |
| Khang | L1-001 - ClubFund, chuyển bài cuối | Mức 1, `access-control` ở `payout`, High × High → task severity High; `official`, My review. Hồ sơ ngày 02/12 ghi Docker chuẩn 4/4 test đề pass. | [SCRUM-25 - Chuyển đề ClubFund](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-25), [PR #4](https://github.com/hnaht277/hcmus-graduation-k23/pull/4), [PR #11](https://github.com/hnaht277/hcmus-graduation-k23/pull/11), [notes L1-001](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-001/reference/notes.md) |
| Khang | L1-007 - Treasury, chuyển Lab 2 | Mức 1, `access-control` ở `withdrawAll`, High × High → task severity High; `official`, My review. Hồ sơ ngày 02/12 ghi Docker chuẩn 4/4 test đề pass. | [SCRUM-21 - Chuyển đề Access Control Lab](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-21), [PR #9](https://github.com/hnaht277/hcmus-graduation-k23/pull/9), [notes L1-007](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-007/reference/notes.md) |
| Khang | L1-008 - MiniLending, chuyển Lab 5 | Mức 1, `business-logic` ở `withdrawCollateral` (kiểm tra sai thứ tự), High × High → task severity High; `official`, My review. Hồ sơ ngày 02/12 ghi Docker chuẩn 4/4 test đề pass. | [SCRUM-24 - Chuyển đề Validation Order Lab](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-24), [PR #10](https://github.com/hnaht277/hcmus-graduation-k23/pull/10), [notes L1-008](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-008/reference/notes.md) |
| Khang | L2-004 - PawnDesk, biến thể từ L1-008 | Mức 2, `origin_task_id: L1-008`, biến đổi `change_context`, `rename`, `extract_internal`; cùng lỗi `business-logic`, nay nằm trong hàm nội bộ `_release`, High × High → task severity High; `official`, Quang review ngày 11/12. Hồ sơ ghi Docker chuẩn 4/4 pass ngày 09/12, Quang chạy lại khi review ngày 11/12 cũng 4/4 pass. | [SCRUM-29 - Soạn đề Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-29), [PR #21](https://github.com/hnaht277/hcmus-graduation-k23/pull/21), [PR #24 (review)](https://github.com/hnaht277/hcmus-graduation-k23/pull/24), [notes L2-004](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-004/reference/notes.md) |
| Quang      | L1-003 — TokenVault, chuyển Lab 3                     | Mức 1, `unchecked-call-return`, High × Medium → task severity High; `official`, Khang review và review lại sau khi bổ sung exploit test. Hồ sơ ngày 07/12 ghi Docker `ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24: 12/12 pass.                                                                                                                                           | [SCRUM-22 — L1-003](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-22), [notes L1-003](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-003/reference/notes.md)                                                                                                                                                                |
| Quang      | L2-001 — EquipmentRental, chuyển bài cuối             | Mức 2, `source: final_lab`, `origin_task_id: null`; 5 lỗi: 1 High, 2 Medium, 2 Low (V2 và V4 chỉ ảnh hưởng báo giá), task severity High; `official`, Khang review ngày 05/12. Hồ sơ cùng ngày ghi Docker chuẩn, solc 0.8.24: 16/16 pass.                                                                                                                                     | [Commit chuyển đề `5260a31`](https://github.com/hnaht277/hcmus-graduation-k23/commit/5260a31), [notes L2-001](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-001/reference/notes.md)                                                                                                                                                  |
| Quang      | L2-005 — QuestBoard, đề mới                           | Mức 2, `new_task`, `origin_task_id: null`; lỗi `input-validation` (chấp nhận `business-logic`), High × High → task severity High; `official`, Thanh review. Hồ sơ ghi Docker chuẩn 4/4 pass ngày 09/12; sau bổ sung test biên và làm rõ giả định nạp đủ quỹ ngày 10/12, tác giả báo 11/11 pass trên `62b1a40`. Review đã hoàn tất/merge theo xác nhận của Thanh tại mục 2.3. | [SCRUM-31 — Đề L2-005](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31), [PR #22](https://github.com/hnaht277/hcmus-graduation-k23/pull/22), [notes L2-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-005/reference/notes.md)                                                                                         |
| Thanh | L1-005 — RewardPool, chuyển Lab 4 | Mức 1, task severity High, `official`; Quang review. Hồ sơ ngày 06/12 ghi Docker 15/15 test đề pass, gồm 256 fuzz cases. | [SCRUM-23 — Chuyển đề RewardPool](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23), [PR #7](https://github.com/hnaht277/hcmus-graduation-k23/pull/7), [PR #16 sửa theo review](https://github.com/hnaht277/hcmus-graduation-k23/pull/16), [notes L1-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-005/reference/notes.md) |
| Thanh | L1-006 — EventTickets, chuyển bài cuối | Mức 1, task severity Medium, `official`; Quang review. Hồ sơ ngày 05/12 ghi Docker chuẩn 8/8 test đề pass. | [SCRUM-28 — Chuyển đề EventTickets](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28), [PR #8](https://github.com/hnaht277/hcmus-graduation-k23/pull/8), [notes L1-006](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-006/reference/notes.md) |
| Thanh | L2-003 — CredentialRegistry, biến thể từ EventTickets | Mức 2, task severity Medium, `official`; My review. Hồ sơ ngày 09/12 ghi Docker chuẩn 15/15 test đề pass. Có Codex hỗ trợ triển khai/kiểm thử. | [SCRUM-30 — Soạn đề CredentialRegistry Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30), [PR #20 và review](https://github.com/hnaht277/hcmus-graduation-k23/pull/20#issuecomment-7545503361), [notes L2-003](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-003/reference/notes.md) |

### 2.3. Review chéo và quy trình nghiệm thu — Cả nhóm

Mỗi reviewer điền kết quả, phiên bản đã review và bằng chứng kiểm chứng. Tác giả khác reviewer; kiểm tra package, đáp án/số dòng, difficulty/severity, input trung tính và test trên bản đề/bản sửa. Điều kiện `official` theo quy ước gồm kiểm chứng Foundry trong Docker chuẩn và ghi hồ sơ.

| Reviewer | Phần được review | Kết quả / việc còn lại | Minh chứng |
| -------- | ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| My | L1-001 (ClubFund), L1-007 (Lab 2), L1-008 (Lab 5) của Khang | Đạt review, chuyển `official`. Hồ sơ ghi Docker chuẩn ngày 02/12: 4/4 test mỗi đề pass. Trong PR review có thêm hướng dẫn chạy Docker vào `benchmark/README.md`. | [SCRUM-45 — Review Lab 2, Lab 5, ClubFund — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-45), [PR #12](https://github.com/hnaht277/hcmus-graduation-k23/pull/12), [notes L1-001](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-001/reference/notes.md), [notes L1-007](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-007/reference/notes.md), [notes L1-008](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-008/reference/notes.md) |
| My | L2-003 (CredentialRegistry) của Thanh | Yêu cầu sửa trong PR review (`source`, mã `transformations`), Thanh đã sửa; chấp nhận ngày 09/12, chuyển `official`. Hồ sơ ghi Docker chuẩn 15/15 pass ngày 09/12. | [SCRUM-49 — Review đề Mức 2 của Thanh — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-49), [PR #20 và review](https://github.com/hnaht277/hcmus-graduation-k23/pull/20#issuecomment-7545503361), [notes L2-003](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-003/reference/notes.md) |
| Khang | L1-003 (TokenVault), L2-001 (EquipmentRental) của Quang | L2-001 đạt review ngày 05/12: giữ Mức 2 vì mỗi lỗi nằm gọn trong một hàm, các lệnh gọi thêm trong kịch bản V1, V5 chỉ để tạo trạng thái; impact/likelihood/severity V1–V5 khớp ma trận, V2 và V4 giữ Low vì `quoteDiscount` chỉ là hàm view tham khảo; chuyển `official`, Docker chuẩn 16/16 pass. L1-003 ban đầu `changes_requested` vì chưa có exploit test cho V1 (lý do ghi trên SCRUM-22); Quang bổ sung test, Khang review lại ngày 07/12, chuyển `official`, Docker chuẩn 12/12 pass. | [SCRUM-46 - Review Lab 3, EquipmentRental - Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-46), [PR #13](https://github.com/hnaht277/hcmus-graduation-k23/pull/13), [PR #19](https://github.com/hnaht277/hcmus-graduation-k23/pull/19), [notes L1-003](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-003/reference/notes.md), [notes L2-001](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-001/reference/notes.md) |
| Khang | L2-002 (MaintenanceFund) của My | Review ngày 11/12 trên PR #25: đạt checklist review và đủ 3 test bắt buộc; giữ Mức 2 vì cùng lỗi và cùng logic nghiệp vụ với L1-004, chỉ đổi bối cảnh, tên và cách viết. Góp ý không chặn: thêm test luồng hợp lệ trên bản sửa, My bổ sung `test_ExpenseWorksOnFixed` ngày 12/12. Khang chạy lại Docker 4/4 pass, cả kho 103/103 pass; PR merge ngày 12/12, chuyển `official`. | [SCRUM-50 - Review đề Mức 2 của My - Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-50), [PR #25](https://github.com/hnaht277/hcmus-graduation-k23/pull/25), [notes L2-002](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-002/reference/notes.md) |
| Quang    | L1-005 (RewardPool), L1-006 (EventTickets) của Thanh        | L1-006 đạt review ngày 05/12, Mức 1, Medium (Medium × High), `official`, Docker chuẩn 8/8 pass. L1-005 ban đầu `changes_requested` do test V2 chưa chứng minh vượt trần gas và bản sửa tạo DoS do giới hạn số staker; sau sửa A1–A4 và nhóm chọn phương án A cho A3, Quang review lại ngày 06/12, giữ Mức 1, V1 High/V2 Medium, chuyển `official`. Hồ sơ ghi Docker chuẩn 15/15 test đề pass, gồm 256 fuzz cases. | [SCRUM-33 — Review đề Thanh](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-33), [PR #14](https://github.com/hnaht277/hcmus-graduation-k23/pull/14), [PR #16](https://github.com/hnaht277/hcmus-graduation-k23/pull/16), [commit `6ec4ed6`](https://github.com/hnaht277/hcmus-graduation-k23/commit/6ec4ed68c5909ead6edc49985c08254cd5ba5c61), [commit `c158cf9`](https://github.com/hnaht277/hcmus-graduation-k23/commit/c158cf9eb18e1a605e60f2c8d622c65a313771aa), [notes L1-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-005/reference/notes.md), [notes L1-006](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-006/reference/notes.md) |
| Quang    | L2-004 (PawnDesk) của Khang                                 | Review ngày 11/12/2026 theo hướng dẫn review chéo; một yêu cầu sửa câu trong notes phân loại sẵn cảnh báo phụ, trái luật chấm, đã được sửa. Docker `ghcr.io/foundry-rs/foundry:v1.9.0` (forge 1.9.0, solc 0.8.24, `--force`): 4/4 pass; chuyển `official`.                                                                                                                                                        | [PR #24](https://github.com/hnaht277/hcmus-graduation-k23/pull/24), [notes L2-004](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-004/reference/notes.md)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| Thanh | L1-002 (Lab 1) và L1-004 (TeamWallet) của My | Hồ sơ ngày 06/12 ghi đạt review, Docker chuẩn 3/3 test mỗi đề pass; reviewer Thanh, trạng thái `official`. | [SCRUM-48 — Review Lab 1 và TeamWallet — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-48), [notes L1-002](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-002/reference/notes.md), [notes L1-004](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-004/reference/notes.md) |
| Thanh | L2-005 (QuestBoard) của Quang | Đã review và merge. Hồ sơ ghi Docker 4/4 pass ngày 09/12; sau cập nhật ngày 10/12, tác giả báo 11/11 pass. | [SCRUM-52 — Review QuestBoard — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-52), [notes L2-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-005/reference/notes.md) |

## 3. Đặc tả kiến trúc sơ khởi

### 3.1. Tổng quan và component — Thanh

Đã hoàn thành [kiến trúc hệ thống sơ khởi](../../docs/architecture/initial-system-architecture.md) và [sơ đồ component](../../docs/architecture/component-diagram.md) cho SCRUM-36. Bộ tài liệu bao quát phạm vi MVP, thành phần, mô hình dữ liệu, luồng xử lý, lưu trữ và ranh giới dữ liệu gửi AI; đã được nhóm thống nhất và merge qua [PR #28](https://github.com/hnaht277/hcmus-graduation-k23/pull/28).

Thiết kế gồm **6 component logic: một CLI và năm component nghiệp vụ**, có thể tổ chức bằng hàm/lớp trong cùng chương trình; không yêu cầu sáu dịch vụ riêng. MVP lưu đề trên Git, lưu kết quả bằng JSON/log/CSV, gọi API AI và chạy Foundry/Slither trong Docker.

| Component | Trách nhiệm | Đầu vào → đầu ra chính |
| ----------------------- | ------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------- |
| S01 — CLI | Nhận lệnh, điều phối và hiển thị kết quả/lỗi. | Lệnh và tham số → kết quả, tiến độ, đường dẫn artifact. |
| S02 — Kho đề | Đọc, kiểm tra, lọc và cấp dữ liệu đề theo đúng nơi sử dụng. | Package và revision trên Git → code/mô tả và metadata chỉ gồm `task_id`, `status`, `task_commit` cho S04; đáp án cấp riêng cho S05. |
| S03 — Bộ kiểm chứng | Gọi Foundry trong Docker, ghi kết quả từng test và phiên bản đề/môi trường. | Package và test → `result.json`, `forge.log`; reviewer quyết định trạng thái đề. |
| S04 — Bộ chạy đánh giá | Kiểm tra điều kiện chạy, đóng gói input, điều phối AI/Slither, số lượt, retry/quota. | Code/mô tả, metadata được phép, xác nhận `input_review_evidence`, prompt/cấu hình → snapshot/hash, output gốc, metadata/attempts và log. |
| S05 — Bộ chấm và review | Đọc output, đối chiếu đáp án, ghi kết quả chấm và kết luận của người review. | Output, trạng thái lượt, code/đáp án theo revision → findings, TP/FP/FN, danh sách chờ review và lịch sử chấm. |
| S06 — Báo cáo | Tổng hợp kết quả đã lưu, xem chi tiết, so AI với Slither. | Kết quả chấm/review và metadata → bảng terminal/CSV và các chỉ số theo mức khó/loại lỗi/severity. |

Luồng chính: CLI → kho đề → kiểm chứng → chạy AI/Slither → chấm/review → báo cáo. S04 chỉ nhận phần dữ liệu được phép; đáp án cấp riêng cho S05. Chỉ chạy đề `official` có bằng chứng pass được người chạy xác nhận còn hiệu lực theo [MVP mục 7.5](../../docs/architecture/mvp-specification.md#75-kết-quả-kiểm-chứng), giữ snapshot đầu vào/output gốc để truy vết và chấm lại. Kiến trúc đối chiếu ERD của My, đặc tả MVP của Khang và activity/sequence của Quang để thống nhất luồng dữ liệu; không coi sơ đồ là bằng chứng các chức năng đã triển khai.

### 3.2. Phạm vi MVP, actor, use case và input/output — Khang

MVP là phần lõi chạy bằng CLI: nhập và kiểm chứng đề, cho một model AI cấu hình sẵn và Slither giải đề, chấm theo luật chấm v1, xuất kết quả theo mức độ khó có so với Slither. Thầy đã xác nhận giai đoạn này chỉ cần script chạy được; web và dashboard làm ở T4, dùng lại phần lõi và dữ liệu của MVP.

| Module | Trong MVP | Sau MVP |
| ------------ | ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| Kho mẫu lỗi | Nhập đề theo quy ước, kiểm tra cấu trúc và schema, lọc theo mức độ khó, loại lỗi, severity | Giao diện web xem code, đáp án, test (T4) |
| Bộ cấy lỗi | Không có | Toàn bộ (T3) |
| Bộ kiểm chứng | Chạy `exploit_test` bằng Foundry trong Docker, lưu kết quả và log | Kiểm chứng đề Mức 4 có Foundry project riêng |
| Bộ đánh giá | Chế độ hỏi một lần, một model cố định, 3–5 lượt/đề, chạy Slither, ghi token và chi phí, tự ghép cặp, hàng chờ rà soát | Chọn model, nhập API key, đặt ngân sách; nhiều model; chế độ agent |
| Báo cáo | Điểm theo lượt, đề, mức độ khó, severity; so với Slither; xuất CSV và bảng trên terminal | Dashboard web, xuất PDF, chế độ luyện tập |

Ngoài ra MVP chỉ nhận đề một file `task.sol` (Mức 1–3), đọc kho đề từ `benchmark/` trên `dev` mà không ghi ngược, dùng nội bộ nên chưa có đăng nhập.

**Actor:** nghiên cứu viên và đội audit là actor chính; người quản lý kho đề (thành viên nhóm) soạn, kiểm chứng và review đề; nhà cung cấp AI và Foundry/Slither là hệ thống ngoài; người học nằm ngoài MVP.

**Use case:** 5 UC, chia giống use case của My ở mục 3.3 và đặt theo việc người dùng làm; các bước bên trong như chạy Slither hay chấm tự động nằm trong luồng chính, không tách thành UC riêng.

| UC | Tên | Actor | Nội dung chính |
| ----- | ---------------------------------------- | ------------------------------------------------ | ----------------------------------------------------------------------------------------------------------- |
| UC-01 | Kiểm tra và kiểm chứng đề | Người quản lý kho đề | Kiểm tra cấu trúc, schema, lỗi lộ đề dễ thấy; chạy test Foundry chứng minh lỗi có thật; lưu bản ghi kiểm chứng |
| UC-02 | Xem đề và kết quả kiểm chứng | Nghiên cứu viên, đội audit, người quản lý kho đề | Lọc và xem đề, đáp án, test, kết quả kiểm chứng |
| UC-03 | Chạy AI và Slither giải đề, chấm điểm | Nghiên cứu viên | Gửi đề cho model 3–5 lượt, chạy Slither trên cùng `task.sol`, tự ghép cặp theo luật chấm, đưa cảnh báo chưa rõ vào hàng chờ rà soát |
| UC-04 | Review thủ công kết quả | Nghiên cứu viên, người quản lý kho đề | Chốt từng cảnh báo trong hàng chờ rà soát, của cả AI và Slither |
| UC-05 | Xem báo cáo, so sánh model, xuất CSV/PDF | Nghiên cứu viên, đội audit | Xem điểm theo lượt, đề, mức độ khó, severity; so với Slither; xuất CSV (PDF sau MVP) |

"Kho đề" là các đề `official` có bằng chứng kiểm chứng pass được người chạy xác nhận còn hiệu lực; đề đã merge vào `dev` chưa chắc đã ở trong kho đề. Kiểm chứng yêu cầu tấn công thành công trên `task.sol`. Slither giữ cảnh báo mọi mức như AI: High/Medium vào điểm chính, Low/Informational vào hàng chờ rà soát.

**Đầu vào:**

- Package đề theo mục 1.2: `task.sol` và `description.md` gửi AI; `answer_key.json` dùng để lọc, thống kê, chấm; `reference/` dùng để kiểm chứng và cho người xem.
- Cấu hình lượt chạy nằm trong file cấu hình của hệ thống, theo quy trình pilot ở mục 3.5 (`gemini-3.8-flash`, thinking MEDIUM, 8192 output token, timeout 120 giây, prompt `0.1.0`, 3 lượt/đề, chỉ Free Tier), thêm danh sách `task_id`, `batch_id` và tên thư mục model. API key đặt trong biến môi trường, không ghi vào file cấu hình hay repo.
- Mỗi lượt AI chỉ nhận prompt chuẩn hóa, mô tả chức năng và nội dung `task.sol` trong một thông điệp, gửi bằng request mới không kèm lịch sử.

**Đầu ra:**

- Kết quả kiểm chứng lưu riêng tại `results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/` gồm `result.json` và `forge.log`, tách khỏi `status` của đề ([PR #26](https://github.com/hnaht277/hcmus-graduation-k23/pull/26)). Chạy lại tạo bản ghi mới, không ghi đè. Đề `official` từ trước được tạm chấp nhận bằng chứng trong notes/PR; trước mỗi đợt, người chạy xác nhận bằng chứng còn hiệu lực theo MVP mục 7.5.
- Phản hồi AI là JSON có mảng `findings`, lưu nguyên văn; mỗi lượt có thư mục riêng gồm input, output gốc, metadata và log theo quy trình pilot.
- Kết quả chấm theo cột của CSV chung: `task_id`, `model`, `run_number`, `vuln_type`, `contract`, `function`, `line`, `result`, `reason`, `reviewer`. Lượt hỏng có một dòng trạng thái và một dòng `FN` cho mỗi lỗi High/Medium.
- Báo cáo tổng hợp chia theo mức độ khó, loại lỗi và severity, luôn ghi số đếm kèm phần trăm; có độ ổn định, báo nhầm, lượt hỏng, chi phí và AI đặt cạnh Slither.

**Trạng thái:** [PR #18](https://github.com/hnaht277/hcmus-graduation-k23/pull/18) (bản đầu) merge ngày 06/12, [PR #26](https://github.com/hnaht277/hcmus-graduation-k23/pull/26) (lưu kết quả kiểm chứng) merge ngày 12/12. [PR #33](https://github.com/hnaht277/hcmus-graduation-k23/pull/33) sửa theo review của My ([issue #31](https://github.com/hnaht277/hcmus-graduation-k23/issues/31)): chia lại use case, định nghĩa kho đề, quy tắc cảnh báo Slither; My approve ngày 14/12, merge ngày 15/12. SCRUM-35 đang **In Review**.

**Việc còn lại:** chuyển SCRUM-35 sang Done; gỡ nhãn dự thảo và ký hiệu `[ĐX]` khỏi đặc tả như các tài liệu đã chốt; schema đáp án chưa có giá trị `found_by` cho lỗi thật do Slither tìm ra (tạm ghi tác giả và ghi chú trong `notes.md`).

Nguồn: [đặc tả MVP](../../docs/architecture/mvp-specification.md), [SCRUM-35 - Đặc tả MVP và input/output](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-35).

### 3.3. ERD và use case theo actor — My

**ERD** vẽ ở mức **conceptual** (crow's foot): entity, attribute, chỉ PK, chưa có FK (để bước logical design). Gồm 13 entity, chia 4 cụm theo luồng **Đề → Lượt chạy → Cảnh báo → Dòng chấm**:

| Cụm | Entity | Quan hệ chính |
| -------------- | ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1. Kho đề | `Task`, `TaskFile`, `Vulnerability`, `VulnType` | `Task` gồm 1..N `TaskFile` và 1..N `Vulnerability`; mỗi `Vulnerability` thuộc 1 `VulnType`; đề gốc có 0..N biến thể (`Task` – `Task`) |
| 1b. Kiểm chứng | `Verification`, `VerificationTest` | `Task` có 0..N `Verification`, mỗi lần chạy là bản ghi mới gắn với `task_commit`; mỗi test ứng với `exploit_test` của 1 lỗi |
| 2. Chạy | `Evaluator`, `EvaluationJob`, `Run`, `RunStep` | `Evaluator` (model AI hoặc Slither) tham gia 0..N đợt; mỗi đợt gồm 1..N `Run`, mỗi `Run` giải 1 `Task`; `RunStep` chỉ cho chế độ agent |
| 3. Chấm | `Finding`, `MatchResult`, `ManualReview` | `Run` đọc ra 0..N `Finding`; `MatchResult` là một dòng chấm TP/FP/FN đối chiếu `Finding` với `Vulnerability`; mỗi `Finding` có tối đa 1 `ManualReview` |

**Ánh xạ quy ước v1 và góp ý của thầy:**

- attribute của `Task`, `Vulnerability` lấy từ `answer_key.json`; `VulnType` là bảng 17 mã loại lỗi; `status` theo mục 3.6 của schema.
- Các entity tối thiểu thầy yêu cầu đều có: Đề → `Task` (+ `TaskFile`), Đáp án → `Vulnerability`, Model → `Evaluator`, Lần chạy → `Run`, Câu trả lời của AI → `Run.raw_output` + `Finding`, Kết quả chấm → `MatchResult`.

**Use case** là use case hệ thống, bao gồm 3 actor: người ra đề , nghiên cứu viên, đội audit.

| Use case | Người ra đề | Nghiên cứu viên | Đội audit | MVP |
| ---------------------------------------- | :---------: | :-------------: | :-------: | --------------------- |
| Kiểm tra và kiểm chứng đề | ✓ |  |  | Có |
| Review thủ công kết quả | ✓ | ✓ |  | Có |
| Xem đề và kết quả kiểm chứng | ✓ | ✓ | ✓ | Có |
| Chạy AI và Slither giải đề, chấm điểm |  | ✓ |  | Có (chế độ agent: T5) |
| Xem báo cáo, so sánh model, xuất CSV/PDF |  | ✓ | ✓ | Có (PDF: T5) |
| Cấy lỗi theo mẫu | ✓ |  |  | Sau MVP (T3) |
| Nhập API key / thêm model riêng |  | ✓ | ✓ | Sau MVP |

Luồng phụ (hết ngân sách/quota, sai định dạng, không phản hồi) ghi trong mô tả use case, không vẽ thành use case riêng. Hệ thống không tự đổi `status` của đề: bản ghi kiểm chứng do máy tạo, `status` do người review đổi trên Git.

**Điểm còn mở:** `RunStep` chờ xác nhận (O6, chế độ agent); FK và cách lưu attribute `json` chốt ở bước logical design.

Nguồn: [ERD](../../docs/erd-usecase/ERD-diagram.md), [hình ERD](../../docs/erd-usecase/ERD.png), [use case](../../docs/erd-usecase/use-case.md), [hình use case](../../docs/erd-usecase/useCase.png).

### 3.4. Luồng đánh giá và chấm — Quang

Đã soạn [activity diagram](../../docs/evaluation/scoring-workflow.md#1-sơ-đồ-hoạt-động-activity-diagram), [sequence diagram](../../docs/evaluation/scoring-workflow.md#2-sơ-đồ-tuần-tự-sequence-diagram) và mô tả năm bước bàn giao; đối chiếu với [quy trình chạy](../../docs/evaluation/execution-protocol.md). Đây là tài liệu thiết kế, chưa phải bằng chứng runner/parser/bộ chấm đã được triển khai.

| Bước                               | Bàn giao chính                                                                                                                                                            |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Kiểm chứng và xác nhận hiệu lực | Người chạy xem bằng chứng pass, đối chiếu thay đổi theo MVP mục 7.5; kiểm chứng lại khi cần. Reviewer quyết định `status` trên Git.                                       |
| 2. Kiểm tra đề sạch                | Chỉ đề `official`, đủ bằng chứng còn hiệu lực và đạt checklist không lộ đề được đóng gói snapshot, prompt, mô tả, hash và ghi nhận kiểm tra đầu vào.                      |
| 3. Chạy AI và Slither              | Hai nhánh dùng cùng snapshot; lưu output gốc, metadata, phiên bản và nhật ký. Pilot AI có 3 lượt độc lập/đề, Slither một lượt/đề.                                         |
| 4. Parser                          | Giữ nguyên phản hồi gốc, lưu `findings` chuẩn hóa riêng và trạng thái định dạng trước khi chuyển sang bộ chấm.                                                            |
| 5. Chấm, review, báo cáo           | Đối chiếu đáp án, chuyển `pending_review` cho người rà soát, cập nhật kết quả và xuất CSV/chỉ số; sửa đáp án thì chấm lại mọi phản hồi đã lưu của đề theo cùng phiên bản. |

Activity diagram thể hiện vòng lượt chạy, nhánh `invalid_format` (có nội dung nhưng sai định dạng) và `no_response` sau tối đa 3 lần thử lại bằng request mới, cùng `run_number` và cấu hình; cả hai sinh `FN` cho lỗi High/Medium và tính lượt hỏng. Hết ngân sách/quota thì dừng gửi, ghi đề/lượt chưa chạy vào `batch-log.md`, đánh dấu đợt `incomplete`; không sinh kết quả chấm cho lượt chưa gửi.

Sequence diagram thể hiện AI chạy song song Slither, lưu output → parser → chấm → manual review → CSV. Slither lỗi biên dịch/thực thi hoặc output không đọc được thì lưu lỗi và để phần kết quả chưa hoàn tất, không thay bằng findings rỗng hoặc `FN`. Bằng chứng kiểm chứng và quy trình xác nhận trước đợt chạy theo [MVP mục 7.5](../../docs/architecture/mvp-specification.md#75-kết-quả-kiểm-chứng).

**Trạng thái:** bản đầu do Quang bổ sung tại [`0ac560d`](https://github.com/hnaht277/hcmus-graduation-k23/commit/0ac560d8886d058cbf59d6d1b01074baf76513e3); bản trên `origin/documentation` `1d689d2` đã có cập nhật kiến trúc/quy trình trong [PR #28](https://github.com/hnaht277/hcmus-graduation-k23/pull/28), merge ngày 15/12/2026 (giờ Việt Nam). Luồng chấm đã được các thành viên duyệt cùng luật chấm; đây vẫn là thiết kế, chưa phải bằng chứng đã triển khai.

Nguồn: [activity/sequence diagram](../../docs/evaluation/scoring-workflow.md).

### 3.5. Ràng buộc không lộ đề và prompt chuẩn hóa — Thanh

Theo [checklist](../../docs/benchmark-description/input-disclosure-checklist.md) và mục 8–9 của đặc tả MVP, AI chỉ nhận prompt chung, code đã làm sạch và 2–3 câu mô tả chức năng. Không gửi đáp án, test, bản sửa, comment, tên/đường dẫn gợi ý lỗi, difficulty/severity, báo cáo Slither hoặc phản hồi các lượt trước. Mỗi lượt là request mới; cùng đề dùng cùng snapshot, lưu hash để đối chiếu. Đáp án chỉ phục vụ bộ chấm/review, API key không xuất hiện trong payload nghiệp vụ hay hồ sơ lưu.

Đã chuẩn bị [prompt tiếng Anh](../../docs/evaluation/evaluation-prompt.md) phiên bản `scrum-19-prompt-0.1.0`, [quy trình pilot](../../docs/evaluation/execution-protocol.md) hiện phiên bản `scrum-19-protocol-0.4.0`, [mẫu metadata](../../docs/evaluation/run-metadata-template.json) và [checklist bàn giao](../../docs/evaluation/evaluation-readiness-checklist.md). Prompt yêu cầu một JSON có mảng `findings`, mỗi phát hiện nêu loại lỗi, contract, hàm, dòng, severity và mô tả; không đưa đáp án hay tiêu chí ghép ±2 dòng vào prompt.

Quy trình quy định cách xác nhận bằng chứng kiểm chứng, lưu output Slither gốc và findings chuẩn hóa, xử lý lỗi và ghi trạng thái từng lượt.

Cấu hình pilot: `gemini-3.8-flash`, thinking MEDIUM, tối đa 8192 output token, timeout 120 giây, 3 lượt độc lập/đề, chỉ Free Tier. Người chạy kiểm tra quyền truy cập/quota và ghi phiên bản, cấu hình thực tế trong metadata.

**Thử API:** ngày 05/12/2026, Thanh chạy trên mẫu Counter riêng theo protocol `0.2.0`, nhận `{"findings":[]}`, tổng 840 token; một lần thử trước trả 503. Đã kiểm tra đường đi API và JSON rỗng, chưa chạy benchmark.

Nhóm đã chốt prompt `0.1.0`, protocol `0.4.0`, mẫu metadata và checklist bàn giao.

## 4. Khó khăn và đề xuất tiếp theo

| Thành viên | Khó khăn / ảnh hưởng | Đề xuất / bước tiếp theo |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Khang | Bằng chứng kiểm chứng ban đầu gắn với đúng commit của đề, nhưng squash merge và force push làm đổi commit ID, nên đề đã `official` có thể bị coi là mất kiểm chứng dù code và test không đổi. | Nhóm chọn xác nhận thủ công trước mỗi đợt theo MVP mục 7.5, chỉ chạy lại khi có thay đổi ảnh hưởng. Khi có runner thì ghi `result.json` và `forge.log` tự động cho mọi lần kiểm chứng. |
| Khang | Đặc tả MVP, ERD/use case, kiến trúc và luồng chấm viết song song nên lệch nhau: số use case (7 so với 5), cách lọc cảnh báo Slither, điều kiện để đề được chạy. Mỗi lần sửa phải dò nhiều tài liệu. | Đã sửa đặc tả theo use case của My và quy trình xác nhận ở mục 7.5 (PR #33). Mỗi quy tắc chỉ nên có một tài liệu gốc, các tài liệu khác dẫn link thay vì chép lại; reviewer kiểm tra các link liên quan khi duyệt PR. |
| Khang | Ranh giới mức khó chưa rõ với đề cần vài lệnh gọi tạo trạng thái trước khi khai thác (L1-008, L2-001, L2-004): dễ bị xếp lên Mức 3. | Tạm áp dụng một cách hiểu chung: lệnh gọi chỉ để tạo trạng thái không làm tăng mức, lỗi vẫn gọn trong một hàm. Chốt lại sau khi thầy trả lời câu hỏi "Ranh giới Mức 2" ở mục 5. |
| Quang      | Quy tắc xác định khi nào bằng chứng kiểm chứng còn hiệu lực chưa rõ từ đầu: chưa phân biệt thay đổi ảnh hưởng test (code, test, cấu hình, thư viện) với thay đổi chỉ ở ghi chú/trạng thái sau review, nên dễ chạy lại Docker không cần thiết hoặc dùng nhầm bằng chứng cũ. | Trước mỗi đợt đánh giá, người chạy đối chiếu bản đã kiểm chứng với bản hiện tại, ghi kết luận và chỉ chạy lại khi có thay đổi ảnh hưởng hoặc chưa đủ bằng chứng để xác nhận hiệu lực. |
| Quang      | CSV chấm thiếu cột `contract`, nên đề nhiều contract (Mức 3–4) không phân biệt được các hàm trùng tên.                                                                                                                                                                     | Đã bổ sung cột `contract`; rà lại luật khớp vị trí khi có đề Mức 3–4.                                                                                                                 |
| Thanh | Hồ sơ chuẩn bị prompt/quy trình Gemini ghi rào cản Paid với Neon và lỗi 503 với Hydrogen; lần thử API trên mẫu riêng chưa đủ đại diện cho bộ đề. | Dùng cấu hình được nhóm duyệt, kiểm tra quota/quyền truy cập trên từng project; ghi lỗi và phiên bản thực chạy, không thay kết quả benchmark bằng smoke test. |
| Thanh | Một số chi tiết lưu findings, lịch sử chấm và trạng thái đợt cần cụ thể hóa khi triển khai. | Dùng bộ kiến trúc đã chốt làm cơ sở, bổ sung hợp đồng dữ liệu khi viết runner/parser. |

## 5. Câu hỏi cần thầy xác nhận

| Câu hỏi | Kết luận từ câu trả lời của giảng viên |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------- |
| **Ranh giới Mức 2:** giữ nguyên logic nghiệp vụ hay được đổi logic miễn cùng loại lỗi? ( `level-2-boundary.md`) |  |
| **Lưu trữ sau MVP:** hiện MVP lưu đề trên Git và dùng commit để truy vết. Đổi `status` hoặc squash/rebase không tự làm mất hiệu lực kiểm chứng; người chạy xác nhận bằng chứng còn áp dụng theo [MVP mục 7.5](../../docs/architecture/mvp-specification.md#75-kết-quả-kiểm-chứng), không xác minh được thì chạy lại. Sau MVP, có nên giữ quy trình soạn/review trên Git và nhập đề `official` vào DB với phiên bản tăng khi nội dung đổi? |  |
| **[Câu hỏi bổ sung của từng thành viên]** |  |

## 6. Minh chứng GitHub/Jira và tiến độ

Trạng thái Jira ngày 15/12/2026; minh chứng đóng góp theo từng thành viên:

| Thành viên | Phạm vi / ticket | Trạng thái và minh chứng |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| My | [SCRUM-15 — Schema đáp án và ma trận nghiêm trọng](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-15) | Done; nội dung tại mục 1.1. Commit trực tiếp trên `documentation`, [`20b969f`](https://github.com/hnaht277/hcmus-graduation-k23/commit/20b969f) (điều kiện chuyển trạng thái). |
| My | [SCRUM-20 — Chuyển Lab 1](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-20), [SCRUM-26 — Chuyển TeamWallet](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-26), [SCRUM-32 — Soạn đề Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-32) | Done; PR #5, #6, #17, #25; notes, review và kiểm chứng từng đề tại mục 2.2. |
| My | [SCRUM-45 — Review Lab 2, Lab 5, ClubFund](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-45), [SCRUM-49 — Review đề Mức 2 của Thanh](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-49) | Done; PR #12, review PR #20; kết quả tại mục 2.3. Review hoàn tất ngày 09/12. |
| My | [SCRUM-43 — ERD và use case](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-43) | Done; PR #23, nội dung tại mục 3.3. |
| My | [SCRUM-44 — Nội dung báo cáo thầy và phần của My trong biểu mẫu](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-44) | Done; nội dung báo cáo của My tại [`12930a6`](https://github.com/hnaht277/hcmus-graduation-k23/commit/12930a6). |
| My | [SCRUM-40 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-40) | To Do; chưa triển khai trong kỳ này, kế hoạch tại mục 7. |
| Khang | [SCRUM-16 - Quy ước đặt tên và cấu trúc kho đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-16) | Done; [PR #3](https://github.com/hnaht277/hcmus-graduation-k23/pull/3), commit [`ebadac7`](https://github.com/hnaht277/hcmus-graduation-k23/commit/ebadac7), [`2335106`](https://github.com/hnaht277/hcmus-graduation-k23/commit/2335106) trên `documentation`; nội dung tại mục 1.2. |
| Khang | [SCRUM-25 - Chuyển ClubFund](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-25), [SCRUM-21 - Chuyển Lab 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-21), [SCRUM-24 - Chuyển Lab 5](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-24) | Done; PR #4, #9, #10, #11; My review qua [PR #12](https://github.com/hnaht277/hcmus-graduation-k23/pull/12); notes và kiểm chứng từng đề tại mục 2.2. |
| Khang | [SCRUM-29 - Soạn đề Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-29) | Done; [PR #21](https://github.com/hnaht277/hcmus-graduation-k23/pull/21) (L2-004), Quang review qua [PR #24](https://github.com/hnaht277/hcmus-graduation-k23/pull/24); nội dung tại mục 2.2. |
| Khang | [SCRUM-46 - Review Lab 3, EquipmentRental](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-46), [SCRUM-50 - Review đề Mức 2 của My](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-50) | Done; [PR #13](https://github.com/hnaht277/hcmus-graduation-k23/pull/13), [PR #19](https://github.com/hnaht277/hcmus-graduation-k23/pull/19), review [PR #25](https://github.com/hnaht277/hcmus-graduation-k23/pull/25); kết quả tại mục 2.3. |
| Khang | [SCRUM-35 - Đặc tả MVP và input/output](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-35) | In Review; [PR #18](https://github.com/hnaht277/hcmus-graduation-k23/pull/18), [PR #26](https://github.com/hnaht277/hcmus-graduation-k23/pull/26), [PR #33](https://github.com/hnaht277/hcmus-graduation-k23/pull/33) đã merge; nội dung tại mục 3.2. |
| Khang | [SCRUM-37 - Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-37) | To Do; chưa triển khai trong kỳ này, kế hoạch tại mục 7. |
| Quang      | [SCRUM-17 — Luật chấm](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-17)                                                                                                                                                                                                                        | **Done**; nội dung tại mục 1.3, 3.4. Commit `0ac560d` (luồng chấm), [PR #27](https://github.com/hnaht277/hcmus-graduation-k23/pull/27), [PR #34](https://github.com/hnaht277/hcmus-graduation-k23/pull/34).                                              |
| Quang      | [SCRUM-22 — L1-003](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-22), [SCRUM-31 — Đề L2-005](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-31)                                                                                                                                       | **Done**; commit `5260a31` (L2-001), [PR #22](https://github.com/hnaht277/hcmus-graduation-k23/pull/22); notes, review và kiểm chứng từng đề tại mục 2.2.                                                                                                |
| Quang      | [SCRUM-33 — Review đề Thanh](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-33)                                                                                                                                                                                                                  | **Done**; [PR #14](https://github.com/hnaht277/hcmus-graduation-k23/pull/14), [PR #16](https://github.com/hnaht277/hcmus-graduation-k23/pull/16); kết quả review L1-005, L1-006 tại mục 2.3.                                                             |
| Quang      | Review L2-004 thuộc [SCRUM-29 — Đề L2-004 của Khang](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-29) (Quang là reviewer)                                                                                                                                                                      | [PR #24](https://github.com/hnaht277/hcmus-graduation-k23/pull/24); kết quả review tại mục 2.3.                                                                                                                                                          |
| Quang      | [SCRUM-39 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-39)                                                                                                                                                                                                              | To Do; chưa triển khai trong kỳ này, kế hoạch tại mục 7.                                                                                                                                                                                                 |
| Quang      | [SCRUM-41 — Chia đề và tổng hợp Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-41)                                                                                                                                                                                                       | To Do; chưa triển khai trong kỳ này, kế hoạch tại mục 7.                                                                                                                                                                                                 |
| Thanh | [SCRUM-18 — Template mô tả đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18), [SCRUM-19 — Prompt và quy trình Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19) | Done; bộ template, prompt và quy trình đã được nhóm chốt. [Commit prompt/protocol](https://github.com/hnaht277/hcmus-graduation-k23/commit/793d0b6), [bổ sung revision](https://github.com/hnaht277/hcmus-graduation-k23/commit/aea0e7c); nội dung tại mục 1.4, 3.5. |
| Thanh | [SCRUM-23 — Chuyển đề RewardPool](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23), [SCRUM-28 — Chuyển đề EventTickets](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28), [SCRUM-30 — Soạn đề CredentialRegistry Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30) | Done; notes, review và kiểm chứng từng đề tại mục 2.2. |
| Thanh | [SCRUM-48 — Review Lab 1 và TeamWallet](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-48), [SCRUM-52 — Review QuestBoard](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-52) | Done; kết quả review tại mục 2.3. Thanh xác nhận review L2-005 đã hoàn tất và đã merge. |
| Thanh | [SCRUM-36 — Kiến trúc hệ thống](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36) | Done; [PR #28](https://github.com/hnaht277/hcmus-graduation-k23/pull/28) đã merge, nội dung tại mục 3.1. |
| Thanh | [SCRUM-38 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-38) | To Do; chưa triển khai benchmark trong kỳ này, kế hoạch tại mục 7. |
| Thanh | [SCRUM-42 — Báo cáo nghiệm thu sprint](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-42) | Done; [PR #29](https://github.com/hnaht277/hcmus-graduation-k23/pull/29) bổ sung biểu mẫu và phần Thanh. Khang, Quang tiếp tục điền phần được giao trước buổi trình bày. |

**Tiến độ phần Thanh:** 10 ticket gồm **9 Done và 1 To Do (SCRUM-38)**, trong đó có 8 task và 2 subtask review.

Nguồn: [danh sách ticket của Thanh trên Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-18%2CSCRUM-19%2CSCRUM-23%2CSCRUM-28%2CSCRUM-30%2CSCRUM-36%2CSCRUM-38%2CSCRUM-42%2CSCRUM-48%2CSCRUM-52%29).

**Tiến độ phần Khang:** 9 ticket gồm **7 Done, 1 In Review (SCRUM-35) và 1 To Do (SCRUM-37)**, trong đó có 7 task và 2 subtask review.

Nguồn: [danh sách ticket của Khang trên Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-16%2CSCRUM-21%2CSCRUM-24%2CSCRUM-25%2CSCRUM-29%2CSCRUM-35%2CSCRUM-37%2CSCRUM-46%2CSCRUM-50%29).

**[Thanh bổ sung tiến độ toàn nhóm sau khi Khang và Quang điền: số task/subtask theo trạng thái và bản xuất Jira tại thời điểm chốt báo cáo.]**

## 7. Mục tiêu giai đoạn kế tiếp — Chạy và chấm Gemini pilot

- **Tình trạng:** chưa chạy/chấm benchmark Gemini trong kỳ này; lý do ở mục 0. Lần thử API ở mục 3.5 chỉ là chuẩn bị, không phải kết quả benchmark.
- **Kế hoạch:** 13 đề `official` chia cho 4 người (3–4 đề/người), không chạy/chấm đề mình soạn hoặc chuyển; mỗi đề 3 lượt, tổng 39 lượt; chạy theo [quy trình pilot](../../docs/evaluation/execution-protocol.md).
- **Phụ trách:** mỗi người chạy/chấm phần được phân (SCRUM-37 đến SCRUM-40); Quang chia đề và tổng hợp kết quả ([SCRUM-41](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-41)).
