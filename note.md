# Rà soát docs/ sau task T2–T3 (tuần 1) – cập nhật 28/11/2026

Phạm vi: `benchmark-conventions/` (My, Khang), `benchmark-description/` (Thanh), `evaluation/` (Quang). Đối chiếu với biên bản 22/11 và `phan_cong.md`.

## 1. Lỗi kỹ thuật trong tài liệu (còn mở)

| #   | File                                     | Vấn đề                                                                                                                                                                                                                                                                                                                                                                                                              |
| --- | ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 7   | `evaluation/examples/sample-scoring.csv` | Thiếu cột `vuln_id` (id lỗi đáp án), `contract`, `ai_severity`, nên không tổng hợp được theo mức nghiêm trọng/từng lỗi bằng script (luật mục 4 yêu cầu). Cột `result` = `miss` đang gánh 4 nghĩa (FN, duplicate, secondary_warning, invalid_format)                                                                                                                                                                 |
| 8   | `scoring-rules.md` mục 2 và CSV          | Đã có bảng mã lý do (`wrong_type`, `wrong_file`, `wrong_contract`, `wrong_function`, `line_out_of_range`, `missing_line`) nhưng **chưa đủ**: thiếu các mã dùng ở mục 3 và CSV (`duplicate`, `severity_overrated`, `invalid_format`, `pending_review`, `FN`). CSV còn dùng `matches_answer`, `return_value_checked`, `secondary_warning` không có trong bảng. Cần gom mọi mã vào 1 bảng và cho CSV dùng đúng bảng đó |
| 9   | `naming-and-folder-structure.md` mục 7.2 | Mức 4 yêu cầu ghi tên + version thư viện vào `description.md`, nhưng `description.md` chỉ có 2–3 câu nghiệp vụ (biên bản + guideline của Thanh). Nên đưa thông tin thư viện vào phần chung của prompt hoặc file riêng gửi kèm                                                                                                                                                                                       |

## 2. Điểm lệch hướng / còn thiếu so với đề tài (còn mở)

### #10. "Sai thứ tự kiểm tra" bị gộp vào `business-logic`

**Hiện trạng** (nguồn: `answer-schema-and-severity-matrix.md`, gọi tắt là "tài liệu schema")

- Đề tài liệt kê 5 loại lỗi chọn làm (`project-overview.md:25`). Bảng mã 1.2 có mã riêng cho 4 loại: `reentrancy`, `access-control`, `unchecked-call-return`, `arithmetic-precision`.
- "Sai thứ tự kiểm tra" nằm chung trong `business-logic`, được mô tả là "Sai logic nghiệp vụ (sai thứ tự kiểm tra, sai điều kiện)" (dòng 44).
- Lab 5 (`MiniLending.withdrawCollateral`) đang gán `business-logic` (dòng 108).

**Gán Lab 5 là `business-logic` có hợp lý không?**

- **Phân loại: hợp lý.** Cách gán đúng quy tắc phân loại theo nguyên nhân gốc (dòng 58), và bảng 1.2 ghi rõ sai thứ tự kiểm tra thuộc mã này.
- **Chấm điểm: không bị ảnh hưởng.** "incorrect check order" có trong cột "Tên gọi khác" của `business-logic` (dòng 44). AI báo đúng thì vẫn quy đổi được và được tính TP.
- **Báo cáo: mâu thuẫn với chính tài liệu schema.**
  - Mục 1 ghi bảng mã dùng để "thống kê tỷ lệ tìm đúng theo từng loại lỗi" (dòng 20); mục 5 nhóm kết quả theo `vuln_type` (dòng 325).
  - Nhưng `business-logic` còn gồm cả sai điều kiện, sai kế toán… Vì vậy "sai thứ tự kiểm tra" là loại duy nhất trong 5 loại không tách riêng được tỷ lệ.
