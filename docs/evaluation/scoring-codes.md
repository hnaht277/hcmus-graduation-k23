# Bảng mã chấm điểm

Bản dự thảo dùng cho hai cột `result` và `reason` trong [bảng chấm CSV](examples/sample-scoring.csv). Mã loại lỗ hổng của cột `vuln_type` tra theo [quy ước đáp án](../benchmark-conventions/answer-schema-and-severity-matrix.md).

## Mã kết quả (`result`)

Mỗi dòng có một mã `result`.

| Mã | Khi sử dụng | Cách tính điểm chính |
| --- | --- | --- |
| `TP` | Cảnh báo High/Medium ghép được với một lỗi High/Medium trong đáp án. | Đếm 1 TP. |
| `FP` | Cảnh báo High/Medium không ghép được và đã được rà soát, xác nhận báo sai. | Đếm 1 FP. |
| `FN` | Một lỗi High/Medium trong đáp án chưa có TP ở lượt này. Ghi một dòng theo vị trí trong đáp án. | Đếm 1 FN. |
| `duplicate` | Cảnh báo lặp lại một phát hiện đã được ghi nhận. | Bỏ bản lặp khỏi phép tính. |
| `invalid_format` | AI trả về nội dung nhưng sai định dạng, kể cả văn bản từ chối. Ghi một dòng cho cả lượt. | Tính vào tổng số lượt và số lượt hỏng. Chấm như lượt không có phát hiện, ghi một dòng FN riêng cho mỗi lỗi High/Medium trong đáp án. |
| `no_response` | AI vẫn không phản hồi sau 3 lần thử lại ngay (tối đa 4 lần gửi gồm lần đầu). Ghi một dòng cho cả lượt. | Tính vào tổng số lượt và số lượt hỏng. Ghi một dòng FN riêng cho mỗi lỗi High/Medium trong đáp án; tiếp tục lượt sau nếu còn ngân sách/quota. Model vẫn có trong bảng tổng hợp. |
| `pending_review` | Cảnh báo đang chờ rà soát. Ghi lý do cụ thể nếu đã xác định được. | Chờ xử lý trước khi chốt điểm chính thức. |
| `excluded` | Cảnh báo đã rà soát và thuộc diện ngoài điểm chính. Ghi `secondary_warning` hoặc `severity_overrated` tùy trường hợp. | Xét theo quy tắc Recall trên toàn bộ đáp án ở mục 4 của luật chấm. |

## Mã lý do (`reason`)

Cột `reason` ghi mã giải thích nếu có và để trống khi mã kết quả đã đủ. Khi có nhiều lý do, ngăn cách các mã bằng ký tự `|`, ví dụ `wrong_function|line_out_of_range`. Điểm được tính theo `result`.

| Mã `reason` | `result` tương ứng | Khi sử dụng |
| --- | --- | --- |
| `matches_answer` | `TP` | Cảnh báo được ghi TP vì khớp loại lỗi, vị trí trong đúng file và khoảng dòng theo mục 2. |
| `wrong_type` | `pending_review`, `FP`, `excluded` | Mã loại lỗi sau khi quy đổi không khớp `vuln_type` hay `accepted_alt_types` của lỗi đang xét. |
| `wrong_file` | `pending_review`, `FP`, `excluded` | Sai file chứa lỗi. |
| `wrong_contract` | `pending_review`, `FP`, `excluded` | Sai tên contract. |
| `wrong_function` | `pending_review`, `FP`, `excluded` | Sai tên hàm hoặc vị trí đặc biệt như modifier hay biến trạng thái. |
| `line_out_of_range` | `pending_review`, `FP`, `excluded` | Dòng được báo nằm ngoài khoảng từ `line_start − 2` đến `line_end + 2`, tính cả hai đầu. |
| `missing_line` | `pending_review`, `FP`, `excluded` | Trường `line` có giá trị `null`. |
| `severity_overrated` | `pending_review`, `excluded` | AI báo High/Medium cho lỗi được xếp Low trong đáp án. |
| `secondary_warning` | `pending_review`, `excluded` | AI báo Low/Informational. Cảnh báo được rà soát riêng. |
| `return_value_checked` | `FP`, `excluded` | Người chấm xác nhận giá trị trả về đã được kiểm tra tại vị trí AI báo lỗi bỏ qua giá trị trả về. |

Khi một lý do có nhiều mã kết quả, chọn `pending_review` lúc còn chờ rà soát, `FP` khi cảnh báo High/Medium đã được xác nhận là báo sai, hoặc `excluded` khi đã rà soát và cảnh báo thuộc diện ngoài điểm chính. Với `excluded`, ghi kèm `secondary_warning` hoặc `severity_overrated` tùy trường hợp.

Để trống `reason` khi `result` là `FN`, `duplicate`, `invalid_format` hoặc `no_response`. Lỗi của từng lần thử ghi trong nhật ký chạy.

Đối chiếu tiêu chí ghép cặp, rà soát và tổng hợp điểm tại [luật chấm](scoring-rules.md).
