# Báo cáo nghiệm thu sprint — Benchmark Dataset and Initial Evaluation

| Thông tin | Nội dung |
| --- | --- |
| Đề tài | Nền tảng đánh giá AI kiểm định bảo mật Smart Contract theo thang độ khó |
| Nhóm | My, Khang, Quang, Thanh |
| Ticket | [SCRUM-42 — Báo cáo nghiệm thu sprint](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-42) |
| Trạng thái báo cáo | **Dự thảo — Thanh đã điền phần của mình; chờ các thành viên bổ sung và nhóm review** |
| Kỳ kế hoạch gốc | 23/11–06/12/2026; biểu mẫu dự kiến trước 04/12, báo cáo dự kiến trước 06/12 |
| Kỳ tổng hợp theo dàn ý mới | 23/11–13/12/2026; My xác nhận kỳ chính thức trước khi trình bày |
| Ngày cập nhật bản nháp | 13/12/2026 |
| Ngày họp với thầy | **[My điền: lịch thầy xác nhận]** |
| Người tạo biểu mẫu | Thanh |
| Người điền nội dung | Mỗi thành viên điền phần được giao bên dưới |
| Người soạn nội dung trình bày và báo cáo với thầy | My, theo [phân công mục 5](phan_cong.md#5-sau-khi-hoàn-thành-2-tuần--họp-với-thầy) |

## Hướng dẫn điền và nguồn đối chiếu

Biểu mẫu dựa trên [dàn ý report.md](report.md), [phân công](phan_cong.md), [biên bản 22/11](Meeting_22_11_2026.md) và yêu cầu báo cáo nghiệm thu sprint. Bổ sung minh chứng GitHub/Jira và kế hoạch Gemini ở cuối báo cáo. Theo góp ý review PR, Gemini chưa triển khai trong kỳ này nên được ghi là mục tiêu giai đoạn kế tiếp; yêu cầu ban đầu và phần chưa đạt vẫn được giữ để đối chiếu. Đây là mẫu nhóm, chưa xác nhận có biểu mẫu bắt buộc của khoa/thầy; **My kiểm tra trước khi chốt**.

**Quy trình chốt biểu mẫu:** cả nhóm review cấu trúc, phân công và nội dung cần điền trong PR template. Sau khi thống nhất và merge vào `documentation`, mỗi thành viên lấy bản mới rồi bổ sung phần còn thiếu của mình qua các PR tiếp theo. Thanh bổ sung tổng hợp tiến độ kỳ này; kết quả Gemini được cập nhật ở báo cáo giai đoạn tiếp theo sau khi thực hiện. Việc merge template chưa đồng nghĩa báo cáo đã hoàn chỉnh hoặc công việc báo cáo nghiệm thu đã hoàn tất.

- Thay các ô **[Tên điền: …]** bằng nội dung và minh chứng thực tế. Không có kết quả thì ghi rõ chưa thực hiện/chưa có dữ liệu, nguyên nhân và bước tiếp theo; không điền số 0 thay cho dữ liệu chưa được xác minh.
- Phân biệt: đã có tài liệu, đã triển khai, đã kiểm thử và đã được duyệt. Jira Done được ghi theo Jira, không tự thay thế bản ghi duyệt tài liệu.
- Gắn link repo/PR/commit, review và log phù hợp. Nguồn khác branch dùng link GitHub; trước khi họp, chốt commit dùng để báo cáo.
- Phần Thanh được điền từ tài liệu và Jira đọc ngày 13/12/2026. Kết quả test dưới đây là **trích hồ sơ đã ghi**, không phải lượt test mới khi lập báo cáo.

| Nguồn đã đối chiếu | Phiên bản |
| --- | --- |
| Tài liệu chung, branch `documentation` | [`12930a6`](https://github.com/hnaht277/hcmus-graduation-k23/tree/12930a61f5fc88b5440f9e067fedc9f1189e9b31) |
| Kho đề, branch `dev` có sẵn tại máy | [`723634a`](https://github.com/hnaht277/hcmus-graduation-k23/tree/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark) |
| Kiến trúc, branch `docs/SCRUM-36-initial-system-architecture` | [`0ab2df2`](https://github.com/hnaht277/hcmus-graduation-k23/tree/0ab2df2ecdf27632b7eaf828f952391a44dcb90d/docs/architecture) |

Các commit trên là snapshot local đã đọc, chưa xác nhận đồng bộ mới nhất với remote. Phân công kiến trúc trong báo cáo đã được cập nhật theo xác nhận của Thanh ngày 13/12/2026: Thanh phụ trách tổng quan/component (SCRUM-36), Khang phụ trách đặc tả MVP/input/output (SCRUM-35). Phân công này thay cho hai tên bị đảo ở mục 3 của `report.md`; không thay đổi nội dung file nguồn hoặc phân công Jira.

## 0. Mục tiêu và kết quả tổng quan

**Phụ trách tổng hợp: My.** Các thành viên cung cấp kết quả và minh chứng ở phần tương ứng.

| Mục tiêu theo phân công | Kết quả kỳ vọng | Kết quả thực tế và minh chứng | Kết luận |
| --- | --- | --- | --- |
| Chuẩn hóa quy ước bộ đề | Schema đáp án, severity, đặt tên, luật chấm, template mô tả | **[My tổng hợp mục 1]** | **[My điền]** |
| Chuyển bài cũ | 5 lab + 4 bài cuối → 9 đề | **[Cả nhóm điền mục 2; My tổng hợp]** | **[My điền]** |
| Đặc tả kiến trúc sơ khởi | Component, ERD/use case, luồng đánh giá, input/output | **[My tổng hợp mục 3]** | **[My điền]** |
| Soạn đề mới Mức 1–2 | 4–8 đề mới, tối thiểu 1 đề Mức 2/người; tổng kho 13–17 đề | **[Cả nhóm điền mục 2; My tổng hợp]** | **[My điền]** |
| Chạy thử Gemini và chấm | Theo pilot: 3 lượt/đề; kế hoạch 13 đề tương ứng 39 lượt | Chưa triển khai benchmark trong kỳ này, theo xác nhận của Quang tại review PR; kế hoạch thực hiện ở mục 8. Việc thử API trên mẫu riêng ở mục 3.5 không tính là benchmark. | Chưa đạt trong kỳ; chuyển mục tiêu sang giai đoạn kế tiếp |
| Chuẩn bị nghiệm thu | Biểu mẫu, nội dung đã điền và trình bày với thầy | Có bản nháp biểu mẫu này, phần Thanh đã điền; chờ phần các thành viên và lịch họp | Chưa hoàn tất báo cáo nhóm |
| Quản lý dự án | GitHub và Jira có minh chứng đóng góp từng thành viên | **[Cả nhóm điền mục 6; Thanh tổng hợp tiến độ]** | **[Thanh bổ sung sau khi đủ minh chứng]** |

## 1. Quy ước benchmark v1

### 1.1. Schema đáp án và ma trận nghiêm trọng — My

**[My điền: cấu trúc `answer_key.json`, các trường bắt buộc, trạng thái đề, cách tính impact × likelihood, ví dụ và kết quả review/duyệt v1.]**

Nguồn: [schema và ma trận](../../docs/benchmark-conventions/answer-schema-and-severity-matrix.md), [JSON Schema](../../docs/benchmark-conventions/schema/answer_key.schema.json).

### 1.2. Đặt tên và cấu trúc kho đề — Khang

**[Khang điền: mã đề, cấu trúc package, tách đầu vào AI khỏi reference, quy trình đưa đề lên `dev`, kết quả review/duyệt.]**

Nguồn: [quy ước đặt tên](../../docs/benchmark-conventions/naming-and-folder-structure.md), [mục lục quy ước](../../docs/benchmark-conventions/README.md).

### 1.3. Luật chấm, mã chấm và ví dụ — Quang

**[Quang điền: điều kiện TP/FP/FN, vị trí ±2 dòng, phạm vi High/Medium, Low/Informational và manual review, cách tính chỉ số, ví dụ Lab 3, kết quả review/duyệt.]**

Nguồn: [luật chấm](../../docs/evaluation/scoring-rules.md), [mã chấm](../../docs/evaluation/scoring-codes.md), [ví dụ Lab 3](../../docs/evaluation/examples/lab-3-scoring-example.md), [CSV mẫu](../../docs/evaluation/examples/sample-scoring.csv).

### 1.4. Template mô tả đề — Thanh

Đã chuẩn bị bộ bốn tài liệu cho [SCRUM-18 — Template mô tả đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18): [template](../../docs/benchmark-description/template.md), [hướng dẫn](../../docs/benchmark-description/guidelines.md), [ví dụ](../../docs/benchmark-description/example.md) và [checklist không lộ đề](../../docs/benchmark-description/input-disclosure-checklist.md).

Mỗi đề dùng 2–3 câu tiếng Anh: đối tượng và mục đích quản lý; vai trò và thao tác chính; thêm một quy tắc nghiệp vụ khi cần. Mô tả trung tính, không nêu loại/số lượng/vị trí lỗi, kịch bản khai thác, cách sửa hay thông tin difficulty/severity. Cùng một đề dùng nguyên văn một mô tả cho mọi model và lượt chạy.

Checklist bao quát nội dung được gửi, tên file/code đã làm sạch, số dòng trên bản cuối cùng và cách chuyển input. Người soạn tự kiểm tra, reviewer kiểm tra đúng package AI thực sự nhận và ghi kết luận theo phiên bản. Việc một package đạt checklist và việc duyệt bộ template chung là hai bước riêng.

**Trạng thái:** [SCRUM-18 — Template mô tả đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18) là **Done** tại thời điểm đọc; tài liệu vẫn ghi “v1 dự thảo — chờ nhóm review và duyệt”. Cần bổ sung link/kết luận duyệt và đồng bộ nhãn tài liệu trước khi trình bày là “v1 đã chốt”.

## 2. Kho đề và kiểm chứng

### 2.1. Thống kê toàn kho — Cả nhóm; Quang rà severity, My tổng hợp

**[Mỗi tác giả xác nhận số đề và trạng thái của mình tại cùng một commit `dev`; My tổng hợp bảng dưới, Quang đối chiếu severity.]**

| Chỉ tiêu | Số lượng thực tế | Minh chứng / ghi chú |
| --- | --- | --- |
| Tổng đề đã đưa vào kho | **[My điền sau khi cả nhóm xác nhận]** | **[Commit kho đề và danh sách mã đề]** |
| Theo difficulty: Mức 1 / 2 / 3 / 4 | **[My điền]** | **[Ghi cả mức chưa có đề]** |
| Theo task severity: High / Medium / Low / Informational | **[Quang điền]** | **[Phân biệt severity của đề với severity từng lỗi]** |
| Theo trạng thái: draft / reviewed / official | **[My điền]** | **[Đối chiếu đáp án và hồ sơ review]** |
| Đã đủ bằng chứng Docker đúng phiên bản | **[Cả nhóm xác nhận; My tổng hợp]** | **[Link notes/log; ghi riêng trường hợp thiếu hoặc cần xác nhận lại]** |

Nguồn: [kho đề tại snapshot `dev`](https://github.com/hnaht277/hcmus-graduation-k23/tree/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark), đặc biệt `README.md`, `answer_key.json` và `reference/notes.md` từng đề. Không suy ra nghiệm thu chỉ từ số thư mục hoặc trường `official`.

### 2.2. Đóng góp soạn/chuyển đề — Mỗi người điền phần mình

| Thành viên | Mã đề / nguồn | Kết quả và trạng thái | Minh chứng |
| --- | --- | --- | --- |
| My | **[My điền]** | **[My điền]** | **[PR, notes, test]** |
| Khang | **[Khang điền]** | **[Khang điền]** | **[PR, notes, test]** |
| Quang | **[Quang điền]** | **[Quang điền]** | **[PR, notes, test]** |
| Thanh | L1-005 — RewardPool, chuyển Lab 4 | Mức 1, task severity High, `official`; Quang review. Hồ sơ ngày 06/12 ghi Docker 15/15 test đề pass, gồm 256 fuzz cases. | [SCRUM-23 — Chuyển đề RewardPool](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23), [notes L1-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-005/reference/notes.md) |
| Thanh | L1-006 — EventTickets, chuyển bài cuối | Mức 1, task severity Medium, `official`; Quang review. Hồ sơ ngày 05/12 ghi Docker chuẩn 8/8 test đề pass. | [SCRUM-28 — Chuyển đề EventTickets](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28), [notes L1-006](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-006/reference/notes.md) |
| Thanh | L2-003 — CredentialRegistry, biến thể từ EventTickets | Mức 2, task severity Medium, `official`; My review. Hồ sơ ngày 09/12 ghi Docker chuẩn 15/15 test đề pass. Nguồn ghi rõ có Codex hỗ trợ triển khai/kiểm thử; giữ nguyên khai báo hỗ trợ này khi nghiệm thu. | [SCRUM-30 — Soạn đề CredentialRegistry Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30), [PR #20 và review](https://github.com/hnaht277/hcmus-graduation-k23/pull/20#issuecomment-7545503361), [notes L2-003](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-003/reference/notes.md) |

### 2.3. Review chéo và quy trình nghiệm thu — Cả nhóm

Mỗi reviewer điền kết quả, phiên bản đã review và bằng chứng kiểm chứng. Tác giả khác reviewer; kiểm tra package, đáp án/số dòng, difficulty/severity, input trung tính và test trên bản đề/bản sửa. Điều kiện `official` theo quy ước gồm kiểm chứng Foundry trong Docker chuẩn và ghi hồ sơ.

| Reviewer | Phần được review | Kết quả / việc còn lại | Minh chứng |
| --- | --- | --- | --- |
| My | **[My điền]** | **[My điền]** | **[My điền]** |
| Khang | **[Khang điền]** | **[Khang điền]** | **[Khang điền]** |
| Quang | **[Quang điền]** | **[Quang điền]** | **[Quang điền]** |
| Thanh | L1-002 (Lab 1) và L1-004 (TeamWallet) của My | Hồ sơ ngày 06/12 ghi đạt review, Docker chuẩn 3/3 test mỗi đề pass; reviewer Thanh, trạng thái `official`. | [SCRUM-48 — Review Lab 1 và TeamWallet — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-48), [notes L1-002](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-002/reference/notes.md), [notes L1-004](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-1/L1-004/reference/notes.md) |
| Thanh | L2-005 (QuestBoard) của Quang | Đã hoàn tất review và đã merge, theo xác nhận của Thanh ngày 13/12/2026. Hồ sơ ghi Docker 4/4 pass ngày 09/12; sau cập nhật ngày 10/12, tác giả báo 11/11 pass. Dòng “chờ reviewer xác nhận lại” trong snapshot notes là ghi chú cũ chưa được cập nhật, không còn là việc chờ review. | [SCRUM-52 — Review QuestBoard — Done](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-52), [notes L2-005](https://github.com/hnaht277/hcmus-graduation-k23/blob/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark/level-2/L2-005/reference/notes.md) |

## 3. Đặc tả kiến trúc sơ khởi

### 3.1. Tổng quan và component — Thanh

Đã soạn [kiến trúc hệ thống sơ khởi](https://github.com/hnaht277/hcmus-graduation-k23/blob/0ab2df2ecdf27632b7eaf828f952391a44dcb90d/docs/architecture/initial-system-architecture.md) và [sơ đồ component](https://github.com/hnaht277/hcmus-graduation-k23/blob/0ab2df2ecdf27632b7eaf828f952391a44dcb90d/docs/architecture/component-diagram.md) cho [SCRUM-36 — Kiến trúc hệ thống](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36). Tài liệu tổng hợp phạm vi MVP, kiến trúc thành phần, mô hình dữ liệu, luồng xử lý, lưu trữ/phiên bản, ranh giới dữ liệu gửi AI và các câu hỏi thiết kế cần review.

Thiết kế gồm **6 component logic: một CLI và năm component nghiệp vụ**, có thể tổ chức bằng hàm/lớp trong cùng chương trình; không yêu cầu sáu dịch vụ riêng. MVP lưu đề trên Git, lưu kết quả bằng JSON/log/CSV, gọi API AI và chạy Foundry/Slither trong Docker.

| Component | Trách nhiệm | Đầu vào → đầu ra chính |
| --- | --- | --- |
| S01 — CLI | Nhận lệnh, điều phối và hiển thị kết quả/lỗi. | Lệnh và tham số → kết quả, tiến độ, đường dẫn artifact. |
| S02 — Kho đề | Đọc, kiểm tra, lọc và cấp dữ liệu đề theo đúng nơi sử dụng. | Package và revision trên Git → code/mô tả cho bộ chạy; code/đáp án cho bộ chấm. |
| S03 — Bộ kiểm chứng | Gọi Foundry trong Docker, ghi kết quả từng test và phiên bản đề/môi trường. | Package và test → `result.json`, `forge.log`; reviewer quyết định trạng thái đề. |
| S04 — Bộ chạy đánh giá | Kiểm tra điều kiện chạy, đóng gói input, điều phối AI/Slither, số lượt, retry/quota. | Code/mô tả, kiểm chứng, prompt và cấu hình → snapshot/hash, output gốc, metadata/attempts và log. |
| S05 — Bộ chấm và review | Đọc output, đối chiếu đáp án, ghi kết quả chấm và kết luận của người review. | Output, trạng thái lượt, code/đáp án theo revision → findings, TP/FP/FN, danh sách chờ review và lịch sử chấm. |
| S06 — Báo cáo | Tổng hợp kết quả đã lưu, xem chi tiết, so AI với Slither. | Kết quả chấm/review và metadata → bảng terminal/CSV và các chỉ số theo mức khó/loại lỗi/severity. |

Luồng chính: CLI → kho đề → kiểm chứng → chạy AI/Slither → chấm/review → báo cáo. S04 chỉ nhận phần dữ liệu được phép; đáp án cấp riêng cho S05. Chỉ chạy đề đủ trạng thái và bằng chứng kiểm chứng đúng phiên bản, giữ snapshot đầu vào/output gốc để truy vết và chấm lại. Kiến trúc đối chiếu ERD của My, đặc tả MVP của Khang và activity/sequence của Quang để thống nhất luồng dữ liệu; không coi sơ đồ là bằng chứng các chức năng đã triển khai.

**Trạng thái:** [SCRUM-36 — Kiến trúc hệ thống](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36) hiện **In Review**; tài liệu trên branch `docs/SCRUM-36-initial-system-architecture` vẫn là dự thảo. Các câu hỏi còn mở được dẫn tại mục 5 của báo cáo để nhóm và thầy xác nhận.

### 3.2. Phạm vi MVP, actor, use case và input/output — Khang

**[Khang điền: phạm vi trong/ngoài MVP, actor, UC-01–05, input đề và cấu hình hệ thống, output kiểm chứng/đánh giá/chấm/báo cáo, trạng thái review và việc còn lại.]**

Nguồn: [đặc tả MVP](../../docs/architecture/mvp-specification.md), [SCRUM-35 — Đặc tả MVP và input/output](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-35) — **In Review**, [PR #18](https://github.com/hnaht277/hcmus-graduation-k23/pull/18), [PR #26](https://github.com/hnaht277/hcmus-graduation-k23/pull/26). Khang bổ sung nội dung và minh chứng phần mình; đối chiếu với kiến trúc tại mục 3.1 trước khi nhóm chốt báo cáo.

### 3.3. ERD và use case theo actor — My

**[My điền: entity/quan hệ chính, ánh xạ quy ước v1, use case theo actor, phạm vi conceptual và các điểm còn mở.]**

Nguồn: [ERD](../../docs/erd-usecase/ERD-diagram.md), [hình ERD](../../docs/erd-usecase/ERD.png), [use case](../../docs/erd-usecase/use-case.md), [hình use case](../../docs/erd-usecase/useCase.png).

### 3.4. Luồng đánh giá và chấm — Quang

**[Quang điền: activity/sequence nhận đề → chạy AI/Slither → parser → chấm/review → báo cáo; các nhánh lỗi, retry, quota và chấm lại.]**

Nguồn: [luồng chấm trên documentation](../../docs/evaluation/scoring-workflow.md), [bản trên branch kiến trúc](https://github.com/hnaht277/hcmus-graduation-k23/blob/0ab2df2ecdf27632b7eaf828f952391a44dcb90d/docs/evaluation/scoring-workflow.md). Chọn phiên bản thống nhất với sơ đồ component trước khi trình bày.

### 3.5. Ràng buộc không lộ đề và prompt chuẩn hóa — Thanh

Theo [checklist](../../docs/benchmark-description/input-disclosure-checklist.md) và mục 8–9 của đặc tả MVP, AI chỉ nhận prompt chung, code đã làm sạch và 2–3 câu mô tả chức năng. Không gửi đáp án, test, bản sửa, comment, tên/đường dẫn gợi ý lỗi, difficulty/severity, báo cáo Slither hoặc phản hồi các lượt trước. Mỗi lượt là request mới; cùng đề dùng cùng snapshot, lưu hash để đối chiếu. Đáp án chỉ phục vụ bộ chấm/review, API key không xuất hiện trong payload nghiệp vụ hay hồ sơ lưu.

Đã chuẩn bị [prompt tiếng Anh](../../docs/evaluation/evaluation-prompt.md) phiên bản `scrum-19-prompt-0.1.0`, [quy trình pilot](../../docs/evaluation/execution-protocol.md) hiện phiên bản `scrum-19-protocol-0.3.0`, [mẫu metadata](../../docs/evaluation/run-metadata-template.json) và [checklist bàn giao](../../docs/evaluation/evaluation-readiness-checklist.md). Prompt yêu cầu một JSON có mảng `findings`, mỗi phát hiện nêu loại lỗi, contract, hàm, dòng, severity và mô tả; không đưa đáp án hay tiêu chí ghép ±2 dòng vào prompt.

Quy trình hiện mô tả `gemini-3.8-flash`, thinking MEDIUM, tối đa 8192 output token, timeout 120 giây, 3 lượt độc lập/đề, chỉ Free Tier. Cần nhóm xác nhận cấu hình và phiên bản thực sự dùng khi bàn giao kết quả; không dùng tên model trong phân công cũ thay cho metadata lượt chạy.

**Kết quả thử đường đi API:** checklist ghi Thanh thử ngày 05/12/2026 trên mẫu Counter riêng, nhận `{"findings":[]}`, tổng 840 token; một lần thử trước trả 503. Lần thử thuộc protocol `0.2.0`, chỉ kiểm tra gọi API và JSON rỗng, **không phải kết quả benchmark và không chứng minh độ chính xác hay độ ổn định**.

**Trạng thái:** [SCRUM-19 — Prompt và quy trình Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19) là **Done** trên Jira; prompt/quy trình/checklist vẫn ghi dự thảo và chưa có kết luận nhóm duyệt trong bảng review. Cần bổ sung minh chứng duyệt và đồng bộ phiên bản checklist (còn ghi `0.2.0`) với protocol hiện tại trước khi chốt điều kiện pilot.

## 4. Khó khăn và đề xuất tiếp theo

| Thành viên | Khó khăn / ảnh hưởng | Đề xuất / bước tiếp theo |
| --- | --- | --- |
| My | **[My điền]** | **[My điền]** |
| Khang | **[Khang điền]** | **[Khang điền]** |
| Quang | **[Quang điền]** | **[Quang điền]** |
| Thanh | Hồ sơ chuẩn bị prompt/quy trình Gemini ghi rào cản Paid với Neon và lỗi 503 với Hydrogen; lần thử API trên mẫu riêng chưa đủ đại diện cho bộ đề. | Dùng cấu hình được nhóm duyệt, kiểm tra quota/quyền truy cập trên từng project; ghi lỗi và phiên bản thực chạy, không thay kết quả benchmark bằng smoke test. |
| Thanh | Các việc tạo template mô tả đề và chuẩn bị prompt/quy trình Gemini đã Done trên Jira nhưng nhãn dự thảo, bảng review và phiên bản checklist chưa đồng bộ. | Bổ sung nguồn duyệt thực tế rồi đồng bộ tài liệu; nếu thiếu duyệt, ghi rõ phần còn mở trong báo cáo. |
| Thanh | Tài liệu kiến trúc hệ thống còn In Review; kiến trúc cần thống nhất với đặc tả MVP của Khang, ERD của My và luồng đánh giá của Quang. | Hoàn tất review kiến trúc và ghi kết luận theo đúng phiên bản trước khi nghiệm thu. |
| Thanh | Kỳ báo cáo trong dàn ý mới khác kỳ kế hoạch Jira; mốc gốc 04–06/12 đã qua. | My và nhóm xác nhận kỳ báo cáo, lịch họp và mốc bổ sung thực tế; ghi đúng ngày, không ghi lùi ngày hoàn thành. |

## 5. Câu hỏi cần thầy xác nhận

**Phụ trách tổng hợp và trình bày: My.** Các câu hỏi dưới đây chưa có kết luận trong báo cáo này.

| Nội dung | Người chuẩn bị | Câu hỏi / nguồn | Kết luận của thầy và việc tiếp theo |
| --- | --- | --- | --- |
| Ma trận nghiêm trọng | My | **[My điền: xác nhận cách hiểu “mức lỗi” là likelihood và nguồn liên quan.]** | **[My ghi sau buổi họp]** |
| Ranh giới Mức 2 | My tổng hợp ý kiến cả nhóm | [Tài liệu A/B](level-2-boundary.md): giữ nguyên logic nghiệp vụ hay được đổi logic miễn cùng loại lỗi? | **[My ghi sau buổi họp]** |
| Q1–Q3 kiến trúc | My tổng hợp với Khang, Thanh, Quang | [Mục 10 kiến trúc](https://github.com/hnaht277/hcmus-graduation-k23/blob/0ab2df2ecdf27632b7eaf828f952391a44dcb90d/docs/architecture/initial-system-architecture.md): hiệu lực kiểm chứng khi chỉ sửa metadata; giới hạn MVP; định nghĩa độ ổn định/chi phí. | **[My ghi sau buổi họp]** |
| Câu hỏi bổ sung của từng thành viên | Cả nhóm | **[Mỗi người bổ sung câu hỏi và ảnh hưởng; My chốt danh sách.]** | **[My ghi sau buổi họp]** |

## 6. Minh chứng GitHub/Jira và tiến độ

**Thanh tổng hợp tiến độ; mỗi thành viên tự bổ sung minh chứng đóng góp của mình.** Trạng thái Jira dưới đây đọc ngày 13/12/2026, không phải kết luận nghiệm thu của thầy.

| Thành viên | Phạm vi / ticket | Trạng thái và minh chứng |
| --- | --- | --- |
| My | **[My điền ticket phụ trách]** | **[PR/commit, review, test/kết quả chạy; ngày cập nhật Jira]** |
| Khang | **[Khang điền ticket phụ trách]** | **[PR/commit, review, test/kết quả chạy; ngày cập nhật Jira]** |
| Quang | **[Quang điền ticket phụ trách]** | **[PR/commit, review, test/kết quả chạy; ngày cập nhật Jira]** |
| Thanh | [SCRUM-18 — Template mô tả đề](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18), [SCRUM-19 — Prompt và quy trình Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19) | Done; tài liệu và phần còn cần đồng bộ duyệt tại mục 1.4, 3.5. [Commit prompt/protocol](https://github.com/hnaht277/hcmus-graduation-k23/commit/793d0b6), [bổ sung benchmark revision](https://github.com/hnaht277/hcmus-graduation-k23/commit/aea0e7c). |
| Thanh | [SCRUM-23 — Chuyển đề RewardPool](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23), [SCRUM-28 — Chuyển đề EventTickets](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28), [SCRUM-30 — Soạn đề CredentialRegistry Mức 2](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30) | Done; notes, review và kiểm chứng từng đề tại mục 2.2. |
| Thanh | [SCRUM-48 — Review Lab 1 và TeamWallet](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-48), [SCRUM-52 — Review QuestBoard](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-52) | Done; kết quả review tại mục 2.3. Thanh xác nhận review L2-005 đã hoàn tất và đã merge. |
| Thanh | [SCRUM-36 — Kiến trúc hệ thống](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-36) | In Review; tài liệu trên branch kiến trúc, xem mục 3. |
| Thanh | [SCRUM-38 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-38) | In Progress theo Jira; chưa triển khai benchmark trong kỳ này, chuyển kế hoạch sang mục 8. |
| Thanh | [SCRUM-42 — Báo cáo nghiệm thu sprint](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-42) | In Progress; đã chuẩn bị biểu mẫu và nội dung Thanh có minh chứng, chờ nhóm chốt template qua PR; sau khi merge, từng thành viên bổ sung phần còn thiếu trước buổi trình bày. |

**[Thanh bổ sung sau khi cả nhóm điền: link bảng Jira/bản xuất tiến độ, thời điểm chốt số liệu, số việc theo trạng thái và các chênh lệch giữa ticket cha/subtask/hồ sơ repo.]** Không đóng ticket chỉ để khớp số liệu báo cáo.

## 7. Ghi chú trình bày và xác nhận hoàn tất

**My soạn lời trình bày cuối cùng.** Thứ tự gợi ý: mục tiêu → quy ước → kho đề → kiến trúc → khó khăn/đề xuất → câu hỏi → kế hoạch Gemini giai đoạn kế tiếp. Dùng các link nguồn trong từng mục để mở minh chứng.

**Ghi chú phần Thanh:** giải thích template 2–3 câu và lý do giữ input trung tính; trình bày tổng quan, sáu component và luồng dữ liệu, cùng ràng buộc không lộ đề; phần đặc tả MVP/input/output do Khang trình bày; nêu ba đề đã đóng góp cùng review đã thực hiện. Khi nói về prompt, tách kết quả thử API khỏi benchmark và nêu rõ Gemini là mục tiêu giai đoạn kế tiếp. Đọc đúng trạng thái review hiện tại.

**[My điền: thời lượng, người trình bày từng phần, demo/minh chứng cần mở và lời chuyển giữa các phần.]**

- [x] Tạo biểu mẫu báo cáo nhóm dựa trên `report.md` và ghi rõ phần Gemini chưa đạt và kế hoạch tiếp theo, kèm minh chứng theo yêu cầu báo cáo.
- [x] Điền phần Thanh từ các nguồn hiện có, ghi rõ thiếu sót và trạng thái chờ xác nhận.
- [ ] Nhóm thống nhất cấu trúc/phân công và merge PR template vào `documentation` để làm bản chung.
- [ ] My, Khang, Quang đã điền phần mình và gắn minh chứng.
- [ ] Thanh bổ sung bản tổng hợp tiến độ kỳ này; Quang cùng nhóm chốt phân công và mốc Gemini giai đoạn kế tiếp.
- [ ] Nhóm xác nhận số đề, review/kiểm chứng và phiên bản quy ước/kiến trúc; ghi nhận Gemini chưa thực hiện trong kỳ, lý do và kế hoạch tiếp theo.
- [ ] Xử lý hoặc ghi nhận chênh lệch Jira/tài liệu; xác nhận kỳ báo cáo và lịch họp thực tế.
- [ ] My hoàn thiện ghi chú trình bày; cả nhóm review báo cáo, ghi ngày và link kết luận.
- [ ] Đã trình bày tại buổi họp do thầy hẹn; My ghi nhận góp ý và việc tiếp theo.

| Xác nhận | Nội dung |
| --- | --- |
| Nhóm review báo cáo | **[Cả nhóm điền: ngày, người review, kết luận, link minh chứng]** |
| Buổi trình bày với thầy | **[My điền: ngày thực tế, kết luận, link biên bản]** |
| Việc còn lại sau nghiệm thu | **[My tổng hợp: việc, người phụ trách, thời hạn được thống nhất]** |

## 8. Mục tiêu giai đoạn kế tiếp — Chạy và chấm Gemini pilot

**Tình trạng kỳ này:** chưa triển khai chạy/chấm benchmark Gemini, theo [góp ý của Quang trên PR #29](https://github.com/hnaht277/hcmus-graduation-k23/pull/29#issuecomment-7675633387). Phần chuẩn bị prompt/quy trình và lần thử API ở mục 3.5 là kết quả chuẩn bị, không phải kết quả đánh giá trên kho đề. Không có số liệu Precision/Recall hay độ ổn định benchmark để nghiệm thu trong kỳ này.

**Phụ trách:** cả nhóm chạy/chấm phần được phân; Quang phân chia đề và tổng hợp kết quả qua [SCRUM-41 — Tổng hợp kết quả Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-41).

| Bước / mục tiêu | Người phụ trách | Đầu ra cần có | Mốc dự kiến |
| --- | --- | --- | --- |
| Chốt tập đề và điều kiện chạy | Cả nhóm; Quang tổng hợp | Danh sách đề `official` trên `dev`, commit được chọn, bằng chứng kiểm chứng và cấu hình/prompt được thống nhất. | **[Nhóm thống nhất]** |
| Chia đề cân bằng mức khó | Quang cùng cả nhóm | Danh sách mã đề cho từng người, không chạy/chấm đề mình soạn hoặc chuyển. Kế hoạch gốc là 13 đề × 3 lượt = 39 lượt; giải thích nếu đổi tập đề. | **[Quang điền]** |
| Chạy/chấm phần Khang | Khang — [SCRUM-37 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-37) | **[Khang bổ sung danh sách được phân và kế hoạch bàn giao]** | **[Khang điền]** |
| Chạy/chấm phần Thanh | Thanh — [SCRUM-38 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-38) | Chưa thấy phân bổ mã đề cụ thể trong Jira/tài liệu đã đọc. Thanh chờ chốt danh sách với Quang; loại L1-005, L1-006 và L2-003 do Thanh soạn/chuyển. | **[Thanh điền sau khi nhóm chốt]** |
| Chạy/chấm phần Quang | Quang — [SCRUM-39 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-39) | **[Quang bổ sung danh sách được phân và kế hoạch bàn giao]** | **[Quang điền]** |
| Chạy/chấm phần My | My — [SCRUM-40 — Chạy và chấm Gemini](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-40) | **[My bổ sung danh sách được phân và kế hoạch bàn giao]** | **[My điền]** |
| Tổng hợp và rà soát | Quang; cả nhóm cung cấp dữ liệu | Kết quả theo lượt/đề, difficulty/severity, TP/FP/FN, Precision/Recall, độ ổn định, lượt hỏng, token/chi phí; danh sách manual review và phần chưa chạy. | **[Quang điền]** |

Mỗi người lưu đúng snapshot đầu vào, phản hồi gốc, metadata, log lỗi/thử lại và bảng chấm theo [quy trình pilot](../../docs/evaluation/execution-protocol.md). Dùng cùng model/cấu hình/prompt, ba request độc lập cho mỗi đề được nhận. Giữ riêng cảnh báo Low/Informational và kết luận manual review. Cộng dồn TP/FP/FN rồi tính tỷ lệ theo luật chấm; lượt chưa chạy không được coi là FN. Kết quả Slither được bổ sung để đối sánh khi đã thực hiện trên cùng snapshot.

Chuyển mục tiêu trong báo cáo không tự thay đổi acceptance criteria, deadline hay trạng thái Jira. Yêu cầu kết quả Gemini trong [SCRUM-42 — Báo cáo nghiệm thu sprint](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-42) vẫn chưa hoàn thành; nhóm cần thống nhất cách ghi nhận phần chuyển kỳ và cập nhật kế hoạch khi được phân công.
