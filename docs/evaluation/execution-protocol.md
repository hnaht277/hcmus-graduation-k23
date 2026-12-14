# Quy trình chạy Gemini pilot

Phiên bản: `scrum-19-protocol-0.4.0` — dự thảo, chờ nhóm duyệt. Làm rõ xác nhận thủ công hiệu lực kiểm chứng, output Slither và ánh xạ trạng thái; bằng chứng smoke test trước đó thuộc phiên bản `0.2.0`.
Ticket: [SCRUM-19](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19).

## 1. Phạm vi và tài liệu sử dụng

Đợt pilot chọn **Gemini 3.8 Flash (`gemini-3.8-flash`)** theo xác nhận của Thanh ngày 05/12/2026, dùng một cấu hình, một prompt và **3 lượt độc lập cho mỗi đề có trạng thái `official`**. SCRUM-19 chuẩn bị bộ hướng dẫn; SCRUM-37–40 thực hiện chạy và chấm. Theo [phân công mục 8.1](../../meeting/22-11-2026/phan_cong.md), không chạy hoặc chấm đề do chính mình soạn/chuyển. Quang phân chia đề sau khi kho đề được chốt.

Tài liệu liên quan:

- [Luồng chấm điểm](scoring-workflow.md) (tổng quan 5 bước, sơ đồ hoạt động và sơ đồ tuần tự).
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

1. Chọn đề `official`, không do người chạy soạn/chuyển; người chạy xem bằng chứng pass và đối chiếu bản đã test với bản hiện tại theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng). Chỉ đổi `status`/reviewer/ghi chú hoặc squash đổi ID không tự buộc chạy lại; phải xác minh code, test, danh sách `exploit_test`, cấu hình và dependency còn tương đương. Thiếu bằng chứng, commit sai/không truy xuất được hoặc không chắc thì kiểm chứng lại. Pass lưu bản ghi mới với `task_commit` nguồn thực tế, fail chưa cho chạy AI/Slither; không sửa bản ghi cũ hay dùng pass cũ bỏ qua fail mới. Ghi commit đã test, revision hiện tại, tham chiếu bằng chứng, người/ngày và kết luận vào ghi chú được `input_review_evidence` tham chiếu. Người review quyết định đổi `status` trên Git; đây là quy trình thủ công, chưa có runner tự kiểm tra.
2. `[ĐX]` **Làm sạch và kiểm tra lại đề trước khi gửi AI:** xác nhận mã nguồn đã loại bỏ toàn bộ comment (`//`, `/* ... */`, NatSpec và dòng SPDX) mà không làm thay đổi hành vi hay số dòng đã chốt trong đáp án; với đề một file, tên file đưa cho AI luôn được đặt/đổi thành `task.sol` (trung tính, không chứa mã đề hay tên gợi ý lỗi). Chạy lại [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md) trên đúng đầu vào sẽ gửi AI và lưu bản ghi review nội bộ. Nếu kiểm tra không đạt bất kỳ mục áp dụng nào, **chặn đề** (không gửi cho AI) và thông báo cho người soạn đề sửa (nếu mã nguồn thay đổi, phải cập nhật số dòng đáp án và kiểm chứng lại trước khi chạy).
3. Sao chép đúng bytes của `task.sol` và `description.md` cuối cùng, giữ encoding UTF-8, dòng trống và xuống dòng. Không thêm số dòng, không format lại code. Với nhiều file, giữ đường dẫn tương đối trong `task_files`; thêm `dependencies.md` nếu áp dụng theo quy ước mức 4.
4. Trích riêng phần prompt trong khối `text` của [prompt chuẩn](evaluation-prompt.md) thành `input/prompt.txt`; không lấy cả tài liệu Markdown.
5. Tạo thông điệp user duy nhất theo thứ tự: prompt → `Functional description:` → nguyên văn mô tả → `Source file: <đường dẫn tương đối>` và nội dung mỗi file theo thứ tự đã chốt → `Dependencies:` và nội dung nếu có. Dùng code fence có độ dài đủ để không xung đột với nội dung file. Dòng của source chỉ tính bên trong nội dung file, không tính heading/fence. Với một file, tên gửi AI luôn là `task.sol`; không gửi mã đề hoặc đường dẫn `benchmark/level-*/...`.
6. Lưu manifest mô tả role, thứ tự các thành phần, heading/fence và cách chuyển file. Lưu request body JSON thực tế sau khi loại bỏ thông tin xác thực. Các tham chiếu trong manifest trỏ đến snapshot có hash, không chỉ trỏ về file repo có thể thay đổi. Không gửi manifest hoặc metadata nội bộ cho AI.
7. Chỉ dữ liệu đề và prompt được đưa vào request. Không có `answer_key.json`, reference, test, bản sửa, comment, bảng mã lỗi, thông tin difficulty/severity, báo cáo Slither hoặc phản hồi lượt trước. Người chấm dùng bản đáp án nội bộ có revision riêng; không đính kèm đáp án vào package AI.

