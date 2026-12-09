# Quy tắc chấm điểm kết quả kiểm định smart contract

Định dạng đáp án và cách gán mức nghiêm trọng đã được đối chiếu ngày 26/11/2026. [Quy ước đáp án và ma trận nghiêm trọng](../benchmark-conventions/answer-schema-and-severity-matrix.md) · [JSON Schema v1.0](../benchmark-conventions/schema/answer_key.schema.json)

Bộ hướng dẫn chạy Gemini của SCRUM-19 đang ở trạng thái dự thảo, đã chạy thử API và chờ nhóm duyệt: [prompt](evaluation-prompt.md) · [quy trình chạy](execution-protocol.md) · [checklist bàn giao](evaluation-readiness-checklist.md). Tổng quan 5 bước và sơ đồ xem tại [luồng chấm điểm](scoring-workflow.md) (dự thảo). Luật chấm bên dưới vẫn là tài liệu đối chiếu kết quả.

## 1. Chuẩn bị dữ liệu cho mỗi lượt chấm

| Dữ liệu          | Cách sử dụng                                                                                                                                                   |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Bản đề           | `[BB]` AI nhận mã nguồn Solidity của đề, thường là `task.sol`, và 2–3 câu mô tả chức năng. Người chấm đối chiếu số dòng trên đúng bản mã nguồn đã gửi cho AI.  |
| Đáp án nội bộ    | Dùng `answer_key.json` theo schema v1.0. Trong mảng `vulnerabilities`, mỗi `id` định danh một lỗi. Dùng `severity` của từng lỗi để xác định phạm vi tính điểm. |
| Kết quả chạy AI  | `[ĐX]` Người chạy bàn giao thư mục theo model, đề và lượt. Mỗi lượt chứa phản hồi gốc, nhật ký chạy hoặc cả hai theo quy tắc bên dưới.                             |
| Bảng mã loại lỗi | Dùng nội bộ cùng với đáp án. Tra mục 1.2 của quy ước đáp án để quy đổi tên lỗi do AI hoặc Slither báo.                                                         |

### Thư mục kết quả bàn giao để chấm

`[ĐX]` Mỗi cặp model và đề có 3–5 lượt theo kế hoạch. Mỗi lượt đã thực hiện có thư mục `<thư mục kết quả>/<model>/<task_id>/run-<n>/`, trong đó `<n>` là `run_number`. Các lần thử lại thuộc cùng thư mục và cùng số lượt.

```text
results/gemini/L1-003/
├── run-1/
│   ├── run_1.json
│   └── run-1-log.md
├── run-2/
│   └── run_2.json
└── run-3/
    └── run-3-log.md
```

- `run_<n>.json` lưu nguyên văn nội dung AI trả về, kể cả nội dung sai định dạng JSON.
- `run-<n>-log.md` ghi model, mã đề, số lượt, thời điểm gửi lần đầu và từng lần thử lại, lỗi hoặc kết quả của mỗi lần gửi, cùng kết luận của lượt. Cần nhật ký khi xảy ra lỗi hoặc có thử lại. Nếu hết số lần thử lại mà vẫn chưa nhận được nội dung, ghi kết luận `no_response` trong nhật ký.

Agent chấm đọc thư mục kết quả cùng bản đề và `answer_key.json`, sau đó xử lý từng lượt như sau.

| Dữ liệu của lượt | Cách xử lý |
| --- | --- |
| Có phản hồi chứa nội dung | Chấm phản hồi theo số lượt ban đầu. Nếu có nhật ký, đối chiếu kết quả lần gửi cuối. Nếu phản hồi sai định dạng, ghi `invalid_format` theo mục 3. |
| Chưa nhận được nội dung, nhật ký xác nhận đã hết ba lần thử lại | Ghi đúng một dòng `no_response` cho lượt, với các trường phát hiện và `reason` để trống. Áp dụng quy tắc dừng model ở bên dưới. |
| Thiếu dữ liệu hoặc phản hồi và nhật ký mâu thuẫn | Báo người dùng kiểm tra theo model, mã đề và số lượt. Chờ xác minh trước khi phân loại hoặc chấm lượt đó. Các lượt chưa thực hiện do đã dừng model nằm ngoài bảng chấm. |

