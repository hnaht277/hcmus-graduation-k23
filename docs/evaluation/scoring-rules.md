# Luật chấm điểm v1 cho kết quả kiểm định smart contract

Đối chiếu ngày 26/11/2026 với [quy ước đáp án và ma trận nghiêm trọng của My](My/answer-schema-and-severity-matrix.md) và [JSON Schema v1.0](My/schema/answer_key.schema.json). `[BB]` là quy tắc từ biên bản 22/11. `[ĐX]` là đề xuất cần nhóm chốt.

## 1. Đầu vào và định dạng kết quả AI

| Đầu vào | Quy ước |
| --- | --- |
| Bản đề | `[BB]` AI nhận `task.sol` và 2–3 câu mô tả chức năng. Người chấm dùng chính file đã gửi cho AI để đối chiếu số dòng. |
| Đáp án nội bộ | `answer_key.json` theo schema của My. Đọc `vulnerabilities` và dùng `id` để định danh từng lỗi, `vuln_type` và `accepted_alt_types` để so loại, `contract` và `function` để so vị trí, `line_start` và `line_end` để so dòng. Dùng `severity` của từng lỗi để phân nhóm điểm. |
| Kết quả AI | `[ĐX]` Một đối tượng JSON có mảng `findings`. Mỗi phần tử có sáu trường bắt buộc bên dưới. **Thanh** đưa định dạng đã duyệt vào prompt chuẩn hóa. |
| Tên loại lỗi | AI dùng tên tiếng Anh tự do trong `vuln_type`. Người chấm quy đổi theo mã và tên gọi khác ở mục 1.2 của My. Tên chưa có trong bảng được review theo nguyên nhân gốc rồi thống nhất cách quy đổi cho các lượt. Bảng mã và đáp án dùng nội bộ. |

| Trường kết quả AI    | Kiểu và quy ước đề xuất                                                                                                 |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `vuln_type`          | Chuỗi tên loại lỗi do AI mô tả. |
| `contract`           | Chuỗi tên contract, giữ nguyên chữ hoa/thường.                                                                          |
| `function`           | Chuỗi tên hàm, giữ nguyên chữ hoa/thường. Theo My, vị trí đặc biệt dùng `constructor`, `receive`, `fallback`, tên modifier hoặc `<state>`. `[ĐX]` Nếu cần phân biệt overload, dùng chữ ký gồm tên và kiểu tham số trong cả hai nguồn. |
| `line`               | Số nguyên từ 1, đếm cả dòng trống trong file đề tương ứng. Dùng `null` khi AI xác định được hàm nhưng chưa xác định được dòng. |
| `severity`           | Một trong `High`, `Medium`, `Low`, `Informational`.                                                                     |
| `description`        | Chuỗi mô tả ngắn phát hiện.                                                                                             |

```json
{
  "findings": [
    {
      "vuln_type": "<issue name>",
      "contract": "<contract name>",
      "function": "<function name>",
      "line": 1,
      "severity": "Medium",
      "description": "<brief description>"
    }
  ]
}
```

`[ĐX]` Prompt của Thanh yêu cầu một đối tượng JSON thuần với các trường bắt buộc ở trên. Khi AI không có phát hiện, kết quả hợp lệ là `{"findings": []}`. Nội dung mẫu trong dấu `< >` biểu thị chỗ AI điền. Lưu output gốc của mỗi lượt để có thể đối chiếu lại.

`[ĐX]` Khi `task_files` có nhiều file, yêu cầu thêm `file` trong từng phát hiện và đối chiếu chính xác đường dẫn với `file` của lỗi trong đáp án. Với một file, có thể suy ra file từ `task_files` khi AI bỏ qua trường này.

## 2. Đối chiếu phát hiện với đáp án

Một phát hiện đạt điều kiện tìm đúng khi thỏa cả ba tiêu chí `[BB]`:

