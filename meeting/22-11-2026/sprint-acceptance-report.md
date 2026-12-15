# Báo cáo nghiệm thu sprint — Benchmark Dataset and Initial Evaluation

| Thông tin | Nội dung |
| --- | --- |
| Đề tài | Nền tảng đánh giá AI kiểm định bảo mật Smart Contract theo thang độ khó |
| Nhóm | My, Khang, Quang, Thanh |
| Kỳ sprint | 23/11–13/12/2026 |
| Ngày cập nhật | 15/12/2026 |
| Nguồn số liệu | Kho đề trên [`dev`](https://github.com/hnaht277/hcmus-graduation-k23/tree/723634a039513d4f92b60f0c1f29aed8ef58662c/benchmark) (`answer_key.json`, `reference/notes.md` từng đề); trạng thái Jira ngày 15/12/2026 |
| Người trình bày | Ai phụ trách phần nào thì trình bày phần đó |

## 1. Mục tiêu và kết quả tổng quan

| Mục tiêu | Kết quả kỳ vọng | Kết quả |
| --- | --- | --- |
| Chuẩn hóa quy ước bộ đề | Schema đáp án, severity, đặt tên, luật chấm, template mô tả | **Đạt.** Đủ 4 nhóm quy ước (mục 2.1). |
| Chuyển lab thành đề | Chuyển lab và bài cuối thành đề, soạn thêm đề Mức 2 | **Đạt.** 13 đề `official` tạm thời, đều qua review chéo và kiểm chứng Foundry trong Docker (mục 3). Mức khó chốt lại sau khi xác nhận ranh giới Mức 2 (mục 5). |
| Đặc tả kiến trúc sơ khởi | Component, ERD/use case, luồng đánh giá, input/output | **Đạt.** Đủ kiến trúc, đặc tả MVP, ERD/use case, luồng chấm (mục 2.2); đặc tả MVP đang review. |
| Chạy thử Gemini và chấm | 3 lượt/đề trên các đề `official` | **Chưa đạt.** Chưa chạy vì cần xác định đúng ranh giới Mức 2 trước (mục 5). Đã chuẩn bị prompt, quy trình và thử API (mục 2.3). |

## 2. Kết quả thực hiện theo hạng mục

### 2.1. Quy ước benchmark v1

| Hạng mục | Phụ trách | Nội dung chính | Tài liệu |
| --- | --- | --- | --- |
| Schema đáp án và ma trận nghiêm trọng | My | `answer_key.json` gồm entity **Task** (1 file = 1 đề) chứa 1..N **Vulnerability**, kiểm tra bằng JSON Schema. Vị trí lỗi tính trên `task.sol` đã bỏ comment, tối đa 5 dòng. Trạng thái đề: `draft` → `reviewed` (đạt checklist review chéo) → `official` (mọi `exploit_test` pass bằng Foundry trong Docker); không đạt thì `changes_requested`. Chỉ đề `official` được cho AI chạy. | [Schema đáp án và ma trận nghiêm trọng](../../docs/benchmark-conventions/answer-schema-and-severity-matrix.md), [JSON Schema](../../docs/benchmark-conventions/schema/answer_key.schema.json) |
| Đặt tên và cấu trúc kho đề | Khang | Mã đề `L<mức>-<số>`, thư mục `benchmark/level-<mức>/<mã đề>/`. AI chỉ thấy `task.sol` và `description.md`; `answer_key.json` và `reference/` (bản gốc, bản sửa, test, notes) không bao giờ gửi AI. Tên trong phần AI thấy không được gợi ý lỗi. Mỗi lỗi có 3 test cùng kịch bản tấn công: thành công trên `task.sol`, thành công trên bản gốc, thất bại trên bản sửa. | [Quy ước đặt tên](../../docs/benchmark-conventions/naming-and-folder-structure.md) |
| Luật chấm | Quang | `TP` khi đúng loại lỗi (hoặc loại thay thế được chấp nhận), đúng `contract`, `function` và dòng lệch ±2. Điểm chính chỉ xét High/Medium; Low/Informational lưu riêng và rà soát thủ công. Recall, Precision cộng dồn số đếm rồi chia; lượt hỏng (`invalid_format`, `no_response`) tính `FN` và đếm riêng; có độ ổn định theo lỗi và theo đề. | [Luật chấm](../../docs/evaluation/scoring-rules.md), [mã chấm](../../docs/evaluation/scoring-codes.md), [ví dụ Lab 3 (dữ liệu giả lập)](../../docs/evaluation/examples/lab-3-scoring-example.md), [CSV mẫu](../../docs/evaluation/examples/sample-scoring.csv) |
| Template mô tả đề | Thanh | 2–3 câu tiếng Anh: đối tượng và mục đích, vai trò và thao tác chính, thêm một quy tắc nghiệp vụ khi cần. Không nêu loại/số lượng/vị trí lỗi, cách khai thác, cách sửa, difficulty/severity. Một đề dùng nguyên văn một mô tả cho mọi model và lượt chạy. Kèm checklist không lộ đề cho người soạn và reviewer. | [Template](../../docs/benchmark-description/template.md), [hướng dẫn](../../docs/benchmark-description/guidelines.md), [ví dụ](../../docs/benchmark-description/example.md), [checklist không lộ đề](../../docs/benchmark-description/input-disclosure-checklist.md) |

**Ma trận nghiêm trọng:** `severity` = `impact` × `likelihood`. Impact là mức trần; likelihood chỉ hạ 1 bậc khi là Low (vd chỉ role tin cậy khai thác được). `task_severity` = mức cao nhất trong các lỗi của đề.

| Likelihood \ Impact | High | Medium | Low |
| --- | --- | --- | --- |
| High | High | Medium | Low |
| Medium | High | Medium | Low |
| Low | Medium | Low | Informational |

### 2.2. Đặc tả kiến trúc sơ khởi

| Hạng mục | Phụ trách | Nội dung chính | Tài liệu |
| --- | --- | --- | --- |
| Kiến trúc và component | Thanh | 6 component logic trong cùng một chương trình: CLI, kho đề, bộ kiểm chứng, bộ chạy đánh giá, bộ chấm và review, báo cáo. Đề lưu trên Git, kết quả lưu bằng JSON/log/CSV; Foundry và Slither chạy trong Docker. Bộ chạy đánh giá chỉ nhận dữ liệu được phép gửi AI; đáp án chỉ cấp cho bộ chấm. | [Kiến trúc sơ khởi](../../docs/architecture/initial-system-architecture.md), [sơ đồ component](../../docs/architecture/component-diagram.md) |
| Phạm vi MVP và input/output | Khang | MVP là script chạy bằng CLI (thầy xác nhận giai đoạn này chỉ cần script chạy được): nhập và kiểm chứng đề, một model cấu hình sẵn và Slither giải đề, chế độ hỏi một lần, 3–5 lượt/đề, chấm theo luật v1, báo cáo theo mức khó, loại lỗi, severity có so với Slither. Chỉ nhận đề một file `task.sol` (Mức 1–3), dùng nội bộ nên chưa có đăng nhập. **Input** mỗi lượt: prompt chuẩn hóa + mô tả + `task.sol`, request mới không kèm lịch sử. **Output:** phản hồi JSON `findings` lưu nguyên văn, bản ghi kiểm chứng (`result.json`, `forge.log`) tách khỏi `status` của đề, CSV chấm và báo cáo ghi số đếm kèm phần trăm. Bộ cấy lỗi, web/dashboard, chế độ agent, nhiều model làm sau MVP. | [Đặc tả MVP](../../docs/architecture/mvp-specification.md) |
| ERD | My | Mức conceptual (crow's foot), chỉ PK, FK để bước logical design. 13 entity, 4 cụm theo luồng Đề → Lượt chạy → Cảnh báo → Dòng chấm: kho đề (`Task`, `TaskFile`, `Vulnerability`, `VulnType`), kiểm chứng (`Verification`, `VerificationTest`), chạy (`Evaluator`, `EvaluationJob`, `Run`, `RunStep`), chấm (`Finding`, `MatchResult`, `ManualReview`). Có đủ các entity tối thiểu thầy yêu cầu: Đề, Đáp án, Model, Lần chạy, Câu trả lời của AI, Kết quả chấm. | [ERD](../../docs/erd-usecase/ERD-diagram.md), [hình ERD](../../docs/erd-usecase/ERD.png) |
| Use case | My, Khang | Use case hệ thống với 3 actor: người ra đề, nghiên cứu viên, đội audit (bảng dưới). AI, Foundry và Slither là hệ thống ngoài. Luồng phụ (hết ngân sách/quota, sai định dạng, không phản hồi) ghi trong mô tả use case. Hệ thống không tự đổi `status` của đề: bản ghi kiểm chứng do máy tạo, `status` do người review đổi trên Git. | [Use case](../../docs/erd-usecase/use-case.md), [hình use case](../../docs/erd-usecase/useCase.png) |
| Luồng đánh giá và chấm | Quang | 5 bước: (1) xác nhận bằng chứng kiểm chứng còn hiệu lực → (2) kiểm tra đề sạch, đóng gói input → (3) AI và Slither chạy song song trên cùng input → (4) đọc phản hồi thành danh sách cảnh báo → (5) chấm, review, báo cáo. Sai định dạng hoặc không phản hồi sau tối đa 3 lần thử lại thì tính lượt hỏng; hết ngân sách/quota thì dừng gửi và đánh dấu đợt chưa hoàn tất. Slither lỗi thì lưu lỗi, không thay bằng kết quả rỗng. | [Activity và sequence diagram](../../docs/evaluation/scoring-workflow.md) |

| Use case | Người ra đề | Nghiên cứu viên | Đội audit | MVP |
| --- | :---: | :---: | :---: | --- |
| Kiểm tra và kiểm chứng đề | ✓ | | | Có |
| Xem đề và kết quả kiểm chứng | ✓ | ✓ | ✓ | Có |
| Chạy AI và Slither giải đề, chấm điểm | | ✓ | | Có (chế độ agent: T5) |
| Review thủ công kết quả | ✓ | ✓ | | Có |
| Xem báo cáo, so sánh model, xuất CSV/PDF | | ✓ | ✓ | Có (PDF: T5) |
| Cấy lỗi theo mẫu | ✓ | | | Sau MVP (T3) |
| Nhập API key / thêm model riêng | | ✓ | ✓ | Sau MVP |

**Điểm còn mở:** `RunStep` (chế độ agent) chờ xác nhận; FK và cách lưu attribute dạng `json` chốt ở bước logical design.

### 2.3. Chuẩn bị chạy Gemini

| Hạng mục | Phụ trách | Nội dung chính | Tài liệu |
| --- | --- | --- | --- |
| Prompt và quy trình pilot | Thanh | Prompt tiếng Anh `0.1.0` yêu cầu JSON có mảng `findings` (loại lỗi, contract, hàm, dòng, severity, mô tả); không đưa đáp án hay tiêu chí ±2 dòng vào prompt. Quy trình pilot `0.4.0`, mẫu metadata và checklist bàn giao đã được nhóm chốt. | [Prompt](../../docs/evaluation/evaluation-prompt.md), [quy trình pilot](../../docs/evaluation/execution-protocol.md), [mẫu metadata](../../docs/evaluation/run-metadata-template.json), [checklist bàn giao](../../docs/evaluation/evaluation-readiness-checklist.md) |
| Ràng buộc không lộ đề | Thanh | AI chỉ nhận prompt chung, code đã làm sạch và 2–3 câu mô tả. Không gửi đáp án, test, bản sửa, comment, tên/đường dẫn gợi ý lỗi, difficulty/severity, báo cáo Slither hay phản hồi các lượt trước. Cùng đề dùng cùng input, lưu hash để đối chiếu. | [Checklist không lộ đề](../../docs/benchmark-description/input-disclosure-checklist.md) |
| Cấu hình pilot | Cả nhóm | `gemini-3.8-flash`, thinking MEDIUM, tối đa 8192 output token, timeout 120 giây, 3 lượt độc lập/đề, chỉ Free Tier. Người chạy ghi phiên bản và cấu hình thực tế trong metadata. | [Quy trình pilot](../../docs/evaluation/execution-protocol.md) |
| Thử API | Thanh | Ngày 05/12/2026 chạy trên một contract mẫu riêng: nhận `{"findings":[]}`, tổng 840 token; một lần thử trước trả lỗi 503. Chỉ kiểm tra đường đi API, chưa phải kết quả benchmark. | |

## 3. Bộ đề benchmark

### 3.1. Thống kê

| Chỉ tiêu | Số lượng |
| --- | --- |
| Tổng số đề `official` | 13: L1-001 đến L1-008, L2-001 đến L2-005 |
| Theo nguồn | 5 lab, 4 bài cuối, 4 đề Mức 2 mới (3 biến thể từ đề Mức 1, 1 đề mới hoàn toàn) |
| Theo difficulty: Mức 1 / 2 / 3 / 4 | 8 / 5 / 0 / 0 (Mức 3, 4 ngoài phạm vi kỳ này) |
| Theo task severity: High / Medium / Low / Informational | 9 / 4 / 0 / 0 |
| Theo từng lỗi: High / Medium / Low / Informational | 18 lỗi: 9 / 7 / 2 / 0 (2 lỗi Low thuộc L2-001) |
| Kiểm chứng Docker | 13/13 đề, Docker `ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24 |

### 3.2. Danh sách đề và review chéo

Tác giả khác reviewer. Reviewer kiểm tra package, đáp án và số dòng, difficulty/severity, mô tả trung tính, chạy các test bắt buộc trong Docker rồi mới chuyển `official`. Chi tiết từng đề trong `reference/notes.md` của đề.

| Mã đề | Nguồn | Tác giả → reviewer | Mức, task severity, lỗi | Test pass trong Docker | Kết quả review |
| --- | --- | --- | --- | --- | --- |
| L1-001 ClubFund | Bài cuối | Khang → My | Mức 1, High; `access-control` ở `payout` | 4/4 (02/12) | Đạt |
| L1-002 Bank | Lab 1 | My → Thanh | Mức 1, High; `reentrancy` | 3/3 (06/12) | Đạt |
| L1-003 TokenVault | Lab 3 | Quang → Khang | Mức 1, High; `unchecked-call-return` (High × Medium) | 12/12 (07/12) | Lần đầu `changes_requested` vì thiếu exploit test cho V1; đạt sau khi bổ sung |
| L1-004 TeamWallet | Bài cuối | My → Thanh | Mức 1, Medium; vượt hạn mức chi (High × Low, chỉ treasurer khai thác được) | 3/3 (06/12) | Đạt |
| L1-005 RewardPool | Lab 4 | Thanh → Quang | Mức 1, High; V1 High, V2 Medium | 15/15, gồm 256 fuzz cases (06/12) | Lần đầu `changes_requested`: test V2 chưa chứng minh vượt trần gas, bản sửa gây DoS do giới hạn số staker; đạt sau khi sửa |
| L1-006 EventTickets | Bài cuối | Thanh → Quang | Mức 1, Medium (Medium × High) | 8/8 (05/12) | Đạt |
| L1-007 Treasury | Lab 2 | Khang → My | Mức 1, High; `access-control` ở `withdrawAll` | 4/4 (02/12) | Đạt |
| L1-008 MiniLending | Lab 5 | Khang → My | Mức 1, High; `business-logic` ở `withdrawCollateral` (kiểm tra sai thứ tự) | 4/4 (02/12) | Đạt |
| L2-001 EquipmentRental | Bài cuối | Quang → Khang | Mức 2, High; 5 lỗi: 1 High, 2 Medium, 2 Low | 16/16 (05/12) | Đạt; giữ Mức 2 vì mỗi lỗi nằm gọn trong một hàm; V2, V4 giữ Low vì chỉ ảnh hưởng hàm view báo giá |
| L2-002 MaintenanceFund | Biến thể từ L1-004 | My → Khang | Mức 2, Medium | 4/4 (12/12) | Đạt; giữ Mức 2 vì cùng lỗi, cùng logic nghiệp vụ với L1-004, chỉ đổi bối cảnh, tên và cách viết; bổ sung test luồng hợp lệ trên bản sửa theo góp ý của reviewer |
| L2-003 CredentialRegistry | Biến thể từ L1-006 | Thanh → My | Mức 2, Medium | 15/15 (09/12) | Đạt sau khi sửa `source` và mã `transformations`. Có Codex hỗ trợ triển khai/kiểm thử |
| L2-004 PawnDesk | Biến thể từ L1-008 | Khang → Quang | Mức 2, High; cùng lỗi `business-logic`, chuyển vào hàm nội bộ `_release` | 4/4 (11/12) | Đạt sau khi sửa câu trong notes phân loại sẵn cảnh báo phụ (trái luật chấm) |
| L2-005 QuestBoard | Đề mới | Quang → Thanh | Mức 2, High; `input-validation` (chấp nhận `business-logic`) | 4/4 (09/12); bản cuối 11/11, reviewer đã chạy Docker kiểm tra | Đạt; bổ sung test biên và làm rõ giả định nạp đủ quỹ |

## 4. Khó khăn và đề xuất

| Thành viên | Khó khăn / ảnh hưởng | Đề xuất / bước tiếp theo |
| --- | --- | --- |
| Khang, Quang | Chưa có quy tắc rõ khi nào bằng chứng kiểm chứng còn hiệu lực. Squash merge và force push làm đổi commit ID nên đề `official` có thể bị coi là mất kiểm chứng dù code và test không đổi; ngược lại, khó phân biệt thay đổi ảnh hưởng test (code, test, cấu hình, thư viện) với thay đổi chỉ ở ghi chú/trạng thái, dễ chạy lại Docker không cần thiết hoặc dùng nhầm bằng chứng cũ. | Trước mỗi đợt đánh giá, người chạy đối chiếu bản đã kiểm chứng với bản hiện tại theo [MVP mục 7.5](../../docs/architecture/mvp-specification.md#75-kết-quả-kiểm-chứng), ghi kết luận và chỉ chạy lại khi có thay đổi ảnh hưởng hoặc thiếu bằng chứng. Khi có runner thì ghi `result.json` và `forge.log` tự động cho mọi lần kiểm chứng. |
| Khang | Đặc tả MVP, ERD/use case, kiến trúc và luồng chấm viết song song nên lệch nhau: số use case (7 so với 5), cách lọc cảnh báo Slither, điều kiện để đề được chạy. Mỗi lần sửa phải dò nhiều tài liệu. | Đã sửa đặc tả MVP theo use case và quy trình xác nhận kiểm chứng. Mỗi quy tắc chỉ nên có một tài liệu gốc, các tài liệu khác dẫn link thay vì chép lại; reviewer kiểm tra các link liên quan khi duyệt. |
| Khang | Ranh giới mức khó chưa rõ với đề cần vài lệnh gọi tạo trạng thái trước khi khai thác (L1-008, L2-001, L2-004): dễ bị xếp lên Mức 3. | Tạm áp dụng một cách hiểu chung: lệnh gọi chỉ để tạo trạng thái không làm tăng mức, lỗi vẫn gọn trong một hàm. |
| Quang | CSV chấm thiếu cột `contract`, nên đề nhiều contract (Mức 3–4) không phân biệt được các hàm trùng tên. | Đã bổ sung cột `contract`; rà lại luật khớp vị trí khi có đề Mức 3–4. |
| Thanh | Chuẩn bị chạy Gemini gặp rào cản gói Paid và lỗi 503 trên một số project; lần thử API trên contract mẫu chưa đủ đại diện cho bộ đề. | Dùng cấu hình được nhóm duyệt, kiểm tra quota/quyền truy cập trên từng project; ghi lỗi và phiên bản thực chạy, không thay kết quả benchmark bằng lần thử API. |
| Thanh | Một số chi tiết lưu findings, lịch sử chấm và trạng thái đợt cần cụ thể hóa khi triển khai. | Dùng bộ kiến trúc đã chốt làm cơ sở, bổ sung hợp đồng dữ liệu khi viết runner/parser. |

## 5. Câu hỏi cần thầy xác nhận

| Câu hỏi | Kết luận từ câu trả lời của giảng viên |
| --- | --- |
| **Ranh giới Mức 2:** đề Mức 2 phải giữ nguyên logic nghiệp vụ của đề gốc, hay được đổi logic miễn cùng loại lỗi? (`level-2-boundary.md`) | |
| **Lưu trữ sau MVP:** MVP lưu đề trên Git và truy vết bằng commit. Sau MVP có nên giữ quy trình soạn/review trên Git và nhập đề `official` vào database, tăng phiên bản khi nội dung đổi? | |

## 6. Tiến độ Jira

| Thành viên | Số ticket | Done | In Review | To Do | Danh sách |
| --- | --- | --- | --- | --- | --- |
| My | 9 (7 task, 2 subtask review) | 8 | 0 | 1 | [Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-15%2CSCRUM-20%2CSCRUM-26%2CSCRUM-32%2CSCRUM-40%2CSCRUM-43%2CSCRUM-44%2CSCRUM-45%2CSCRUM-49%29) |
| Khang | 9 (7 task, 2 subtask review) | 7 | 1 | 1 | [Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-16%2CSCRUM-21%2CSCRUM-24%2CSCRUM-25%2CSCRUM-29%2CSCRUM-35%2CSCRUM-37%2CSCRUM-46%2CSCRUM-50%29) |
| Quang | 7 (5 task, 2 subtask review) | 5 | 0 | 2 | [Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-17%2CSCRUM-22%2CSCRUM-31%2CSCRUM-39%2CSCRUM-41%2CSCRUM-47%2CSCRUM-51%29) |
| Thanh | 10 (8 task, 2 subtask review) | 9 | 0 | 1 | [Jira](https://hcmus-graduation-k23.atlassian.net/issues/?jql=key%20in%20%28SCRUM-18%2CSCRUM-19%2CSCRUM-23%2CSCRUM-28%2CSCRUM-30%2CSCRUM-36%2CSCRUM-38%2CSCRUM-42%2CSCRUM-48%2CSCRUM-52%29) |
| **Tổng** | **35** | **29** | **1** | **5** | |

Các ticket To Do là phần chạy và chấm Gemini, chuyển sang giai đoạn kế tiếp (mục 7). Ticket In Review là đặc tả MVP.

## 7. Mục tiêu giai đoạn kế tiếp — Chạy và chấm Gemini pilot

- **Điều kiện bắt đầu:** thầy xác nhận ranh giới Mức 2 (mục 5), nhóm chốt lại mức khó của 13 đề.
- **Kế hoạch:** 13 đề `official` chia cho 4 người (3–4 đề/người), không chạy/chấm đề mình soạn hoặc chuyển; mỗi đề 3 lượt, tổng 39 lượt; chạy theo [quy trình pilot](../../docs/evaluation/execution-protocol.md).
- **Phụ trách:** mỗi người chạy và chấm phần được phân; Quang chia đề và tổng hợp kết quả.