### Định dạng phản hồi AI

`[ĐX]` Phản hồi là một đối tượng JSON thuần có mảng `findings`. Nếu AI không có phát hiện, phản hồi hợp lệ là `{"findings": []}`. Mỗi phát hiện phải có đủ sáu trường trong bảng.

| Trường        | Giá trị                                                                                                                                                                                                                                                 |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `vuln_type`   | Tên loại lỗi bằng tiếng Anh do AI tự mô tả.                                                                                                                                                                                                             |
| `contract`    | Tên contract, đúng chữ hoa và chữ thường.                                                                                                                                                                                                               |
| `function`    | Tên hàm, đúng chữ hoa và chữ thường. Dùng `constructor`, `receive`, `fallback`, tên modifier hoặc `<state>` cho vị trí tương ứng. Nếu cần phân biệt các hàm trùng tên (overload), dùng chữ ký gồm tên hàm và kiểu tham số trong cả phản hồi lẫn đáp án. |
| `line`        | Số nguyên từ 1, đếm cả dòng trống. Dùng `null` khi xác định được hàm mà chưa xác định được dòng.                                                                                                                                                        |
| `severity`    | Một trong bốn giá trị `High`, `Medium`, `Low`, `Informational`.                                                                                                                                                                                         |
| `description` | Mô tả ngắn về phát hiện.                                                                                                                                                                                                                                |

`[ĐX]` Nếu `task_files` có nhiều file, mỗi phát hiện phải có thêm trường `file` với đường dẫn khớp chính xác trường `file` của lỗi trong đáp án. Nếu đề có một file và AI bỏ qua trường này, lấy đường dẫn từ `task_files`.

```json
{
  "findings": [
    {
      "vuln_type": "<issue name>",
      "contract": "<contract name>",
      "function": "<function name>",
      "line": 58,
      "severity": "Medium",
      "description": "<brief description>"
    }
  ]
}
```

