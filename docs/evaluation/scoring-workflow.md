# Luồng chấm điểm

Tài liệu chi tiết liên quan:

- [Quy trình chạy Gemini pilot](execution-protocol.md)
- [Quy tắc chấm điểm](scoring-rules.md)
- [Bảng mã chấm điểm](scoring-codes.md)
- [Checklist đầu vào không lộ đề](../benchmark-description/input-disclosure-checklist.md)

`[ĐX]` Tài liệu này mô tả luồng tổng thể 5 bước từ kiểm chứng đề đến xuất bảng chấm CSV (kèm nhánh xử lý khi AI sai định dạng và khi hết ngân sách/quota). Các quy tắc chi tiết của từng bước nằm ở tài liệu chuyên biệt tương ứng để tránh lặp nội dung.

> **Dự thảo theo góp ý tại [Q&A, mục 5](../Q&A.md):** Recall và Precision cộng dồn số đếm rồi chia. Lượt hỏng (`invalid_format`, `no_response`) sinh `FN`, tính vào tổng số lượt và ghi riêng số lượt hỏng. Lượt chưa chạy do hết ngân sách/quota không được chấm. Chi tiết tại [quy tắc chấm điểm](scoring-rules.md#4-tính-và-tổng-hợp-điểm).

## 1. Sơ đồ hoạt động (Activity Diagram)

```mermaid
flowchart TD
    START(["Bắt đầu"]) --> EVIDENCE["1. Người chạy xem bằng chứng pass và đối chiếu thay đổi"]
    EVIDENCE --> D_REUSE{"Xác nhận bằng chứng còn hiệu lực?"}
    D_REUSE -->|"Có"| D_ELIGIBLE
    D_REUSE -->|"Không, thiếu hoặc không chắc"| STEP1["Kiểm chứng lại bằng Foundry trong Docker"]
    STEP1 --> SAVE_VERIFY["Lưu result.json và forge.log theo task_commit trong results/verification/"]
    SAVE_VERIFY --> D_FORGE{"Forge test xanh?"}
    D_FORGE -->|"Không"| REJECT_BANK["Chưa vào kho, trả về người soạn sửa"]
    REJECT_BANK --> END_BLOCK(["Dừng đề"])
    D_FORGE -->|"Có"| IN_BANK["Đề đạt kiểm chứng; người review quyết định status trên Git"]
    IN_BANK --> D_ELIGIBLE{"Đề official và người chạy xác nhận bằng chứng pass còn hiệu lực?"}
    D_ELIGIBLE -->|"Không"| BLOCK_ELIGIBLE["Chặn đánh giá, yêu cầu review hoặc kiểm chứng lại và lưu bản ghi mới"]
    BLOCK_ELIGIBLE --> END_BLOCK

    D_ELIGIBLE -->|"Có"| STEP2["2. Kiểm tra lại đề sạch (không comment/SPDX/NatSpec, tên task.sol, checklist không lộ đề — không sửa file)"]
    STEP2 --> D_CLEAN{"Đạt kiểm tra đề sạch?"}
    D_CLEAN -->|"Không"| BLOCK_CLEAN["Chặn đề, trả người soạn sửa, cập nhật số dòng đáp án và kiểm chứng lại"]
    BLOCK_CLEAN --> END_BLOCK
    D_CLEAN -->|"Có"| SNAPSHOT["Chốt snapshot input/task.sol và mô tả"]

    SNAPSHOT -->|"Lặp từng lượt AI (3-5 lượt/đề, pilot 3 lượt)"| D_BUDGET{"Còn ngân sách / quota?"}
    SNAPSHOT -->|"Song song (1 lượt/đề)"| SLITHER["3b. Chạy Slither (Docker) trên cùng input/task.sol"]

    D_BUDGET -->|"Không"| STOP_BUDGET["Dừng gửi, ghi đề và lượt chưa chạy vào nhật ký đợt"]
    STOP_BUDGET --> BATCH_INC["Đánh dấu đợt incomplete (không chấm lượt chưa chạy)"]
    BATCH_INC --> END_STOP(["Dừng đợt"])

    D_BUDGET -->|"Có"| SEND_AI["3a. Gửi request độc lập tới AI"]
    SEND_AI --> D_CONTENT{"Nhận được nội dung?"}

    D_CONTENT -->|"Không"| D_RETRY{"Đã thử lại đủ 3 lần?"}
    D_RETRY -->|"Chưa (tối đa 3 lần)"| RETRY["Gửi lại request mới (cùng run_number)"]
    RETRY --> D_CONTENT
    D_RETRY -->|"Đủ 3 lần"| NO_RESP["Ghi no_response, sinh FN cho mỗi lỗi High/Medium, tính lượt hỏng"]
    NO_RESP --> STEP5

    D_CONTENT -->|"Có"| SAVE_RAW["Lưu nguyên văn phản hồi (run_n.json)"]
    SAVE_RAW --> STEP4["4. Đọc phản hồi thành danh sách cảnh báo (Parser)"]
    STEP4 --> D_PARSE{"Định dạng JSON hợp lệ?"}

    D_PARSE -->|"Không"| INVALID["Ghi invalid_format, chấm như lượt 0 cảnh báo"]
    INVALID --> STEP5
    D_PARSE -->|"Có"| PARSED["Lưu danh sách cảnh báo tách biệt với phản hồi gốc"]
    PARSED --> STEP5

    SLITHER --> D_SLITHER{"Slither phân tích thành công và output hợp lệ?"}
    D_SLITHER -->|"Không"| SLITHER_ERROR["Ghi log lỗi, chưa chấm Slither, không sinh findings rỗng hay FN"]
    D_SLITHER -->|"Có"| SLITHER_NORM["Lưu output gốc, chuẩn hóa findings, tách cảnh báo phụ để review"]
    SLITHER_NORM --> STEP5

    STEP5["5. Chấm điểm: đối chiếu đáp án và rà soát thủ công"] --> D_MORE_RUNS{"Còn lượt chưa chạy?"}
    D_MORE_RUNS -->|"Có"| D_BUDGET
    D_MORE_RUNS -->|"Không"| CSV["Xuất CSV kết quả và tổng hợp điểm"]
    CSV --> END_OK(["Kết thúc"])
```

## 2. Sơ đồ tuần tự (Sequence Diagram)

```mermaid
sequenceDiagram
    actor NCV as Nghiên cứu viên
    participant RUN as Runner
    participant API as Gemini API
    participant SLI as Slither (Docker)
    participant PRS as Parser
    participant SCO as Bộ chấm
    participant CSV as CSV kết quả

    Note over NCV,RUN: Bước 1 - Kết quả Foundry lưu riêng trong results/verification/ theo task_commit, người review đổi status trên Git

    NCV->>RUN: Khởi chạy đợt đánh giá
    NCV->>NCV: Xem bằng chứng pass, commit nguồn và đối chiếu code, test, cấu hình, dependency
    alt Thiếu bằng chứng, commit sai hoặc không chắc tính tương đương
        NCV->>NCV: Kiểm chứng lại, lưu bản ghi mới cùng task_commit thực tế và log
    end
    opt Bằng chứng pass đã được xác nhận còn hiệu lực
        NCV->>RUN: Xác nhận cho phép chạy, tham chiếu input_review_evidence
    end
    Note over NCV,RUN: Kiểm chứng lại fail thì không xác nhận và chưa được đánh giá
    RUN->>RUN: Kiểm tra đề official và đã có xác nhận của người chạy
    break Đề chưa official hoặc người chạy chưa xác nhận bằng chứng pass còn hiệu lực
        RUN-->>NCV: Chặn AI và Slither, kiểm chứng lại nếu không xác minh được, lưu bản ghi mới
    end
    RUN->>RUN: Bước 2 - Kiểm tra lại đề sạch (không còn comment/SPDX/NatSpec, tên task.sol, chạy lại checklist, không sửa file)

    alt Kiểm tra đề sạch không đạt
        RUN-->>NCV: Chặn đề, trả người soạn sửa, cập nhật số dòng đáp án và kiểm chứng lại
    else Đạt kiểm tra đề sạch
        RUN->>RUN: Chốt snapshot input/task.sol và gói đầu vào

        par Bước 3a - AI giải đề (lặp 3-5 lượt/đề, pilot 3 lượt)
            loop Từng lượt chạy độc lập
                alt Hết ngân sách hoặc quota
                    RUN->>RUN: Dừng gửi, ghi đề và lượt chưa chạy vào nhật ký đợt, đánh dấu batch incomplete
                    RUN-->>NCV: Báo dừng đợt (không đổi model, tài khoản hay billing)
                else Còn ngân sách và quota
                    RUN->>API: Gửi request độc lập (prompt + description + task.sol)
                    alt Không nhận được nội dung
                        RUN->>API: Thử lại tối đa 3 lần bằng request mới (cùng run_number)
                    end
                    alt Vẫn không có nội dung sau khi hết số lần thử
                        Note over RUN,API: Hết 3 lần thử lại vẫn rỗng/lỗi → ghi no_response, tiếp tục lượt sau nếu còn ngân sách/quota
                        RUN->>SCO: Chuyển nhật ký no_response, ghi một FN cho mỗi lỗi High/Medium, tính lượt hỏng
                    else Có nội dung từ lần đầu hoặc sau khi thử lại
                        API-->>RUN: Trả phản hồi thô
                        RUN->>RUN: Lưu nguyên văn run_n.json và metadata.json
                        RUN->>PRS: Bước 4 - Chuyển phản hồi thô để đọc
                        alt Phản hồi sai định dạng
                            PRS-->>RUN: Báo invalid_format (giữ nguyên run_n.json)
                            RUN->>SCO: Ghi nhận lượt invalid_format (chấm như 0 cảnh báo)
                        else Định dạng JSON hợp lệ
                            PRS-->>SCO: Trả danh sách cảnh báo đã tách (lưu riêng với phản hồi gốc)
                        end
                    end
                end
            end
        and Bước 3b - Slither chạy song song (1 lượt/đề)
            RUN->>SLI: Chạy Slither trên cùng snapshot input/task.sol
            SLI-->>RUN: Trả JSON gốc hoặc lỗi thực thi, phiên bản và câu lệnh chạy
            alt Slither phân tích thành công và output hợp lệ
                RUN->>PRS: Lưu slither-output.json và chuẩn hóa riêng thành findings.json
                PRS->>SCO: Chuyển findings và phần cần review
            else Lỗi biên dịch, thực thi hoặc output không đọc được
                RUN-->>NCV: Ghi metadata và log lỗi, chưa chấm Slither, không sinh findings rỗng hoặc FN
            end
        end

        SCO->>SCO: Bước 5 - Đối chiếu answer_key.json (đúng loại, đúng hàm, sai số ±2 dòng)
        SCO-->>NCV: Chuyển các cảnh báo pending_review để rà soát thủ công
        NCV->>SCO: Cập nhật kết quả rà soát (FP, excluded hoặc bổ sung đáp án)
        SCO->>CSV: Ghi các dòng kết quả (TP, FP, FN, duplicate, invalid_format, no_response)
        CSV-->>NCV: Xuất bảng chấm CSV và tổng hợp điểm so sánh AI với Slither
    end
```

## 3. Chi tiết từng bước

### Bước 1. Kiểm chứng đề và xác nhận hiệu lực trước đánh giá

- **Tác nhân:** Người soạn đề, reviewer, người chạy đánh giá và Foundry (Docker). Trước đợt chạy, có thể dùng lại bằng chứng pass sau đối chiếu theo MVP mục 7.5; không xác minh được thì kiểm chứng lại. Đây là quy trình thủ công.
- **Đầu vào:** Thư mục đề ở trạng thái `reviewed` (hoặc `official` khi cần kiểm chứng lại trước đánh giá) gồm `task.sol`, `description.md`, `answer_key.json` và `reference/` (có `exploit_test` cho mọi lỗi).
- **Đầu ra:** Mỗi lần kiểm chứng, kể cả fail, lưu `result.json` và `forge.log` riêng tại `results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/`, theo [đặc tả MVP, mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng). Bản ghi chứa kết quả từng `exploit_test`, commit nguồn đầy đủ thực sự dùng khi test, môi trường và thời gian chạy; không ghi đè lần trước. Hệ thống không tự đổi `status`. Người review dựa trên bằng chứng để đổi `reviewed` → `official`, hoặc yêu cầu sửa khi test fail. `reference/notes.md` có thể ghi nhận xét và tham chiếu bản ghi, không thay thế kết quả kiểm chứng do máy tạo.
- **Tài liệu chi tiết:** [Quy ước trạng thái đề, mục 3.6](../benchmark-conventions/answer-schema-and-severity-matrix.md#36-trạng-thái-đề-status), [Đặc tả MVP — UC-02](../architecture/mvp-specification.md#43-uc-02-kiểm-chứng-đề).

### Bước 2. Kiểm tra lại đề sạch trước khi gửi cho AI

`[ĐX]` Bước xác minh bắt buộc trước khi gửi đề sang AI và Slither để đảm bảo không lộ đề trên đúng bản đầu vào thực tế, **không chỉnh sửa mã nguồn lúc chạy** (vì `task.sol` đã được bỏ comment ngay từ khâu soạn đề và số dòng trong `answer_key.json` được tính trên chính file đó).

- **Tác nhân:** Nghiên cứu viên (người chạy), Runner.
- **Đầu vào:** Đề có `status: official` (không do người chạy soạn/chuyển), bằng chứng pass được người chạy xác nhận còn hiệu lực theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng), và [prompt chuẩn](evaluation-prompt.md). `task_commit` giữ commit đã test; không cần bằng commit hiện tại. Ghi đối chiếu vào `input_review_evidence`; không xác minh được thì kiểm chứng lại, fail chưa chạy AI/Slither.
- **Đầu ra:** Xác nhận đầu vào sạch (không còn comment `//`, `/* ... */`, NatSpec hay dòng SPDX; file tên `task.sol`; đạt lại [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md)) và gói snapshot nguyên bản (`input/task.sol`, `input/description.md`, `input/prompt.txt`, `request-manifest.json`, `request.json`, mã SHA-256) kèm bản ghi kiểm tra nội bộ. Nếu không đạt, **chặn đề** và trả về người soạn đề sửa, cập nhật lại số dòng đáp án rồi kiểm chứng lại trước khi chạy.
- **Tài liệu chi tiết:** [Quy trình chạy — mục 3 (Đóng gói đầu vào)](execution-protocol.md#3-đóng-gói-đầu-vào), [Checklist đầu vào không lộ đề](../benchmark-description/input-disclosure-checklist.md).

### Bước 3. Chạy AI và Slither song song trên cùng đề

`[ĐX]` AI và Slither cùng kiểm định đúng một bản snapshot `input/task.sol` sau bước 2; hai nhánh chạy độc lập với nhau, trong đó nhánh AI kiểm tra ngân sách/quota trước mỗi lượt và xử lý thử lại khi không nhận được nội dung.

- **Tác nhân:** Nghiên cứu viên, Runner, Gemini API, Slither (Docker).
- **Đầu vào:** Snapshot đầu vào đã làm sạch từ bước 2 và cấu hình đợt chạy (model, số lượt `[BB]` 3–5 lượt/đề — pilot dùng 3 lượt, giới hạn ngân sách/quota).
- **Đầu ra:**
  - **Nhánh AI:** thư mục từng lượt `results/<batch-id>/<model-slug>/<task_id>/run-<n>/` chứa phản hồi thô `run_<n>.json` (khi có nội dung), `metadata.json` và `run-<n>-log.md` (khi có lỗi/thử lại). Nếu hết ngân sách hoặc quota thì dừng gửi, ghi danh sách đề/lượt chưa chạy vào nhật ký đợt và đánh dấu đợt `incomplete`; không chấm phần chưa chạy. Nếu thử lại đủ 3 lần vẫn không có nội dung thì ghi `no_response`, sinh một `FN` cho mỗi lỗi High/Medium trong đáp án, tính lượt này vào tổng số lượt và số lượt hỏng, tiếp tục lượt sau nếu còn ngân sách/quota.
  - **Nhánh Slither:** 1 lượt tất định tại `results/<batch-id>/slither/<task_id>/run-1/`, lưu `slither-output.json`, `findings.json` khi chuẩn hóa được, phiên bản/lệnh/mã thoát trong metadata/log theo [quy trình Slither](execution-protocol.md#chạy-slither). Lỗi công cụ không thay bằng findings rỗng hay FN.
- **Tài liệu chi tiết:** [Quy trình chạy — mục 4 (Thực hiện ba lượt độc lập)](execution-protocol.md#4-thực-hiện-ba-lượt-độc-lập), [Chạy Slither](execution-protocol.md#chạy-slither), [mục 5 (Không phản hồi và thử lại)](execution-protocol.md#5-không-phản-hồi-và-thử-lại), [Hết ngân sách hoặc quota](execution-protocol.md#hết-ngân-sách-hoặc-quota), [mục 6 (Lưu và bàn giao kết quả)](execution-protocol.md#6-lưu-và-bàn-giao-kết-quả).

### Bước 4. Đọc phản hồi thành danh sách cảnh báo

`[ĐX]` Tách riêng khâu đọc và kiểm tra cấu trúc phản hồi trước khi chấm; phản hồi gốc không bao giờ bị sửa đổi.

- **Tác nhân:** Parser (bộ đọc phản hồi), Runner.
- **Đầu vào:** Phản hồi gốc `run_<n>.json` (nhánh AI) và đầu ra thô của Slither (nhánh Slither).
- **Đầu ra:** Danh sách cảnh báo chuẩn hóa (`findings`) lưu thành file tách biệt với phản hồi gốc, kèm trạng thái `format_check` trong `metadata.json`. Phản hồi AI sai định dạng bị đánh dấu `invalid_format` để chấm như lượt không có cảnh báo; cảnh báo Slither được lọc giữ High/Medium cho điểm chính.
- **Tài liệu chi tiết:** [Quy trình chạy — Đọc phản hồi thành danh sách cảnh báo](execution-protocol.md#đọc-phản-hồi-thành-danh-sách-cảnh-báo), [Chạy Slither](execution-protocol.md#chạy-slither), [Quy tắc chấm điểm — Định dạng phản hồi AI](scoring-rules.md#định-dạng-phản-hồi-ai).

### Bước 5. Chấm điểm, rà soát và xuất CSV

- **Tác nhân:** Bộ chấm (tự động ghép cặp), Nghiên cứu viên và Người quản lý kho đề (rà soát thủ công).
- **Đầu vào:** Danh sách cảnh báo từ bước 4 (AI và Slither), `answer_key.json`, bảng mã loại lỗi và nhật ký lượt chạy (`run-<n>-log.md`).
- **Đầu ra:** Bảng chấm CSV với đầy đủ dòng `TP`, `FP`, `FN`, `duplicate`, `invalid_format`, `no_response`, `excluded` (sau khi xử lý hết `pending_review`) và kết quả tổng hợp so sánh AI với Slither.
- **Tài liệu chi tiết:** [Quy tắc chấm điểm — mục 2 đến mục 5](scoring-rules.md#2-đối-chiếu-phát-hiện-với-đáp-án), [Bảng mã chấm điểm](scoring-codes.md), [Bảng chấm mẫu CSV](examples/sample-scoring.csv).
- **Tổng hợp:** Recall và Precision cộng dồn theo phạm vi; lượt hỏng đóng góp `FN`. Báo số đếm kèm phần trăm, FP trung bình mỗi đề, độ ổn định, số lượt hỏng theo model, chi phí và token trên mỗi đề tìm đúng theo [mục 4 luật chấm](scoring-rules.md#4-tính-và-tổng-hợp-điểm).