- **Kho đề: cũng không lọc riêng được.** Đề tài mô tả kho mẫu và bộ cấy lỗi đều chọn theo loại lỗi (`project-overview.md:7, 9`).
- **Lưu ý về nguồn:** yêu cầu thống kê theo từng loại lỗi đến từ tài liệu schema của nhóm (My viết), không phải từ đề tài hay biên bản.

**Hướng giải quyết**

| Phương án | Làm gì                                                                                                                                                                                                                                                              | Ưu                                                                                                                           | Nhược                                        |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------- |
| A         | Thêm mã `incorrect-check-order` (SWC: không có, OWASP: SC02), nâng bảng mã lên v1.1. Sửa bảng 1.2: bỏ "sai thứ tự kiểm tra" khỏi mô tả `business-logic` và chuyển tên gọi "incorrect check order" sang mã mới. Sửa enum trong 2 bản schema và `vuln_type` của Lab 5 | Thống kê và lọc riêng được, đúng mục đích ghi ở mục 1. Tài liệu schema đã có sẵn cơ chế tăng phiên bản khi thêm mã (dòng 60) | Phải sửa tài liệu và schema, rồi báo cả nhóm |
| B         | Giữ nguyên. Sửa mục 1 và mục 5 để ghi rõ loại này được thống kê chung trong `business-logic`                                                                                                                                                                        | Không phải sửa schema                                                                                                        | Không đo riêng được loại thứ 5               |

**Nếu chọn A: giữ đúng tiêu chí "đúng loại lỗi" khi chấm**

- Vấn đề: TP yêu cầu đúng loại lỗi (biên bản mục 1). Sau khi tách mã, Lab 5 có `vuln_type` = `incorrect-check-order`. Nếu AI chỉ mô tả chung chung là "logic error", tên này quy đổi về `business-logic`, khác mã đáp án nên bị tính **sai loại**. Trong khi theo bảng v1 hiện tại, AI vẫn được tính đúng.
- Cách xử lý: dùng cơ chế có sẵn `accepted_alt_types` (tài liệu schema dòng 59, 163). Đề loại này ghi:

```json
"vuln_type": "incorrect-check-order",
"accepted_alt_types": ["business-logic"]
```

- Kết quả:
  - AI báo "incorrect check order" hay "logic error" đều được tính đúng loại. Như vậy tách mã **không làm khó AI hơn** so với v1.
  - Khi thống kê, lỗi vẫn được đếm theo `vuln_type` của đáp án (`incorrect-check-order`), nên vẫn tách riêng được tỷ lệ.
- Cột "Tên gọi khác" của mã mới bắt đầu với "incorrect check order" (chuyển từ `business-logic` sang). Quang bổ sung thêm khi gặp tên mới lúc chấm (tài liệu schema dòng 336).

**Cần chốt:** cả nhóm chọn A hay B, trước khi chuyển Lab 5 thành đề.

### #11. Chưa định nghĩa thông tin của lượt chạy (run metadata)

**Hiện trạng**

- Mới có quy ước lưu **output** của AI (`ket_qua/<model>/<task_id>/run_<n>.json`), tức câu trả lời.
- Chưa ai quy định lưu **điều kiện chạy**: model nào, chạy lúc nào, cấu hình gì, prompt bản nào, tốn bao nhiêu token.
- Hiểu đơn giản: giống làm thí nghiệm mà chỉ ghi kết quả, không ghi điều kiện. Khi kết quả lạ thì không biết do đâu, và cũng không làm lại được.

**Vì sao cần**

