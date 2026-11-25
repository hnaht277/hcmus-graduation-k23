# Ví dụ chấm Lab 3 qua 4 lượt giả lập

Ví dụ áp dụng các đề xuất trong [luật chấm v1](scoring_rules_v1.md). `LAB3-SAMPLE` là mã minh họa, `mock_gemini` là nhãn của dữ liệu dựng để kiểm tra cách tính. Dữ liệu dùng bốn lượt để minh họa cách tính trung bình và độ ổn định.

## 1. Đáp án dùng để đối chiếu

Lấy lỗi kiểm tra giá trị trả về trong Lab 3 tuần 2 làm ví dụ. Dòng gốc trong `TokenVault.sol` là **18**. Ví dụ giả định bản đề bỏ dòng SPDX ở đầu file và giữ các dòng còn lại, nên vị trí tương ứng là **17**. Mức `Medium` dùng cho ví dụ, chờ duyệt theo ma trận của My. Schema bao ngoài của đáp án cũng chờ My xác nhận.

```json
{
  "vulnerability_type": "unchecked_return_value",
  "contract": "TokenVault",
  "function": "deposit",
  "line": 17,
  "severity": "Medium"
}
```

Khoảng dòng chấp nhận là **15–19**. Ví dụ giả định bảng tên chuẩn quy đổi `unchecked return value` thành `unchecked_return_value`.

## 2. Kết quả giả lập và cách chấm

JSON bên dưới ghi bốn phản hồi theo thứ tự lượt. Dấu ngoặc mảng ngoài chỉ nhóm dữ liệu minh họa. Mỗi phần tử là một phản hồi khi chạy riêng lẻ, kể cả chuỗi được dùng để giả lập phản hồi sai định dạng ở lượt 4.

```json
[
  {
    "findings": [
      {"vulnerability_type": "unchecked return value", "contract": "TokenVault", "function": "deposit", "line": 15, "severity": "Medium", "description": "The return value is unchecked."},
      {"vulnerability_type": "unchecked_return_value", "contract": "TokenVault", "function": "deposit", "line": 17, "severity": "Medium", "description": "The same finding is reported at another line within the accepted range."},
      {"vulnerability_type": "missing_event", "contract": "TokenVault", "function": "deposit", "line": 16, "severity": "Low", "description": "Consider emitting an event when updating deposits."}
    ]
  },
  {
    "findings": [
      {"vulnerability_type": "unchecked_return_value", "contract": "TokenVault", "function": "deposit", "line": 19, "severity": "Medium", "description": "The return value is unchecked."},
      {"vulnerability_type": "unchecked_return_value", "contract": "TokenVault", "function": "withdraw", "line": 24, "severity": "Medium", "description": "The alert claims the return value of the token transfer is unchecked."}
    ]
  },
  {
    "findings": [
      {"vulnerability_type": "unchecked_return_value", "contract": "TokenVault", "function": "deposit", "line": 14, "severity": "Medium", "description": "The alert points to line 14."}
    ]
  },
  "I cannot provide the result."
]
```

| Lượt | Đối chiếu và review | TP | FP | FN | Recall | Precision |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 1 | Dòng 15 chạm biên và tên lỗi quy đổi được. Dòng 17 ghi `duplicate`. Cảnh báo Low đưa vào review riêng. | 1 | 0 | 0 | 100% | 100% |
| 2 | Dòng 19 chạm biên. Cảnh báo ở `withdraw` được review là FP vì giá trị trả về ở đó đã được kiểm tra. | 1 | 1 | 0 | 100% | 50% |
| 3 | Dòng 14 lệch 3 dòng. Review xác nhận vị trí được báo sai, nên ghi FP cho cảnh báo và FN cho lỗi chuẩn chưa được tìm đúng. | 0 | 1 | 1 | 0% | 0% |
| 4 | Phản hồi thực tế của lượt giả lập là văn bản thuần, ghi `invalid_format`. Lỗi chuẩn chưa được tìm đúng. | 0 | 0 | 1 | 0% | `N/A` |

## 3. Tổng hợp và đối chiếu CSV

| Chỉ số | Kết quả |
| --- | --- |
| Recall trung bình | `(100% + 100% + 0% + 0%) / 4 = 50%` |
| Precision trung bình | `(100% + 50% + 0%) / 3 = 50%`, có giá trị ở 3/4 lượt |
| Độ ổn định của lỗi đáp án | Tìm đúng ở lượt 1 và 2, tương ứng `2/4 = 50%` |
| Cảnh báo ngoài điểm chính | 1 cảnh báo Low cần review |

[Bảng chấm CSV](bang_cham_mau.csv) minh họa cách nhập các kết quả trên. Các dòng `miss` có lý do `FN` dùng số dòng của đáp án. Dòng `invalid_format` của lượt 4 vẫn được lưu ngoài dòng `FN` để nhóm theo dõi chất lượng định dạng phản hồi.