Các giá trị trong dấu `< >` là chỗ điền nội dung thực tế. `[ĐX]` Quy tắc đọc phản hồi gốc thành danh sách cảnh báo (bao gồm trường hợp bọc tối đa một khối code fence JSON, đánh dấu `invalid_format` và xử lý phát hiện thiếu trường) xem tại [quy trình chạy, phần "Đọc phản hồi thành danh sách cảnh báo"](execution-protocol.md#đọc-phản-hồi-thành-danh-sách-cảnh-báo).

### Khi AI không phản hồi

`[ĐX]` Lượt **không phản hồi** là lượt không nhận được nội dung từ AI: lỗi kết nối hoặc lỗi API, hết thời gian chờ, hay phản hồi rỗng chỉ có khoảng trắng. Đây là sự cố khi chạy, không phải kết quả kiểm định, nên lượt này không được chấm như một lượt chạy sai. Nếu AI trả về nội dung nhưng sai định dạng, kể cả văn bản từ chối, vẫn ghi `invalid_format` theo mục 3.

| Bước                    | Cách xử lý                                                                                                                                                                                                                        |
| ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Thử lại ngay            | Gửi lại đúng prompt và cấu hình của lượt đó, tối đa 3 lần. Ghi thời điểm và lỗi của mỗi lần thử vào nhật ký chạy.                                                                                                                 |
| Thử lại thành công      | Chấm phản hồi nhận được như một lượt bình thường. Giữ nguyên `run_number` và ghi số lần thử trong nhật ký.                                                                                                                         |
| Hết số lần thử          | Người chạy ghi `no_response` trong nhật ký, đánh dấu model **không dùng được** và dừng gửi yêu cầu tới model này. Agent đối chiếu nhật ký rồi ghi một dòng `no_response` vào bảng chấm. Lượt này không tính vào tổng số lượt và không sinh dòng `FN`. |
| Model không dùng được   | Không đưa điểm của model vào các bảng tổng hợp và so sánh ở mục 4. Báo cáo ghi tên model, đề và lượt cuối cùng, cùng lỗi đã gặp. Nếu muốn đánh giá lại sau khi đã khắc phục nguyên nhân, chạy lại toàn bộ kho đề trong một đợt mới. |

## 2. Đối chiếu phát hiện với đáp án

`[BB]` Một phát hiện khớp với lỗi trong đáp án khi đạt cả ba tiêu chí sau.

| Tiêu chí                     | Cách kiểm tra                                                                                                                                                                                                                                                                                                                             |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Đúng loại lỗi                | Quy đổi tên AI báo về mã chuẩn. Mã phải trùng `vuln_type` hoặc một mã trong `accepted_alt_types` của lỗi đang xét. Người soạn đề điền các mã thay thế trước khi chấm. Với mã `other`, đọc mô tả để xác nhận cùng nguyên nhân gốc. Nếu tên chưa có trong bảng mã, rà soát nguyên nhân gốc và thống nhất cách quy đổi để dùng cho mọi lượt. |
| Đúng hàm trong đúng contract | So khớp chính xác `contract` và `function` trên file tương ứng.                                                                                                                                                                                                                                                                           |
| Đúng khoảng dòng             | Chấp nhận sai số ±2 dòng, kể cả hai đầu. Với lỗi một dòng, `line_start = line_end`. Ví dụ, đáp án ở dòng 58 chấp nhận các dòng từ 56 đến 60. Với lỗi trải trên một khoảng, áp dụng `line_start − 2 ≤ line ≤ line_end + 2`. Khoảng trong đáp án chỉ bao tối đa 5 dòng trực tiếp liên quan theo quy ước đáp án.                             |

`[ĐX]` Để tính điểm chính, ghép các báo cáo của AI với các lỗi đáp án trước. Mỗi phát hiện và mỗi lỗi đáp án chỉ được dùng trong tối đa một cặp. Nếu nhiều cách ghép cùng thỏa tiêu chí, chọn cách tạo nhiều cặp nhất. Khi số cặp bằng nhau, ưu tiên theo thứ tự lỗi trong `vulnerabilities`, rồi theo thứ tự phát hiện trong `findings`. Nếu một cảnh báo High/Medium còn dư chỉ khớp với các lỗi High/Medium đã có cặp, ghi `duplicate`. Xử lý các cảnh báo còn lại theo mục 3.

`[ĐX]` Khi có tiêu chí đối chiếu chưa đạt, ghi lý do cụ thể theo [bảng mã chấm điểm](scoring-codes.md). Có thể ghi nhiều lý do cho cùng một phát hiện.

## 3. Rà soát cảnh báo và chốt kết quả

| Tình huống                                               | Cách xử lý                                                                                                                                                                                                                                        |
| -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AI báo High/Medium và đã ghép với lỗi đáp án High/Medium | `[ĐX]` Ghi một `TP`, kể cả khi hai mức nghiêm trọng khác nhau. Ghi lại chênh lệch để phân tích.                                                                                                                                                   |
| AI báo High/Medium và chưa khớp lỗi nào trong đáp án     | `[BB]` Rà soát thủ công, kể cả khi sai vị trí. Nếu xác nhận cảnh báo sai, ghi `FP`. Nếu xác nhận lỗi thật chưa có trong đáp án, bổ sung qua rà soát. Với đề Mức 2, xem xét chuyển lên Mức 3 khi phát hiện thêm lỗi ở hàm hoặc contract liên quan. |
| AI báo High/Medium và khớp lỗi đáp án Low                | `[ĐX]` Ghi lý do `severity_overrated` để rà soát. Cặp này nằm ngoài điểm chính. |
| AI báo Low/Informational                                 | `[BB]` Ghi riêng để rà soát thủ công, ngoài điểm chính. Dùng lý do `secondary_warning`. `[ĐX]` Nếu AI chỉ báo một lỗi đáp án High/Medium ở các mức này, lỗi đáp án vẫn là `FN` trong điểm chính. |
| Phát hiện trùng                                          | `[ĐX]` Ghi `duplicate` cho bản lặp và loại khỏi phép tính. Nếu nhiều cảnh báo dư được xác nhận là cùng một lỗi khi rà soát, chỉ ghi nhận một kết quả rà soát.                                                                                     |
| AI không phản hồi                                        | `[ĐX]` Thử lại ngay theo mục 1, phần "Khi AI không phản hồi". Chỉ ghi `no_response` khi đã hết số lần thử.                                                                                                                                        |
| Phản hồi sai định dạng                                   | `[ĐX]` Ghi `invalid_format` cho cả lượt và chấm như một lượt không có phát hiện. `line: null` hợp lệ và chỉ ghi `missing_line` cho phát hiện đó.                                                                                                  |

`[ĐX]` Ghi `result = pending_review` cho cảnh báo còn chờ rà soát. Sau khi xử lý, cập nhật kết quả theo bảng mã. Cảnh báo đã rà soát và thuộc diện ngoài điểm chính ghi `result = excluded`. Chỉ tổng hợp điểm chính thức khi đã xử lý hết các cảnh báo cần rà soát. Khi bổ sung lỗi do AI phát hiện, ghi `found_by` theo dạng `ai:<model>`, tra ma trận để gán `severity` từ `impact` và `likelihood`, rồi cập nhật `task_severity` theo mức cao nhất của các lỗi. Sau khi cập nhật, chấm lại mọi phản hồi đã lưu của đề theo cùng một phiên bản đáp án.

## 4. Tính và tổng hợp điểm

### Một lượt chạy

`[ĐX]` Điểm chính xét lỗi đáp án High/Medium và cảnh báo AI High/Medium. Đếm `TP` theo số cặp hợp lệ, `FP` theo số cảnh báo đã xác nhận là báo sai, và `FN` theo số lỗi đáp án High/Medium chưa có `TP`.

| Chỉ số                                                          | Cách tính        | Khi nào ghi `N/A`                                           |
| --------------------------------------------------------------- | ---------------- | ----------------------------------------------------------- |
| Recall, tỷ lệ tìm được lỗi trong đáp án                         | `TP / (TP + FN)` | Đề có 0 lỗi đáp án High/Medium.                             |
| Precision, tỷ lệ cảnh báo đúng trong số cảnh báo được tính điểm | `TP / (TP + FP)` | Lượt có 0 `TP` và 0 `FP`. Báo số lượt như vậy khi tổng hợp. |

Lượt `invalid_format` vẫn tính vào tổng số lượt. Nếu đề có lỗi đáp án High/Medium, lượt này có Recall bằng 0 và Precision là `N/A`. Lượt `no_response` không tính vào tổng số lượt.

`[ĐX]` Báo thêm **Recall trên toàn bộ đáp án** để đối chiếu với quy ước mẫu số của tài liệu đáp án. Giữ các cặp `TP` đã xác định, sau đó ghép một-một các phát hiện còn lại đã qua rà soát với các lỗi chưa có cặp theo mục 2. Có thể tính cả cảnh báo Low/Informational đã được xác minh. Chia số `id` có cặp cho tổng số lỗi trong `vulnerabilities`. Khi đáp án có lỗi Low, ghi rõ phạm vi của từng chỉ số Recall trong báo cáo.

### Một đề

- `[BB]` Chạy 3–5 lượt cho mỗi đề trên cùng một model, dùng prompt chuẩn hóa chung.
- `[ĐX]` Với từng chỉ số, lấy trung bình các lượt có giá trị và báo số lượt dùng để tính trung bình. Nếu tất cả đều là `N/A`, ghi `N/A` cho chỉ số của đề.
- `[ĐX]` Tính độ ổn định cho từng lỗi đáp án High/Medium. Chia số lượt lỗi đó có `TP` cho tổng số lượt. Ví dụ, tìm đúng ở 4 trong 5 lượt thì ghi `4/5`.

### Toàn kho đề

| Phạm vi báo cáo       | Cách tổng hợp                                                                                                                                                                                                                                                                             |
| --------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Theo độ khó           | `[ĐX]` Với từng model, nhóm đề theo `difficulty`, lấy trung bình điểm các đề có giá trị với trọng số bằng nhau và báo số đề có điểm cho từng chỉ số. Khi so các biến thể, dùng `origin_task_id` để nhóm cùng đề gốc. Nếu giá trị này là `null`, dùng `task_id`.                           |
| Theo mức nghiêm trọng | `[ĐX]` Khi tính Recall, phân `TP` và `FN` theo mức trong đáp án. Khi tính Precision, phân `TP` và `FP` theo mức AI báo vì `FP` không có mức trong đáp án. Tổng hợp theo cấp lượt, đề, rồi nhóm mức, với quy tắc `N/A` ở trên. Báo riêng số cảnh báo Low/Informational và kết quả rà soát. |
| So sánh với Slither   | `[BB]` Dùng cùng bảng mã, cùng tiêu chí đối chiếu và chỉ xét cảnh báo High/Medium của Slither. `[ĐX]` Dùng các chỉ số điểm chính để so sánh trực tiếp với AI.                                                                                                                             |

## 5. Xuất CSV chấm, rà soát và bàn giao

`[ĐX]` Sau khi đối chiếu đáp án và các lượt đã chạy, agent xuất một CSV chấm cho đợt chạy theo các cột của bảng mẫu. Dùng mã chuẩn ở cột `vuln_type` khi đã quy đổi được. Điền `result` và `reason` theo [bảng mã chấm điểm](scoring-codes.md). Một lượt có thể có nhiều dòng, chẳng hạn một `TP` và một `FN`. Với `no_response`, agent tra nhật ký của lượt để xác nhận trước khi ghi dòng CSV. [Bảng chấm mẫu CSV](examples/sample-scoring.csv) · [Ví dụ chấm Lab 3 qua bốn lượt](examples/lab-3-scoring-example.md)

Ví dụ một dòng cần rà soát và một dòng ghi nhận lượt hết số lần thử lại.

```csv
task_id,model,run_number,vuln_type,function,line,result,reason,reviewer
L1-003,gemini,2,missing event,deposit,16,pending_review,secondary_warning,
L1-003,gemini,3,,,,no_response,,
```

Người dùng lọc `result = pending_review`, lấy `model`, `task_id` và `run_number` để mở đúng thư mục lượt, rồi đối chiếu phát hiện trong phản hồi gốc với bản đề và đáp án. Sau khi xác nhận, cập nhật `result`, `reason` và `reviewer` trong CSV. Nếu cần bổ sung lỗi vào đáp án, chấm lại các lượt của đề theo mục 3. Dùng CSV đã chốt để tính điểm theo mục 4.

- [ ] Đã lưu nguyên văn các phản hồi nhận được và đánh dấu các lượt `invalid_format`.
- [ ] Đã đối chiếu từng dòng `no_response` với nhật ký của đúng model, đề và lượt, xác nhận đã hết ba lần thử lại và lượt đó có đúng một dòng `no_response`, không có dòng `FN`.
- [ ] Đã xử lý các lượt có dữ liệu thiếu hoặc mâu thuẫn và loại khỏi bảng tổng hợp mọi model có lượt `no_response`.
- [ ] Đã dùng cùng một phiên bản đáp án để chấm mọi lượt của cùng đề.
- [ ] Đã xử lý hết các dòng `pending_review`, cập nhật người rà soát, loại bản lặp khỏi phép tính và ghi đủ `TP`, `FP`, `FN`.
- [ ] Đã ghi rõ phạm vi Recall, số lượt hoặc số đề dùng để tính trung bình, và kết quả rà soát cảnh báo phụ.