- **Chi phí:** đề tài yêu cầu dashboard báo chi phí (`project-overview.md:15`), nên phải có số token của từng lượt.
- **Phiên bản prompt:** prompt sẽ còn sửa nhiều lần. Ví dụ tuần sau Thanh sửa prompt: lượt 1–2 chạy bản cũ, lượt 3–5 chạy bản mới, nhưng 5 file `run_<n>.json` trông giống hệt nhau. Khi tính trung bình 5 lượt sẽ trộn hai điều kiện khác nhau mà không ai biết.
- **Tái lập:** hội đồng hỏi "chạy lại có ra như vậy không?" thì phải có đủ cấu hình để chạy lại.
- **Không bổ sung sau được:** lượt đã chạy mà không ghi thì mất luôn thông tin (nhất là số token), nên phải chốt trước lượt chạy thử Gemini đầu tiên.

**Hướng giải quyết:** mỗi lượt có thêm file `run_<n>.meta.json` đặt cạnh `run_<n>.json`.

| Attribute                       | Ví dụ                         | Ý nghĩa                                                                                                           |
| ------------------------------- | ----------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `model`                         | `"<model id chính xác>"`      | Tên model đầy đủ cả phiên bản (nhà cung cấp có thể cập nhật model mà vẫn giữ tên gọi)                             |
| `mode`                          | `"single_prompt"` / `"agent"` | Đề tài có 2 chế độ đánh giá, kết quả phải tách riêng                                                              |
| `run_at`                        | `"2026-11-30T14:05:00+07:00"` | Thời điểm chạy                                                                                                    |
| `config`                        | `{"temperature": 1.0}`        | Cấu hình đã cố định, để chứng minh mọi lượt chạy cùng điều kiện                                                   |
| `prompt_version`                | `"v1"`                        | Lượt này dùng prompt bản nào                                                                                      |
| `task_sha256`                   | `"3f9a…"`                     | "Dấu vân tay" của `task.sol` đã gửi. Nếu đề bị sửa sau khi chạy thì hash khác, biết ngay lượt đó chạy trên bản cũ |
| `input_tokens`, `output_tokens` | `2150`, `830`                 | Số token vào/ra, dùng để tính chi phí                                                                             |
| `cost_usd`                      | `0.004`                       | Số tiền của lượt = token × đơn giá **tại thời điểm chạy** (giá có thể đổi sau, nên lưu luôn số tiền)              |

- Không đưa `answer_key_version` vào file này. Lúc chạy AI chưa dùng đến đáp án; đáp án chỉ dùng khi chấm và còn có thể chấm lại. Phiên bản đáp án nên ghi trong bảng chấm của Quang (scoring-rules mục 5 đã yêu cầu chấm cùng một phiên bản đáp án).

**Cần chốt**

1. Thêm/bớt attribute.
2. Ai phụ trách: Quang (định dạng kết quả) hay Thanh (prompt).
3. Cách lấy số token khi chạy trên Google AI Studio/API.
4. Cách đánh phiên bản prompt (vd `v1`, `v2` hoặc commit hash của file prompt).

### #12. Lab 4 có lỗi DoS phụ

**Hiện trạng** (code: `learning/week02/khang/.../RewardPool.sol`)

- Lỗi chính trong đáp án: chia trước nhân (`arithmetic-precision`) ở `RewardPool.distribute`.
- `stake()` ai cũng gọi được, chỉ cần gửi > 0 wei, và mỗi địa chỉ mới bị `push` vào mảng `stakers`.
- `distribute()` (chỉ owner gọi) chạy vòng lặp qua **toàn bộ** mảng `stakers`.

**Lỗi DoS hoạt động thế nào**

- Kẻ xấu dùng rất nhiều địa chỉ, mỗi địa chỉ stake 1 wei, làm mảng `stakers` phình to.
- Vòng lặp tốn gas theo số phần tử. Khi vượt giới hạn gas của block thì `distribute()` luôn revert, owner không chia thưởng được nữa.
- Code không có cách xóa phần tử khỏi mảng nên bị kẹt vĩnh viễn (`denial-of-service`).

**Vì sao cần xử lý**

