# Luật chấm điểm v1 cho kết quả kiểm định smart contract

## 1. Đầu vào và định dạng kết quả AI

| Đầu vào       | Quy ước                                                                                                                                                                                                                |
| ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Bản đề        | `[BB]` AI nhận `task.sol` và 2–3 câu mô tả chức năng. Người chấm dùng chính bản file đã gửi cho AI để đối chiếu số dòng.                                                                                               |
| Đáp án nội bộ | Mỗi lỗi có `vulnerability_type`, `contract`, `function`, `severity` và `line` hoặc cặp `start_line`, `end_line`. **My** xác nhận cấu trúc bao ngoài và bộ giá trị hợp lệ.                                              |
| Kết quả AI    | `[ĐX]` Một đối tượng JSON có mảng `findings`. Mỗi phần tử gồm sáu trường bên dưới. **Thanh** đưa định dạng đã được duyệt vào prompt chuẩn hóa.                                                                         |
| Tên loại lỗi  | `[ĐX]` My và Quang duyệt bảng tên chuẩn và tên tương đương trước khi chấm. Cùng một loại phải quy đổi về cùng một mã ở cả đáp án lẫn kết quả AI. Tên chưa có trong bảng được đưa ra review để thống nhất cách quy đổi. |

| Trường kết quả AI    | Kiểu và quy ước đề xuất                                                                                                 |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `vulnerability_type` | Chuỗi tên loại lỗi. Dùng tên chuẩn khi biết.                                                                            |
| `contract`           | Chuỗi tên contract, giữ nguyên chữ hoa/thường.                                                                          |
| `function`           | Chuỗi tên hàm, giữ nguyên chữ hoa/thường. Nếu có overload, dùng chữ ký gồm tên hàm và kiểu tham số trong cả hai nguồn.  |
| `line`               | Số nguyên từ 1, đếm cả dòng trống trong `task.sol`. Dùng `null` khi AI xác định được hàm nhưng chưa xác định được dòng. |
| `severity`           | Một trong `High`, `Medium`, `Low`, `Informational`.                                                                     |
| `description`        | Chuỗi mô tả ngắn phát hiện.                                                                                             |

```json
{
  "findings": [
    {
      "vulnerability_type": "unchecked_return_value",
      "contract": "TokenVault",
      "function": "deposit",
      "line": 17,
      "severity": "Medium",
      "description": "The function does not check the return value of the token transfer."
    }
  ]
}
```

`[ĐX]` Prompt của Thanh yêu cầu một đối tượng JSON thuần với các trường bắt buộc ở trên. Khi AI không có phát hiện, kết quả hợp lệ là `{"findings": []}`. Lưu output gốc của mỗi lượt để có thể đối chiếu lại.

## 2. Đối chiếu phát hiện với đáp án

Một phát hiện đạt điều kiện tìm đúng khi thỏa cả ba tiêu chí `[BB]`:

1. **Đúng loại lỗi** sau khi quy đổi tên.
2. **Đúng hàm trong đúng contract.**
3. **Đúng vị trí trong khoảng sai số ±2 dòng**, tính cả hai đầu. Với dòng đáp án `d`, khoảng hợp lệ là `[d − 2, d + 2]`. `[ĐX]` Với đáp án là khoảng `[a, b]`, dùng `[a − 2, b + 2]`.

`[ĐX]` Ghép mỗi phát hiện với tối đa một lỗi đáp án và mỗi lỗi đáp án với tối đa một phát hiện. Ghép cảnh báo High/Medium với lỗi đáp án High/Medium trước để tính điểm chính. Với nhiều lỗi có vùng dòng giao nhau, chọn cách ghép được nhiều cặp hợp lệ nhất. Nếu có nhiều cách ghép cùng số cặp, ưu tiên lỗi theo thứ tự trong đáp án, rồi đến phát hiện theo thứ tự trong output. Một cảnh báo High/Medium còn dư mà chỉ khớp các lỗi High/Medium đã được ghép được ghi `duplicate`. Các cảnh báo còn lại xử lý theo mục 3.

`[ĐX]` Khi một phát hiện gần khớp, ghi lý do cụ thể như `wrong_type`, `wrong_contract`, `wrong_function`, `line_out_of_range` hoặc `missing_line`. Người chấm có thể ghi nhiều lý do nếu phù hợp. Một cảnh báo sai vị trí vẫn đi qua quy trình review nếu AI gán High/Medium.

## 3. Xử lý cảnh báo và khóa kết quả