1. **Đúng loại lỗi** khi mã đã quy đổi trùng `vuln_type` hoặc một mục trong `accepted_alt_types` của chính lỗi đó. Người soạn điền các mã thay thế trước khi chấm. Với mã `other`, xác nhận mô tả nói về cùng nguyên nhân gốc.
2. **Đúng hàm trong đúng contract.**
3. **Đúng vị trí trong khoảng sai số ±2 dòng**, tính cả hai đầu. Kiểm tra `line_start − 2 ≤ line ≤ line_end + 2` trên file tương ứng. Lỗi một dòng có `line_start = line_end`. Theo quy ước của My, khoảng đáp án bao tối đa 5 dòng trực tiếp liên quan.

`[ĐX]` Ghép mỗi phát hiện với tối đa một lỗi đáp án và mỗi lỗi đáp án với tối đa một phát hiện. Ghép cảnh báo High/Medium với lỗi đáp án High/Medium trước để tính điểm chính. Với nhiều lỗi có vùng dòng giao nhau, chọn cách ghép được nhiều cặp hợp lệ nhất. Nếu có nhiều cách ghép cùng số cặp, ưu tiên lỗi theo thứ tự trong đáp án, rồi đến phát hiện theo thứ tự trong output. Một cảnh báo High/Medium còn dư mà chỉ khớp các lỗi High/Medium đã được ghép được ghi `duplicate`. Các cảnh báo còn lại xử lý theo mục 3.

`[ĐX]` Khi một phát hiện gần khớp, ghi lý do cụ thể như `wrong_type`, `wrong_file`, `wrong_contract`, `wrong_function`, `line_out_of_range` hoặc `missing_line`. Người chấm có thể ghi nhiều lý do nếu phù hợp. Một cảnh báo sai vị trí vẫn đi qua quy trình review nếu AI gán High/Medium.

## 3. Xử lý cảnh báo và khóa kết quả

| Tình huống                             | Xử lý                                                                                                                                                                                                                     |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| High/Medium khớp đáp án High/Medium    | `[ĐX]` Ghi `TP` cho cặp đã ghép trong phạm vi điểm chính. Hai mức `High` và `Medium` có thể lệch nhau. Ghi nhận mức lệch để phân tích.                                                                                    |
| High/Medium chưa khớp đáp án           | `[BB]` Review thủ công. Nếu cảnh báo sai, ghi `FP`. Nếu phát hiện là lỗi thật chưa có trong đáp án, cập nhật đáp án qua review và xem xét chuyển đề Mức 2 lên Mức 3 khi phát hiện thêm lỗi ở hàm hoặc contract liên quan. |
| High/Medium khớp một lỗi đáp án Low    | `[ĐX]` Ghi `severity_overrated` để review. Cặp này nằm ngoài điểm chính.                                                                                                                                                            |
| AI gán Low/Informational               | `[BB]` Ghi riêng để review thủ công, ngoài điểm chính. `[ĐX]` Nếu lỗi chuẩn High/Medium chỉ được AI báo ở mức này, lỗi chuẩn vẫn là `FN` trong điểm chính.                                                                |
| Phát hiện trùng                        | `[ĐX]` Giữ một kết quả tính điểm cho mỗi lỗi. Các phát hiện trùng được ghi `duplicate` và bỏ khỏi phép tính. Nếu nhiều cảnh báo thừa cùng mô tả một lỗi và review kết luận chúng trùng nhau, chỉ tính một kết quả review. |
| Không phản hồi hoặc JSON sai định dạng | `[ĐX]` Ghi `invalid_format`, chấm như lượt chạy không có phát hiện. `line: null` là giá trị hợp lệ và xử lý với lý do `missing_line` ở cấp phát hiện.                                                                        |

`[ĐX]` Chỉ tổng hợp điểm chính thức sau khi review xong. Khi bổ sung lỗi đã xác minh vào đáp án, điền `found_by` theo dạng `ai:<model>`, dùng ma trận của My để gán `severity` từ `impact` và `likelihood`, rồi cập nhật `task_severity` theo mức cao nhất của các lỗi. Dùng cùng một phiên bản đáp án để chấm lại mọi output đã lưu của đề. Với cảnh báo còn chờ review, ghi `pending_review` để theo dõi.