- Checklist 8.4 yêu cầu đề "không có lỗi phụ", nên Lab 4 hiện **chưa đạt**.
- Nếu AI báo lỗi DoS ở mức High/Medium, cảnh báo này không khớp lỗi nào trong đáp án. Theo scoring-rules mục 3: phải rà soát thủ công, xác nhận là lỗi thật thì bổ sung vào đáp án rồi **chấm lại mọi lượt** đã lưu.
- Ví dụ: Gemini lượt 2 báo chia trước nhân (khớp `V1`, ghi `TP`) và DoS (không khớp). Cảnh báo DoS bị treo `pending_review`, và điểm chính thức của đề chưa tổng hợp được cho đến khi rà soát xong.
- Nếu người chấm bỏ qua bước rà soát thì AI bị tính **FP oan**. Đã biết trước thì nên xử lý trước khi chạy.
- Ghi chú Slither: `slither-report.md` có thêm cảnh báo `msg-value-loop` ở `distribute()`. Đây là cảnh báo khác, không phải lỗi DoS; cần lưu ý khi so với Slither.

**Hướng giải quyết**

| Phương án | Làm gì                                                              | Ưu                         | Nhược                                                                                                                                                                                                                         |
| --------- | ------------------------------------------------------------------- | -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A         | Sửa code để bỏ lỗi DoS (vd giới hạn số staker), đề chỉ còn 1 lỗi    | Đúng checklist, đáp án gọn | Phải chạy lại Foundry test xem lỗi chính còn khai thác được không; cách sửa không được để lộ gợi ý (tên biến, comment)                                                                                                        |
| B         | Giữ code, thêm lỗi `V2` (`denial-of-service`) vào `answer_key.json` | Không đụng code            | `V2` phải có `exploit_test` (schema bắt buộc), nên phải viết thêm Foundry test DoS; phải nới checklist 8.4; phải tra ma trận để gán mức (`distribute` chỉ owner gọi, cần rất nhiều địa chỉ, nên nhiều khả năng là Low/Medium) |

- Nếu chọn B: `V2` mức **Low** thì AI bỏ sót không ảnh hưởng Recall chính, chỉ ảnh hưởng Recall toàn bộ. `V2` mức **Medium** thì tính vào Recall chính, AI phải tìm được cả 2 lỗi mới đạt 100%.

**Ai quyết:** Thanh (người chuyển Lab 4). My đã nêu ở mục 6.2 tài liệu schema.

### #13. Lệch dòng > 2 bị phạt 2 lần

**Hiện trạng**

- Biên bản: tìm đúng = đúng loại + đúng hàm + dòng lệch ±2.
- Luật của Quang (scoring-rules mục 2–3): thiếu 1 điều kiện thì không ghép cặp. Cảnh báo High/Medium không ghép được thì rà soát thủ công, xác nhận sai thì ghi **FP**; lỗi đáp án không có cặp thì ghi **FN**.
- Ví dụ Lab 3, lượt 3: đáp án dòng 17 (hợp lệ 15–19), AI báo đúng loại, đúng hàm nhưng dòng 14 (lệch 3). Kết quả: TP = 0, FP = 1, FN = 1, nên Recall 0%, Precision 0%.

**Vấn đề**

- Đúng biên bản, nhưng lần "gần đúng" này bị trừ ở **cả hai** chỉ số, nặng ngang AI báo một lỗi bịa ở hàm không liên quan.
- Báo cáo sẽ không phân biệt được "AI hiểu sai" với "AI hiểu đúng, chỉ lệch dòng".
- Câu hỏi nghiên cứu là "AI hiểu lỗi hay chỉ nhớ mẫu". AI chỉ ra đúng loại lỗi, đúng hàm là dấu hiệu AI có hiểu, nên số lần gần đúng theo từng mức khó là thông tin có giá trị cho phần phân tích.

**Hướng giải quyết **

