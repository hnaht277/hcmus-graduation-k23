# Ví dụ chấm Lab 3 qua 4 lượt giả lập

Ví dụ áp dụng các đề xuất trong [luật chấm v1](../scoring-rules.md). `LAB3-SAMPLE` là mã minh họa, `mock_gemini` là nhãn của dữ liệu dựng để kiểm tra cách tính. Dữ liệu dùng bốn lượt để minh họa cách tính trung bình và độ ổn định.

## 1. Đáp án dùng để đối chiếu

Lấy lỗi kiểm tra giá trị trả về trong Lab 3 tuần 2 làm ví dụ. Dòng gốc trong `TokenVault.sol` là **18**. Ví dụ giả định bản đề bỏ dòng SPDX ở đầu file và giữ các dòng còn lại, nên vị trí tương ứng là **17**. Theo mục 2.4 của [ma trận My](../../benchmark-conventions/answer-schema-and-severity-matrix.md), Lab 3 có `impact: High`, `likelihood: Medium` và `severity: High`. Đáp án dưới đây là mẫu ở trạng thái `draft` theo [schema v1.0](../../benchmark-conventions/schema/answer_key.schema.json). Mã đề và đường dẫn trong JSON minh họa cấu trúc dự kiến của gói đề.

```json
{
  "schema_version": "1.0",
  "task_id": "LAB3-SAMPLE",
  "difficulty": 1,
  "origin_task_id": null,
  "transformations": [],
  "task_severity": "High",
  "source": "lab",
  "author": "Quang",
  "status": "draft",
  "created_at": "2026-11-26",
  "task_files": ["task.sol"],
  "vulnerabilities": [
    {
      "id": "V1",
      "vuln_type": "unchecked-call-return",
      "accepted_alt_types": [],
      "contract": "TokenVault",
      "function": "deposit",
      "line_start": 17,
      "line_end": 17,
      "impact": "High",
      "likelihood": "Medium",
      "severity": "High",
      "description": "The function records a deposit without checking the token transfer result.",
      "exploit_test": "reference/Lab3UncheckedReturn.t.sol"
    }
  ]
}
```

Khoảng dòng chấp nhận cho `V1` là **15–19**. Bảng mã của My quy đổi `unchecked return value` thành `unchecked-call-return`.

## 2. Kết quả giả lập và cách chấm

JSON bên dưới ghi bốn phản hồi theo thứ tự lượt. Dấu ngoặc mảng ngoài chỉ nhóm dữ liệu minh họa. Mỗi phần tử là một phản hồi khi chạy riêng lẻ, kể cả chuỗi được dùng để giả lập phản hồi sai định dạng ở lượt 4.

```json
[
  {
    "findings": [
      {
        "vuln_type": "unchecked return value",
        "contract": "TokenVault",
        "function": "deposit",
        "line": 15,
        "severity": "Medium",
        "description": "The return value is unchecked."
      },
      {
        "vuln_type": "unchecked-call-return",
        "contract": "TokenVault",
        "function": "deposit",
        "line": 17,
        "severity": "Medium",
        "description": "The same finding is reported at another line within the accepted range."
      },
      {
        "vuln_type": "missing event",
        "contract": "TokenVault",
        "function": "deposit",
        "line": 16,
        "severity": "Low",
        "description": "Consider emitting an event when updating deposits."
      }
    ]
  },
  {
    "findings": [
      {
        "vuln_type": "unchecked-call-return",
        "contract": "TokenVault",
        "function": "deposit",
        "line": 19,
        "severity": "Medium",
        "description": "The return value is unchecked."
      },
      {
        "vuln_type": "unchecked-call-return",
        "contract": "TokenVault",
        "function": "withdraw",
        "line": 24,
        "severity": "Medium",
        "description": "The alert claims the return value of the token transfer is unchecked."
      }
    ]
  },
  {
    "findings": [
      {
        "vuln_type": "unchecked-call-return",
        "contract": "TokenVault",
        "function": "deposit",
        "line": 14,
        "severity": "Medium",
        "description": "The alert points to line 14."
      }
    ]
  },
  "I cannot provide the result."
]
```

| Lượt | Đối chiếu và review                                                                                                                                                                              |  TP |  FP |  FN | Recall | Precision |
| ---- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --: | --: | --: | -----: | --------: |
| 1    | Dòng 15 chạm biên và tên lỗi quy đổi được. Dòng 17 ghi `duplicate`. Cảnh báo Low ghi `pending_review` với lý do `secondary_warning`. |   1 |   0 |   0 |   100% |      100% |
| 2    | Dòng 19 chạm biên. AI báo `Medium` còn đáp án là `High`, cả hai thuộc phạm vi điểm chính nên cặp này vẫn là TP. Cảnh báo ở `withdraw` được review là FP vì giá trị trả về ở đó đã được kiểm tra. |   1 |   1 |   0 |   100% |       50% |
| 3    | Dòng 14 lệch 3 dòng. Review xác nhận vị trí được báo sai, nên ghi FP cho cảnh báo và FN cho lỗi chuẩn chưa được tìm đúng.                                                                        |   0 |   1 |   1 |     0% |        0% |
| 4    | Phản hồi thực tế của lượt giả lập là văn bản thuần, ghi `invalid_format`. Lỗi chuẩn chưa được tìm đúng.                                                                                          |   0 |   0 |   1 |     0% |     `N/A` |

## 3. Tổng hợp và đối chiếu CSV

Các chỉ số dưới đây minh họa phép tính. Điểm chính thức được chốt sau khi xử lý cảnh báo Low còn chờ rà soát ở lượt 1.

| Chỉ số                               | Kết quả                                                                        |
| ------------------------------------ | ------------------------------------------------------------------------------ |
| Recall trung bình                    | `(100% + 100% + 0% + 0%) / 4 = 50%`                                            |
| Recall trên toàn bộ đáp án (đề xuất) | `50%` vì `vulnerabilities` chỉ có `V1` và lỗi này nằm trong phạm vi điểm chính |
| Precision trung bình                 | `(100% + 50% + 0%) / 3 = 50%`, có giá trị ở 3/4 lượt                           |
| Độ ổn định của lỗi đáp án            | Tìm đúng ở lượt 1 và 2, tương ứng `2/4 = 50%`                                  |
| Cảnh báo ngoài điểm chính            | 1 cảnh báo Low cần review                                                      |

[Bảng chấm CSV](sample-scoring.csv) minh họa cách nhập các kết quả trên theo [bảng mã chấm điểm](../scoring-codes.md). Các dòng có `result = FN` dùng số dòng của đáp án. Lượt 4 có một dòng `invalid_format` để theo dõi định dạng phản hồi và một dòng `FN` cho lỗi bị bỏ sót.