Trước khi tạo snapshot, ghi `benchmark_revision` bằng mã commit Git đầy đủ chứa bản đề được lấy từ `dev` (không ghi tên branch vì branch có thể thay đổi). Đối chiếu `task.sol`, `description.md` và các file đầu vào khác nếu có với nội dung tại commit đó. Nếu file đề đã sửa nhưng chưa commit hoặc snapshot không khớp commit, chưa chạy benchmark chính thức; trả người soạn chốt bản đề qua quy trình repo rồi kiểm tra lại. Không tự commit để hoàn tất bước này.

SHA-256 tính trên bytes của file lưu, không chuẩn hóa whitespace trước khi hash. Có thể dùng `shasum -a 256 <file>` trên macOS. Ngoài hash, luôn lưu snapshot thực tế; hash đơn lẻ không đủ phục dựng input.

## 4. Thực hiện ba lượt độc lập

Chỉ chạy chính thức khi checklist sẵn sàng đã đạt và cấu hình đã được duyệt.

1. Tạo request mới chỉ chứa prompt và dữ liệu đề hiện tại; không kèm lịch sử hoặc cache hội thoại lượt trước.
2. Áp dụng bảng cấu hình mục 2; ghi endpoint, client version và các setting thực tế vào metadata. Lưu request body không chứa credentials.
3. Gửi request, lưu nguyên văn nội dung trả về và response JSON nếu có.
4. Lặp lại với số lượt 1, 2, 3; không tự chọn câu trả lời tốt nhất.

Không hỏi tiếp để “sửa JSON”, không đưa gợi ý lỗi, không chọn lại câu trả lời tốt hơn. JSON sai, từ chối dạng văn bản hoặc output bị cắt nhưng có nội dung vẫn là phản hồi của lượt đó. Chấm định dạng theo luật hiện có; không chạy bù để thay thế lượt sai định dạng. Ba lượt độc lập không đồng nghĩa phải cho ra ba đáp án khác nhau.

### Chạy Slither

`[ĐX]` S04 chạy Slither trong Docker song song với AI trên đúng snapshot `input/task.sol` (đối chiếu SHA-256). Mỗi đề chạy một lượt `run-1` với cùng phiên bản/cấu hình công cụ; chưa chạy chế độ agent hay đề nhiều file trong MVP.

Ví dụ lệnh **bên trong môi trường Docker đã chuẩn bị Slither, compiler và dependency phù hợp**, tại thư mục chứa snapshot code:

```bash
slither task.sol --json slither-output.json
```