| Hạng mục     | Nội dung                                                                                                                                                                                                                                                                           |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Luật         | **Không đổi**: giữ ±2 theo biên bản, kết quả vẫn là FP + FN                                                                                                                                                                                                                        |
| Nhãn mới     | `near_miss`, chỉ để thống kê riêng                                                                                                                                                                                                                                                 |
| Định nghĩa   | Cảnh báo đúng loại (sau quy đổi) + đúng file + đúng contract + đúng hàm, nhưng `line` nằm **ngoài** khoảng `line_start − 2 … line_end + 2`. Không áp dụng khi `line` = `null` (đã có mã `missing_line`). Tương đương trường hợp cảnh báo chỉ có duy nhất lý do `line_out_of_range` |
| Cách ghi     | Trên dòng `FP` của cảnh báo đó trong bảng chấm, cột `reason` ghi `near_miss`. Lỗi đáp án tương ứng vẫn ghi `FN`. Không ảnh hưởng Recall/Precision                                                                                                                                  |
| Cách báo cáo | Chỉ số phụ: số lần `near_miss` theo `difficulty` và theo model (vd "Mức 2: 3 lần gần đúng / 20 lượt"), đặt cạnh Recall/Precision                                                                                                                                                   |
| Ai làm       | Quang thêm `near_miss` vào bảng mã lý do mục 2 của `scoring-rules.md` (làm cùng lúc với #8) và dùng mã này trong cột `reason` của CSV                                                                                                                                              |

### #15. AI tìm đúng nhưng tự gán nhãn Low vẫn bị tính FN

| Mục        | Nội dung                                                                                                                                                                                                                                                                         |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hiện trạng | `scoring-rules.md` dòng 76: nếu AI chỉ báo lỗi đáp án High/Medium ở mức Low/Informational thì lỗi đáp án vẫn là `FN`                                                                                                                                                             |
| Ví dụ      | Lab 1 (đáp án `reentrancy`, High). AI báo `reentrancy` ở `Bank.withdraw` dòng 15, nhưng tự ghi `severity: Low` → theo luật hiện tại: FN, Recall 0%                                                                                                                               |
| Vấn đề     | Biên bản định nghĩa tìm đúng = đúng loại + đúng hàm + dòng ±2, **không** có điều kiện về mức nghiêm trọng AI tự gán. Luật hiện tại đo khả năng "xếp hạng mức độ" chứ không còn đo khả năng "tìm lỗi"                                                                             |
| Đề xuất    | (1) So khớp mọi cảnh báo với đáp án trước, khớp thì là TP bất kể nhãn AI. (2) Chỉ cảnh báo **không khớp** lỗi nào mới lọc theo `severity` AI báo (High/Medium → FP; Low/Info → review thủ công). (3) Có thể thống kê riêng số lần AI gán sai mức nghiêm trọng như một chỉ số phụ |
| Cần chốt   | My trao đổi với Quang                                                                                                                                                                                                                                                            |

## 4. Nhắc việc cho thành viên khác

| Người   | Việc                                                                                                                                                                                                                                       |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Khang   | Biết: `id` lỗi đổi thành `V1` (#1), trên `dev` đã sửa `id` và đổi tên `answer.json` → `answer_key.json` cho `L1-001`, `L1-003` (#2, pull lại `dev`); thông tin thư viện mức 4 (#9)                                                         |
| Quang   | Bổ sung cột CSV, gom **mọi** mã `reason`/`result` vào một bảng và cho CSV dùng đúng bảng đó (#7, #8); #15; bỏ cụm "để đối chiếu với quy ước mẫu số của tài liệu đáp án" ở `scoring-rules.md` dòng 95 (mẫu số đã thống nhất theo Quang, #5) |
| Thanh   | Quyết định lỗi DoS phụ Lab 4 (#12); prompt chuẩn hóa cần yêu cầu output có trường `file` cho mức 4 (theo luật Quang)                                                                                                                       |
| Cả nhóm | Chốt #10, #11 trong buổi họp nội bộ                                                                                                                                                                                                        |
