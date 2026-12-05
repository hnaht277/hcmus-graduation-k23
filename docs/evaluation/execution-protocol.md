# Quy trình chạy Gemini pilot

Phiên bản: `scrum-19-protocol-0.2.0` — dự thảo, đã chạy thử, chờ nhóm duyệt.
Ticket: [SCRUM-19](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19).

## 1. Phạm vi và tài liệu sử dụng

Đợt pilot chọn **Gemini 3.8 Flash (`gemini-3.8-flash`)** theo xác nhận của Thanh ngày 05/12/2026, dùng một cấu hình, một prompt và **3 lượt độc lập cho mỗi đề có trạng thái `official`**. SCRUM-19 chuẩn bị bộ hướng dẫn; SCRUM-37–40 thực hiện chạy và chấm. Theo [phân công mục 8.1](../../meeting/22-11-2026/phan_cong.md), không chạy hoặc chấm đề do chính mình soạn/chuyển. Quang phân chia đề sau khi kho đề được chốt.

Tài liệu liên quan:

- [Prompt chuẩn](evaluation-prompt.md), [mẫu metadata](run-metadata-template.json).
- [Checklist đầu vào không lộ đề](../benchmark-description/input-disclosure-checklist.md).
- [Luật chấm](scoring-rules.md), [mã kết quả](scoring-codes.md), [checklist nghiệm thu SCRUM-19](evaluation-readiness-checklist.md).

Các quyết định riêng cho đợt pilot trong tài liệu này là dự thảo để nhóm duyệt. Không thay đổi luật chấm đã có. Jira quy định 3 lượt, cụ thể hóa phạm vi 3–5 lượt của biên bản và luật chấm. Cấu trúc lưu bên dưới theo luật chấm hiện tại, chi tiết hóa đường dẫn ngắn trong phân công cũ. Không chỉnh sửa biên bản lịch sử.

## 2. Cấu hình chung của pilot

Bảng này là nguồn cấu hình để người chạy áp dụng và người review kiểm tra thủ công. Chưa có runner chính thức tự đọc hoặc tự xác thực các thiết lập này.

| Thiết lập | Giá trị |
| --- | --- |
| Model ID | `gemini-3.8-flash` (Gemini 3.8 Flash) |
| Cách chạy | Gemini API, `POST /v1beta/models/gemini-3.8-flash:generateContent` |
| Thinking | `generationConfig.thinkingConfig.thinkingLevel: MEDIUM` |
| Giới hạn output | `generationConfig.maxOutputTokens: 8192` |
| Timeout client | 120 giây |
| Định dạng | Prompt yêu cầu JSON thuần; không gửi responseMimeType hoặc response schema |
| Công cụ / system instruction | Không gửi; không bật search, grounding, code execution hoặc đọc repo |
| Tham số khác | Không gửi temperature, topP, topK, seed, safetySettings; giữ hành vi provider, không khẳng định giá trị mặc định cụ thể |
| Số lượt | 3 lượt độc lập/đề, mỗi lần gửi là request mới |
| Chi phí | Chỉ Free Tier; không tự bật billing hoặc chuyển trả phí, hết quota thì dừng và báo |

Phần cấu hình sinh nội dung trong request:

```json
{
  "generationConfig": {
    "thinkingConfig": {"thinkingLevel": "MEDIUM"},
    "maxOutputTokens": 8192
  }
}
```