Lưu file JSON xuất ra vào thư mục lượt bên dưới. Không phân tích cả repo chứa đáp án/test bằng `slither .` để thay cho snapshot code. Ghi lệnh thực tế (kể cả đường dẫn và tham số khác nếu có), phiên bản và image digest; ví dụ lệnh không phải bằng chứng đã chạy. Tài liệu công cụ: [Usage](https://github.com/crytic/slither/wiki/Usage), [JSON output](https://github.com/crytic/slither/blob/master/docs/src/api/JSON-output.md).

```text
results/<batch-id>/slither/<task_id>/run-1/
├── input/                    # snapshot code phân tích
├── metadata.json
├── slither-output.json       # JSON nguyên bản nếu công cụ đã xuất
├── findings.json             # dữ liệu chuẩn hóa khi output đọc được
└── run-1-log.md               # stdout/stderr, mã thoát và lỗi khi có
```

Dùng mẫu metadata chung với `provider: null`, `requested_model_id: "slither"`, `returned_model_version` là phiên bản Slither thực tế; không để provider Google/model Gemini. Các trường prompt, token, chi phí API không áp dụng giữ `null`, không tạo dữ liệu giả. Giữ `protocol_version`, `benchmark_revision`, `answer_key_revision`, `input_review_evidence` và thời gian thực tế. Trường `configuration` ghi `slither_version`, `solc_version`, `docker_image`, `command`, `exit_code`; `artifacts.raw_output` trỏ tới output gốc cùng SHA-256, `artifacts.run_log` trỏ tới log, `notes` ghi đường dẫn/hash findings và thông tin detector cần review. Không thêm field cấp ngoài vào mẫu.

**Kiểm tra output trước khi chấm:**

- Output JSON có `success: true` và `results.detectors` là mảng thì có thể đọc kết quả. Mảng rỗng có nghĩa phân tích thành công nhưng không có cảnh báo detector; khi đó mới được ghi `findings: []` và chấm theo đáp án.
- `success: false`, lỗi biên dịch/thực thi, thiếu output hoặc output không đọc được: lưu bằng chứng thực tế, ghi log/notes và để phần Slither chưa hoàn tất, chưa đưa vào điểm chính thức. Không thay lỗi bằng findings rỗng hoặc FN. Không dùng `no_response`/`invalid_format` của AI cho lỗi công cụ. Nếu không có JSON thì không tạo file output giả.
- Không kết luận lỗi công cụ chỉ từ mã thoát khác 0: Slither có thể dùng mã thoát để báo có findings. Đối chiếu JSON, cấu hình CLI và log trước khi kết luận.

**S05 chuẩn hóa từng cảnh báo:**

| Output Slither | Cách dùng |
| --- | --- |
| `check` | Quy đổi detector sang mã `vuln_type` của nhóm; ví dụ `unchecked-lowlevel` → `unchecked-call-return`. Chưa quy đổi chắc chắn thì giữ mã gốc và chuyển `pending_review`, không tự đoán. |
| `impact` | Ghi severity; High/Medium vào điểm chính. Giữ Low/Informational và các cảnh báo phụ khác để review riêng, không xóa khỏi output gốc. |
| `confidence` | Giữ trong ghi chú đối chiếu detector; không dùng thay severity hoặc coi là phần trăm xác suất. |
| `elements` / `source_mapping` | Lấy file, contract/hàm từ phần tử và parent tương ứng; chọn vị trí câu lệnh được detector chỉ ra có căn cứ. Một cảnh báo có thể chứa nhiều phần tử/vị trí; không mặc định lấy dòng đầu hàm hay tách mọi phần tử thành một lỗi. |
| `description` | Giữ nội dung giải thích và tham chiếu chỉ số phần tử trong `results.detectors` ở log/notes để truy lại output gốc. |

Nếu không xác định được vị trí, dùng `line: null` và lý do `missing_line` theo luật chấm. Các trường khác chưa quy đổi được giữ dữ liệu gốc, ghi phần cần review trong log/notes, không tự tạo TP/FP khi còn mơ hồ. `findings.json` dùng cấu trúc chung `{"findings": [...]}`; mọi cảnh báo được ghép và xử lý duplicate theo cùng luật chấm của AI.

Ví dụ **minh họa rút gọn**, không phải output chạy thực tế; các phần tử source mapping và trường phụ đã lược bỏ:

```json
{
  "success": true,
  "error": null,
  "results": {
    "detectors": [
      {
        "check": "unchecked-lowlevel",
        "impact": "Medium",
        "confidence": "Medium",
        "description": "Illustrative unchecked call warning",
        "elements": []
      }
    ]
  }
}
```

Ví dụ này chưa đủ vị trí để chấm TP: phải đọc source mapping thực tế hoặc chuyển review. File gốc giữ nguyên, không được sửa thành định dạng findings của nhóm. Tên file output Slither khác `run_<n>.json` của AI, nhưng cùng đi qua S05 và bảng CSV chung.

### Đọc phản hồi thành danh sách cảnh báo

`[ĐX]` Sau khi nhận nội dung từ AI (`content_received`), bước đọc phản hồi (parser) chuyển phản hồi gốc thành danh sách cảnh báo (`findings`) trước khi chấm:

- **Định dạng hợp lệ:** phản hồi là đúng một đối tượng JSON có mảng `findings` theo [định dạng phản hồi AI](scoring-rules.md#định-dạng-phản-hồi-ai); cho phép bọc trong tối đa **đúng một** khối code fence ` ```json ... ``` ` (tùy chọn, chỉ có khoảng trắng thừa ngoài khối fence nếu có).
- **Sai định dạng (`invalid_format`):** mọi văn bản giải thích kèm theo trước hoặc sau JSON, nhiều khối fence, cấu trúc JSON lỗi, thiếu trường `findings` hoặc `findings` không phải mảng, hay văn bản từ chối đều bị đánh dấu `invalid_format` cho cả lượt và chấm như lượt không có cảnh báo nào.
- **Phát hiện thiếu trường bắt buộc:** nếu một phần tử trong `findings` thiếu trường bắt buộc (`vuln_type`, `contract`, `function`, `line`, `severity`, `description`, và `file` khi đề có nhiều file), chỉ phần tử đó không dùng được (ghi nhận lỗi vào `format_check.errors`), các phát hiện hợp lệ còn lại trong cùng lượt vẫn được giữ nguyên để chấm. Riêng `line: null` vẫn hợp lệ về định dạng (ghi `missing_line` khi đối chiếu theo [bảng mã chấm điểm](scoring-codes.md)).
- **Giữ nguyên phản hồi gốc:** tuyệt đối không chỉnh sửa, cắt fence hay định dạng lại file `run_<n>.json`. Danh sách cảnh báo sau khi đọc phải lưu thành file riêng (tách biệt với `run_<n>.json`) để chuyển sang bước chấm.

### Ánh xạ trạng thái lượt chạy

Bảng dưới áp dụng cho lượt AI đã xử lý xong. ERD dùng `Run.status` tổng hợp; metadata tách kết quả thực thi và định dạng, không thêm enum mới:

| `Run.status` | `execution_result` | `format_check.status` |
| --- | --- | --- |
| `ok` | `content_received` | `valid` |
| `invalid_format` | `content_received` | `invalid` |
| `no_response` | `no_response` | `not_checked` |

`ok` nghĩa là có phản hồi hợp lệ để chấm, không đồng nghĩa TP. Có nội dung nhưng `format_check.status: not_checked` là trạng thái trung gian, chưa xác định `Run.status` cuối. Lỗi từng phần tử findings vẫn theo mục parser ở trên, ghi `format_check.errors`, không mặc nhiên chuyển cả lượt sang `invalid_format`. Lượt chưa gửi vì quota không ghi `no_response` hay tạo kết quả chấm giả.

Với Slither phân tích thành công và chuẩn hóa hợp lệ, dùng `content_received`/`valid` để diễn tả có dữ liệu hợp lệ; mảng rỗng hợp lệ vẫn là `ok`. Lỗi biên dịch/thực thi hoặc output công cụ không đọc được ghi metadata/log theo mục Slither, giữ `execution_result: null`, `format_check.status: not_checked` và phần kết quả chưa hoàn tất, không ép thành một trong các trạng thái lỗi phản hồi AI. Không công bố điểm Slither cho phần lỗi hoặc chưa review xong.

## 5. Không phản hồi và thử lại

Áp dụng quy tắc dự thảo cập nhật theo góp ý giảng viên của [luật chấm, mục 1](scoring-rules.md):

- Không nhận được nội dung (lỗi API/kết nối, timeout hoặc rỗng/chỉ whitespace): thử lại ngay tối đa **3 lần**, nghĩa là tối đa 4 lần gửi gồm lần đầu. Mỗi lần gửi dùng phiên/request mới và đúng input/cấu hình; vẫn thuộc cùng `run_number`.
- Ghi từng attempt, thời điểm, lỗi/kết quả trong metadata và `run-<n>-log.md`. Không thử lại khi đã có nội dung chỉ vì nội dung sai định dạng.
- Nếu có phản hồi sau khi thử lại, giữ mọi bằng chứng attempt và chấm phản hồi nhận được cho lượt ban đầu.
- Nếu cả bốn lần gửi đều không có nội dung, kết luận `no_response`, ghi đúng một dòng `no_response` và một dòng `FN` cho mỗi lỗi High/Medium trong đáp án. Tính lượt này vào tổng số lượt và số lượt hỏng; tiếp tục lượt sau nếu còn ngân sách/quota. Model vẫn có trong bảng tổng hợp. `invalid_format` cũng tính là lượt hỏng và sinh `FN` theo cùng quy tắc.
- Nếu cả đợt bị chặn bởi ngân sách hoặc quota, áp dụng phần bên dưới: lượt đã thực hiện vẫn được chấm, lượt chưa chạy không sinh kết quả giả. Thiếu dữ liệu hoặc metadata/output mâu thuẫn cần xác minh trước khi chấm.

### Hết ngân sách hoặc quota

`[ĐX]` Khi chạm giới hạn ngân sách hoặc hết quota API giữa đợt (bao gồm hết hạn mức Free Tier ở đợt pilot):

- **Dừng gửi ngay:** ngừng gửi mọi request tiếp theo của đợt. Không chuyển sang model khác, tài khoản/API key khác hoặc bật trả phí (billing) giữa đợt.
- **Ghi nhật ký đợt:** liệt kê đầy đủ danh sách các đề và lượt chưa chạy (`task_id`, `run_number`) cùng thời điểm và nguyên nhân dừng vào nhật ký cấp đợt (ví dụ `results/<batch-id>/batch-log.md`).
- **Đánh dấu trạng thái đợt:** ghi nhận đợt ở trạng thái `incomplete` (chưa hoàn tất).
- **Không chấm lượt chưa chạy:** các lượt chưa thực hiện không đưa vào bảng chấm, không sinh dòng `FN` hay `no_response` và không tính là lượt hỏng.
- **Chạy tiếp (resume):** chỉ được chạy bổ sung các lượt chưa chạy trong **cùng đợt (`batch_id`)** khi giữ nguyên tuyệt đối cấu hình (model ID, thiết lập sinh nội dung, phiên bản prompt, phiên bản quy trình và bản snapshot kho đề). Nếu có bất kỳ thay đổi nào về cấu hình hoặc đề, phải mở đợt mới cho toàn bộ kho.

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
- `benchmark_revision`: mã commit Git đầy đủ đã đối chiếu với snapshot đề ở mục 3; áp dụng cho cả AI và Slither. Giữ nguyên khi chấm lại phản hồi cũ.
- `answer_key_revision`: mã commit Git đầy đủ chứa `answer_key.json` dùng để chấm. Có thể khác `benchmark_revision` khi đáp án được cập nhật sau review; ghi phiên bản đáp án thực sự dùng khi chấm lại, giữ lịch sử kết quả chấm trước đó. Hai revision là metadata nội bộ, không gửi AI; vẫn lưu snapshot và SHA-256 vì commit không thay thế bằng chứng đầu vào thực tế.
- Phiên bản prompt/protocol, review input; đường dẫn artifact tương đối từ thư mục lượt và hash từng file. Trường `configuration` trong metadata ghi model, endpoint, generationConfig, timeout và các tham số không gửi của lượt thực tế; không chỉ trỏ về bảng cấu hình có thể thay đổi.
- `request-manifest.json` ghi thứ tự nội dung, role, cách truyền file và đường dẫn tới `request.json` cùng SHA-256; lưu schema hoặc attachment/export bằng chứng nếu áp dụng.
- Mỗi phần tử `attempts`: `attempt_number` (1–4), `started_at`, `finished_at`, `fresh_session` (true), `result` (`content_received` hoặc `no_content`), `error` (null hoặc thông tin lỗi đã bỏ bí mật), `response_artifact` (đường dẫn bằng chứng hoặc null). Lưu artifact từng attempt dưới `attempts/attempt-<k>/` nếu có để không ghi đè.
- Với AI, `execution_result`: `content_received` hoặc `no_response`; `format_check.status`: `not_checked`, `valid` hoặc `invalid`. Sai định dạng được chuyển thành `invalid_format` ở bảng chấm, không nhầm với lỗi kết nối. Slither dùng các giá trị theo mục [Chạy Slither](#chạy-slither) và [bảng ánh xạ](#ánh-xạ-trạng-thái-lượt-chạy), không áp dụng lỗi phản hồi AI cho lỗi công cụ. `usage` lưu thông tin token/chi phí provider thực sự trả về, không tự suy đoán.

Không lưu API key, authorization header, cookie hoặc bí mật trong request/response/log/ảnh. Việc bỏ credentials không được thay đổi nội dung prompt, source hay phản hồi model. Trước bàn giao, đối chiếu hash, metadata và nhật ký; chấm trên cùng một phiên bản đáp án theo luật chấm.

## 7. Kiểm tra thử và duyệt

Chạy kiểm tra trên mẫu riêng để xác nhận model truy cập được, settings hợp lệ, JSON có thể đọc và các snapshot/metadata đủ phục dựng lượt chạy. Không khẳng định đã kiểm tra khi chưa có output thật. Không dùng điểm của mẫu kiểm tra trong báo cáo benchmark và không điều chỉnh prompt dựa trên đáp án các đề chính thức.

Hạn kế hoạch nhóm duyệt là 04/12/2026. Tại ngày cập nhật 05/12, chưa ghi nhận duyệt; ghi ngày review thực tế, phiên bản và kết luận trong [checklist](evaluation-readiness-checklist.md), đồng thời thống nhất lại mốc chạy pilot. Việc tạo file, kiểm tra JSON hoặc merge không tự thay thế bằng chứng duyệt.