## 4. Cách tính điểm

### Một lượt chạy

`[ĐX]` Điểm chính xét **lỗi đáp án High/Medium** và **cảnh báo AI High/Medium**. `TP` là cặp hợp lệ trong phạm vi này. `FP` là cảnh báo đã review và kết luận báo sai. `FN` là lỗi đáp án High/Medium chưa có `TP` tương ứng trong lượt.

| Chỉ số    | Công thức và trường hợp biên                                                                           |
| --------- | ------------------------------------------------------------------------------------------------------ |
| Recall    | `TP / (TP + FN)`. Nếu đề không có lỗi đáp án High/Medium, ghi `N/A`.                                   |
| Precision | `TP / (TP + FP)`. Nếu lượt không có `TP` hay `FP`, ghi `N/A` và báo số lượt này cùng kết quả tổng hợp. |

Một lượt lỗi định dạng vẫn tính vào số lượt của đề. Nếu đề có lỗi đáp án High/Medium thì lượt đó có Recall bằng 0 và Precision là `N/A` theo công thức trên.

`[ĐX]` Báo thêm **Recall trên toàn bộ đáp án** để đối chiếu với quy ước mẫu số của My. Công thức là số `id` trong `vulnerabilities` có phát hiện khớp sau review chia cho số phần tử của `vulnerabilities`. Giữ các cặp `TP` của điểm chính, sau đó ghép một-một các phát hiện còn lại đã được review với những `id` chưa ghép theo mục 2. Chỉ số bổ sung có thể tính cả cảnh báo Low/Informational đã được xác minh. Khi có lỗi Low trong đáp án, ghi rõ phạm vi của từng Recall trong báo cáo.

### Một đề

- `[BB]` Chạy 3–5 lượt cho mỗi đề.
- `[ĐX]` Lấy trung bình Recall và Precision theo từng chỉ số qua các lượt có giá trị. Nếu mọi lượt đều `N/A` cho một chỉ số, kết quả của đề cũng là `N/A` cho chỉ số đó. Báo kèm số lượt có giá trị để đọc đúng mức trung bình.
- `[ĐX]` Báo độ ổn định **theo từng lỗi đáp án High/Medium** bằng số lượt tìm đúng lỗi đó chia cho tổng số lượt. Ví dụ một lỗi được tìm đúng 4 trong 5 lượt có độ ổn định `4/5`.

### Toàn kho đề

- `[ĐX]` Theo **mức độ khó**, dùng `difficulty` để lấy trung bình điểm từng đề trong mỗi nhóm với trọng số mỗi đề bằng nhau. Tính riêng cho từng model và báo số đề có điểm cho mỗi chỉ số. Khi so các biến thể của cùng đề, gom đề gốc và biến thể theo `origin_task_id`, dùng `task_id` nếu `origin_task_id` là `null`.
- `[ĐX]` Theo **mức nghiêm trọng**, tính Recall với TP/FN phân theo mức **của lỗi đáp án**. Tính Precision với TP/FP phân theo mức **AI báo**, vì FP không có mức đáp án. Tính lại theo cấp lượt → đề → nhóm mức và áp dụng quy tắc `N/A` như trên. Báo số lượng cảnh báo Low/Informational và kết quả review riêng.
- `[BB]` Với Slither, quy đổi tên cảnh báo qua cùng bảng mã, áp dụng cùng luật đối chiếu và chỉ xét cảnh báo High/Medium của công cụ. `[ĐX]` Dùng các chỉ số điểm chính khi so sánh trực tiếp AI với Slither.

## 5. Bảng chấm mẫu

Xem [CSV](examples/sample-scoring.csv) và [ví dụ Lab 3](examples/lab-3-scoring-example.md). Cột `vuln_type` dùng mã chuẩn nếu đã quy đổi được. `result` nhận `TP`, `FP` hoặc `miss`. Chỉ hàng `miss` có `reason` là `FN` được tính vào FN của điểm chính. Tra output gốc và đáp án để đối chiếu thêm theo `id`, file và mức nghiêm trọng.