| Tình huống                             | Xử lý                                                                                                                                                                                                                     |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| High/Medium khớp đáp án High/Medium    | `[ĐX]` Ghi `TP` cho cặp đã ghép trong phạm vi điểm chính. Hai mức `High` và `Medium` có thể lệch nhau. Ghi nhận mức lệch để phân tích.                                                                                    |
| High/Medium chưa khớp đáp án           | `[BB]` Review thủ công. Nếu cảnh báo sai, ghi `FP`. Nếu phát hiện là lỗi thật chưa có trong đáp án, cập nhật đáp án qua review và xem xét chuyển đề Mức 2 lên Mức 3 khi phát hiện thêm lỗi ở hàm hoặc contract liên quan. |
| High/Medium khớp một lỗi đáp án Low    | `[ĐX]` Ghi `severity_overrated` để review. Cặp này nằm ngoài điểm chính.                                                                                                                                                            |
| AI gán Low/Informational               | `[BB]` Ghi riêng để review thủ công, ngoài điểm chính. `[ĐX]` Nếu lỗi chuẩn High/Medium chỉ được AI báo ở mức này, lỗi chuẩn vẫn là `FN` trong điểm chính.                                                                |
| Phát hiện trùng                        | `[ĐX]` Giữ một kết quả tính điểm cho mỗi lỗi. Các phát hiện trùng được ghi `duplicate` và bỏ khỏi phép tính. Nếu nhiều cảnh báo thừa cùng mô tả một lỗi và review kết luận chúng trùng nhau, chỉ tính một kết quả review. |
| Không phản hồi hoặc JSON sai định dạng | `[ĐX]` Ghi `invalid_format`, chấm như lượt chạy không có phát hiện. `line: null` là giá trị hợp lệ và xử lý với lý do `missing_line` ở cấp phát hiện.                                                                        |

`[ĐX]` Chỉ tổng hợp điểm chính thức sau khi review xong. Nếu đáp án được sửa, dùng cùng một phiên bản đáp án để chấm lại mọi output đã lưu của đề. Với cảnh báo còn chờ review, ghi `pending_review` để theo dõi.

## 4. Cách tính điểm

### Một lượt chạy

`[ĐX]` Điểm chính xét **lỗi đáp án High/Medium** và **cảnh báo AI High/Medium**. `TP` là cặp hợp lệ trong phạm vi này. `FP` là cảnh báo đã review và kết luận báo sai. `FN` là lỗi đáp án High/Medium chưa có `TP` tương ứng trong lượt.

| Chỉ số    | Công thức và trường hợp biên                                                                           |
| --------- | ------------------------------------------------------------------------------------------------------ |
| Recall    | `TP / (TP + FN)`. Nếu đề không có lỗi đáp án High/Medium, ghi `N/A`.                                   |
| Precision | `TP / (TP + FP)`. Nếu lượt không có `TP` hay `FP`, ghi `N/A` và báo số lượt này cùng kết quả tổng hợp. |

Một lượt lỗi định dạng vẫn tính vào số lượt của đề. Nếu đề có lỗi đáp án High/Medium thì lượt đó có Recall bằng 0 và Precision là `N/A` theo công thức trên.

### Một đề

- `[BB]` Chạy 3–5 lượt cho mỗi đề.
- `[ĐX]` Lấy trung bình Recall và Precision theo từng chỉ số qua các lượt có giá trị. Nếu mọi lượt đều `N/A` cho một chỉ số, kết quả của đề cũng là `N/A` cho chỉ số đó. Báo kèm số lượt có giá trị để đọc đúng mức trung bình.
- `[ĐX]` Báo độ ổn định **theo từng lỗi đáp án High/Medium** bằng số lượt tìm đúng lỗi đó chia cho tổng số lượt. Ví dụ một lỗi được tìm đúng 4 trong 5 lượt có độ ổn định `4/5`.

### Toàn kho đề

- `[ĐX]` Theo **mức độ khó**, lấy trung bình điểm từng đề trong nhóm Mức 1, Mức 2, Mức 3… với trọng số mỗi đề bằng nhau. Tính riêng cho từng model và báo số đề có điểm cho mỗi chỉ số.
- `[ĐX]` Theo **mức nghiêm trọng**, tính Recall với TP/FN phân theo mức **của lỗi đáp án**. Tính Precision với TP/FP phân theo mức **AI báo**, vì FP không có mức đáp án. Tính lại theo cấp lượt → đề → nhóm mức và áp dụng quy tắc `N/A` như trên. Báo số lượng cảnh báo Low/Informational và kết quả review riêng.
- `[BB]` Với Slither, áp dụng cùng luật đối chiếu và chỉ xét cảnh báo High/Medium của công cụ.
