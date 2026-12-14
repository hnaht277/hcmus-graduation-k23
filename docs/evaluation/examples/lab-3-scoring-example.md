# Ví dụ chấm Lab 3 qua 4 lượt giả lập

Bản dự thảo áp dụng các đề xuất trong [luật chấm v1](../scoring-rules.md). `LAB3-SAMPLE` là mã minh họa, `mock_gemini` là nhãn của dữ liệu dựng để kiểm tra cách tính. Dữ liệu dùng bốn lượt để minh họa cách cộng dồn số đếm và độ ổn định.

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

| Lượt | Đối chiếu và review | TP | FP | FN | Recall |
| --- | --- | --: | --: | --: | --- |
| 1 | Dòng 15 chạm biên và tên lỗi quy đổi được. Dòng 17 ghi `duplicate`. Cảnh báo Low ghi `pending_review` với lý do `secondary_warning`. | 1 | 0 | 0 | 1/1 lỗi (100%) |
| 2 | Dòng 19 chạm biên. AI báo `Medium`, đáp án là `High`, cả hai thuộc điểm chính nên vẫn là TP. Cảnh báo ở `withdraw` được review là FP vì giá trị trả về đã được kiểm tra. | 1 | 1 | 0 | 1/1 lỗi (100%) |
| 3 | Dòng 14 lệch 3 dòng. Review xác nhận vị trí sai, ghi FP cho cảnh báo và FN cho lỗi chuẩn chưa được tìm đúng. | 0 | 1 | 1 | 0/1 lỗi (0%) |
| 4 | Văn bản thuần, ghi `invalid_format` và một FN. Lượt này vẫn tính vào tổng số lượt và số lượt hỏng. | 0 | 0 | 1 | 0/1 lỗi (0%) |

## 3. Tổng hợp và đối chiếu CSV

Các chỉ số dưới đây minh họa phép tính. Điểm chính thức được chốt sau khi xử lý cảnh báo Low còn chờ rà soát ở lượt 1.

| Chỉ số                               | Kết quả                                                                        |
| ------------------------------------ | ------------------------------------------------------------------------------ |
| Tổng số đếm | `Σ TP = 2`, `Σ FP = 2`, `Σ FN = 2` qua 4/4 lượt (100%) |
| Recall cộng dồn | `2 / (2 + 2)`: 2/4 lỗi qua các lượt (50%) |
| Recall trên toàn bộ đáp án (đề xuất) | 2/4 lỗi qua các lượt (50%) vì đáp án chỉ có `V1` thuộc điểm chính |
| Precision cộng dồn | `2 / (2 + 2)`: 2/4 cảnh báo (50%); không lấy trung bình Precision từng lượt |
| Báo nhầm trung bình mỗi đề | `Σ FP / số đề = 2 / 1 = 2` cảnh báo/đề qua cả bốn lượt |
| Độ ổn định của lỗi đáp án | Tìm đúng ở lượt 1 và 2: 2/4 lượt (50%) |
| Độ ổn định theo đề `[ĐX]` | Mọi lỗi High/Medium được tìm đúng ở 2/4 lượt. Nhóm 4/4: 0/1 đề (0%); nhóm 1–3/4: 1/1 đề (100%); nhóm 0/4: 0/1 đề (0%) |
| Đề tìm đúng ít nhất một lượt `[ĐX]` | 1/1 đề (100%) |
| Lượt hỏng | 1/4 lượt (25%): 1 `invalid_format`, 0 `no_response` |
| Phân nhóm | `difficulty = 1`, `vuln_type = unchecked-call-return`: Recall 2/4 lỗi (50%). Theo mức đáp án High: Recall 2/4 lỗi (50%); theo mức AI báo Medium: Precision 2/4 cảnh báo (50%) |
| Chi phí trên mỗi đề tìm đúng `[ĐX]` | Không có metadata chi phí/token cho dữ liệu giả lập nên chưa tính. Nếu pilot Free Tier có tổng token `T`, số đề tìm đúng là 1 thì chi phí tiền là `0 / 1 = 0`, token/đề là `T / 1` |
| Cảnh báo ngoài điểm chính | 1 cảnh báo Low cần review |

[Bảng chấm CSV](sample-scoring.csv) minh họa cách nhập các kết quả trên theo [bảng mã chấm điểm](../scoring-codes.md). Các dòng có `result = FN` dùng số dòng của đáp án. Lượt 4 có một dòng `invalid_format` để theo dõi định dạng phản hồi và một dòng `FN` cho lỗi bị bỏ sót.

### Minh họa riêng một lượt không phản hồi

`[ĐX]` Nếu lượt 4 không nhận được nội dung sau lần gửi đầu và cả 3 lần thử lại, thay dòng `invalid_format` bằng `no_response`, giữ dòng `FN` của `V1` như dưới đây. Đây là phương án thay thế cho lượt 4, không phải lượt thứ 5; các tổng số và tỷ lệ ở trên giữ nguyên, lượt hỏng gồm 0 `invalid_format` và 1 `no_response`. Tiếp tục lượt sau nếu còn trong kế hoạch và còn ngân sách/quota.

```csv
task_id,model,run_number,vuln_type,contract,function,line,result,reason,reviewer
LAB3-SAMPLE,mock_gemini,4,,,,,no_response,,Sample reviewer
LAB3-SAMPLE,mock_gemini,4,unchecked-call-return,TokenVault,deposit,17,FN,,Sample reviewer
```

Nếu lượt 4 chưa được gửi vì hết quota, không tạo hai dòng trên. Đợt ghi `incomplete`, chỉ tổng hợp ba lượt đã chạy: Recall 2/3 lỗi (66.7%), Precision 2/4 cảnh báo (50%), lượt hỏng 0/3 lượt (0%). Đề chưa đủ 4 lượt được báo riêng, không xếp vào nhóm độ ổn định đủ 4 lượt.