[Thông số Google](https://aistudio.google.com/docs/models/gemini-3.8-flash) xác nhận model hỗ trợ medium, structured output và Free Tier. Người chạy vẫn phải kiểm tra tier/quota của project; `serviceTier: standard` trong response không xác nhận Free Tier.

Ngày 05/12/2026, Thanh đã chạy thử prompt audit qua API và nhận `{"findings":[]}` hợp lệ; xem notes trong [checklist](evaluation-readiness-checklist.md). Cấu hình trên chờ nhóm duyệt. Mỗi người cần kiểm tra quyền dùng model trên project dự kiến chạy. Khi thay prompt/model/cấu hình, cập nhật phiên bản quy trình, kiểm tra và duyệt lại; tách đợt kết quả mới. Theo dõi phản hồi bị cắt trên mẫu dài trước khi quyết định điều chỉnh giới hạn token.

## 3. Đóng gói đầu vào

1. Chọn bản đề có `status: official`, không do người chạy soạn/chuyển. Theo [quy ước trạng thái đề, mục 3.6](../benchmark-conventions/answer-schema-and-severity-matrix.md), người review chéo chỉ chuyển `reviewed` → `official` khi test khai thác của mọi lỗi chạy pass bằng Foundry trong Docker, dùng image và lệnh chuẩn trong mục "Chạy trong Docker" của `benchmark/README.md` trên branch `dev`, và ghi kết quả vào `reference/notes.md` của đề. Kiểm tra trạng thái và ghi nhận này trước khi chạy; người chạy không tự nâng trạng thái thay reviewer. Kiểm tra thêm [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md) trên đúng input gửi AI và lưu bản ghi review nội bộ.
2. Sao chép đúng bytes của `task.sol` và `description.md` cuối cùng, giữ encoding UTF-8, dòng trống và xuống dòng. Không thêm số dòng, không format lại code. Với nhiều file, giữ đường dẫn tương đối trong `task_files`; thêm `dependencies.md` nếu áp dụng theo quy ước mức 4.
3. Trích riêng phần prompt trong khối `text` của [prompt chuẩn](evaluation-prompt.md) thành `input/prompt.txt`; không lấy cả tài liệu Markdown.
4. Tạo thông điệp user duy nhất theo thứ tự: prompt → `Functional description:` → nguyên văn mô tả → `Source file: <đường dẫn tương đối>` và nội dung mỗi file theo thứ tự đã chốt → `Dependencies:` và nội dung nếu có. Dùng code fence có độ dài đủ để không xung đột với nội dung file. Dòng của source chỉ tính bên trong nội dung file, không tính heading/fence. Với một file, tên gửi AI luôn là `task.sol`; không gửi mã đề hoặc đường dẫn `benchmark/level-*/...`.
5. Lưu manifest mô tả role, thứ tự các thành phần, heading/fence và cách chuyển file. Lưu request body JSON thực tế sau khi loại bỏ thông tin xác thực. Các tham chiếu trong manifest trỏ đến snapshot có hash, không chỉ trỏ về file repo có thể thay đổi. Không gửi manifest hoặc metadata nội bộ cho AI.
6. Chỉ dữ liệu đề và prompt được đưa vào request. Không có `answer_key.json`, reference, test, bản sửa, comment, bảng mã lỗi, thông tin difficulty/severity, báo cáo Slither hoặc phản hồi lượt trước. Người chấm dùng bản đáp án nội bộ có revision riêng; không đính kèm đáp án vào package AI.

SHA-256 tính trên bytes của file lưu, không chuẩn hóa whitespace trước khi hash. Có thể dùng `shasum -a 256 <file>` trên macOS. Ngoài hash, luôn lưu snapshot thực tế; hash đơn lẻ không đủ phục dựng input.

## 4. Thực hiện ba lượt độc lập

Chỉ chạy chính thức khi checklist sẵn sàng đã đạt và cấu hình đã được duyệt.

1. Tạo request mới chỉ chứa prompt và dữ liệu đề hiện tại; không kèm lịch sử hoặc cache hội thoại lượt trước.
2. Áp dụng bảng cấu hình mục 2; ghi endpoint, client version và các setting thực tế vào metadata. Lưu request body không chứa credentials.
3. Gửi request, lưu nguyên văn nội dung trả về và response JSON nếu có.
4. Lặp lại với số lượt 1, 2, 3; không tự chọn câu trả lời tốt nhất.

Không hỏi tiếp để “sửa JSON”, không đưa gợi ý lỗi, không chọn lại câu trả lời tốt hơn. JSON sai, từ chối dạng văn bản hoặc output bị cắt nhưng có nội dung vẫn là phản hồi của lượt đó. Chấm định dạng theo luật hiện có; không chạy bù để thay thế lượt sai định dạng. Ba lượt độc lập không đồng nghĩa phải cho ra ba đáp án khác nhau.

## 5. Không phản hồi và thử lại

Áp dụng nguyên trạng quy tắc của [luật chấm, mục 1](scoring-rules.md):

- Không nhận được nội dung (lỗi API/kết nối, timeout hoặc rỗng/chỉ whitespace): thử lại ngay tối đa **3 lần**, nghĩa là tối đa 4 lần gửi gồm lần đầu. Mỗi lần gửi dùng phiên/request mới và đúng input/cấu hình; vẫn thuộc cùng `run_number`.
- Ghi từng attempt, thời điểm, lỗi/kết quả trong metadata và `run-<n>-log.md`. Không thử lại khi đã có nội dung chỉ vì nội dung sai định dạng.
- Nếu có phản hồi sau khi thử lại, giữ mọi bằng chứng attempt và chấm phản hồi nhận được cho lượt ban đầu.
- Nếu cả bốn lần gửi đều không có nội dung, kết luận `no_response`, dừng model, ghi đúng một dòng `no_response` trong bảng chấm, không sinh FN và không tính lượt này vào mẫu số. Model bị loại khỏi bảng tổng hợp theo luật chấm. Không tạo lượt giả cho phần chưa chạy.
- Muốn chạy lại sau khi khắc phục, dùng đợt mới cho toàn kho theo luật chấm. Thiếu dữ liệu hoặc metadata/output mâu thuẫn cần xác minh trước khi chấm.

## 6. Lưu và bàn giao kết quả

Tài liệu và template thuộc branch từ `documentation`. Kết quả thực tế được bàn giao trong các ticket chạy đánh giá trên branch từ `dev`, theo quy trình repo. Không chuyển toàn bộ `docs/` sang `dev`; mỗi đợt lưu bản snapshot cần thiết.

```text
results/<batch-id>/<model-slug>/<task_id>/run-<n>/
├── input/
│   ├── prompt.txt
│   ├── description.md
│   ├── task.sol
│   ├── request-manifest.json
│   └── request.json
├── metadata.json
├── run_<n>.json                      # chỉ khi có nội dung model trả về
├── run-<n>-log.md                     # bắt buộc nếu lỗi/thử lại
└── provider-response.json            # nếu nền tảng cung cấp
```

`results/<batch-id>/` là gốc kết quả của một đợt, tương ứng `<thư mục kết quả>` trong luật chấm. `model-slug` là tên thư mục an toàn do nhóm chốt, không nhất thiết là model ID; metadata phải lưu model ID đầy đủ. Mỗi lần chạy giữ cấu trúc `model/task_id/run-<n>` để người chấm tìm được. Với nhiều file thay `input/task.sol` bằng snapshot đúng các đường dẫn tương đối và bổ sung dependencies khi cần.

`run_<n>.json` giữ nguyên nội dung trả về kể cả JSON sai; không strip Markdown, sửa field, dịch hay prettify bản gốc. Không tạo file output giả khi không có nội dung. Nếu có dữ liệu chỉ whitespace, giữ nó trong artifact attempt để chứng minh nhưng không coi là output để chấm. Dữ liệu phân tích/chấm lưu riêng.

Sao chép [mẫu metadata](run-metadata-template.json) thành `metadata.json` và điền:

- `purpose`: `smoke_test` hoặc `benchmark`; `batch_id` riêng cho kiểm tra thử và chạy chính thức.
- `run_number`: 1–3; `runner_is_sample_author_or_converter` phải là `false` cho benchmark; thời điểm ISO 8601 có timezone, ví dụ `2026-12-05T09:00:00+07:00`.
- `requested_model_id`, `returned_model_version` nếu có; nếu provider không trả version, giữ `null` và giải thích ở `model_version_note`.
- Phiên bản prompt/protocol, revision đáp án nội bộ, review input; đường dẫn artifact tương đối từ thư mục lượt và hash từng file. Trường `configuration` trong metadata ghi model, endpoint, generationConfig, timeout và các tham số không gửi của lượt thực tế; không chỉ trỏ về bảng cấu hình có thể thay đổi.
- `request-manifest.json` ghi thứ tự nội dung, role, cách truyền file và đường dẫn tới `request.json` cùng SHA-256; lưu schema hoặc attachment/export bằng chứng nếu áp dụng.
- Mỗi phần tử `attempts`: `attempt_number` (1–4), `started_at`, `finished_at`, `fresh_session` (true), `result` (`content_received` hoặc `no_content`), `error` (null hoặc thông tin lỗi đã bỏ bí mật), `response_artifact` (đường dẫn bằng chứng hoặc null). Lưu artifact từng attempt dưới `attempts/attempt-<k>/` nếu có để không ghi đè.
- `execution_result`: `content_received` hoặc `no_response`; `format_check.status`: `not_checked`, `valid` hoặc `invalid`. Sai định dạng được chuyển thành `invalid_format` ở bảng chấm, không nhầm với lỗi kết nối. `usage` lưu thông tin token/chi phí provider thực sự trả về, không tự suy đoán.

Không lưu API key, authorization header, cookie hoặc bí mật trong request/response/log/ảnh. Việc bỏ credentials không được thay đổi nội dung prompt, source hay phản hồi model. Trước bàn giao, đối chiếu hash, metadata và nhật ký; chấm trên cùng một phiên bản đáp án theo luật chấm.

## 7. Kiểm tra thử và duyệt

Chạy kiểm tra trên mẫu riêng để xác nhận model truy cập được, settings hợp lệ, JSON có thể đọc và các snapshot/metadata đủ phục dựng lượt chạy. Không khẳng định đã kiểm tra khi chưa có output thật. Không dùng điểm của mẫu kiểm tra trong báo cáo benchmark và không điều chỉnh prompt dựa trên đáp án các đề chính thức.

Hạn kế hoạch nhóm duyệt là 04/12/2026. Tại ngày cập nhật 05/12, chưa ghi nhận duyệt; ghi ngày review thực tế, phiên bản và kết luận trong [checklist](evaluation-readiness-checklist.md), đồng thời thống nhất lại mốc chạy pilot. Việc tạo file, kiểm tra JSON hoặc merge không tự thay thế bằng chứng duyệt.
