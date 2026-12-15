# Checklist bàn giao SCRUM-19

Cập nhật: 15/12/2026 — nhóm đã chốt bộ tài liệu SCRUM-19.
Ticket: [SCRUM-19](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-19).

## Bộ đầu ra

| File | Mục đích |
| --- | --- |
| [evaluation-prompt.md](evaluation-prompt.md) | Prompt tiếng Anh và định dạng JSON đầu ra. |
| [execution-protocol.md](execution-protocol.md) | Cấu hình chung, cách gửi input, ba lượt độc lập, xử lý lỗi và lưu kết quả. |
| [run-metadata-template.json](run-metadata-template.json) | Mẫu ghi thông tin mỗi lượt benchmark, điền thủ công hoặc bằng runner sau này. |
| Tài liệu này | Checklist và notes kiểm tra, bản ghi review. |

Cấu hình được mô tả tại mục 2 của quy trình để người chạy áp dụng và người review kiểm tra. Không có file cấu hình dùng để thực thi hoặc công cụ tự kiểm tra cấu hình trong phạm vi tài liệu này.

## Bộ tài liệu đã chốt

Nhóm đã thống nhất prompt `scrum-19-prompt-0.1.0`, protocol `scrum-19-protocol-0.4.0`, mẫu metadata `scrum-19-metadata-0.3.0` và checklist này ngày 15/12/2026, theo xác nhận của Thanh.

- Prompt và định dạng JSON đầu ra.
- Model, cấu hình, ba lượt độc lập/đề và quy tắc thử lại.
- Cách lưu input, output và metadata.

## Kiểm tra trước pilot

- [ ] Đối chiếu đầu ra JSON với [luật chấm](scoring-rules.md) và đầu vào với [checklist không lộ đề](../benchmark-description/input-disclosure-checklist.md).
- [ ] Kiểm tra API trên project dự kiến dùng và xác nhận Free Tier/quota.
- [ ] Đề được phân công có `status: official`, bằng chứng kiểm chứng còn hiệu lực theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng) (kể cả bằng chứng cũ đủ điều kiện chuyển tiếp), và `input_review_evidence` tham chiếu xác nhận trước khi chạy.

## Kết quả thử API

- Thanh chọn `gemini-3.8-flash` ngày 05/12/2026: Neon bị rào cản Paid; Hydrogen liên tục trả 503 qua API.
- Ngày 05/12/2026 lúc 17:43–17:45 (+07:00), Thanh chạy prompt `scrum-19-prompt-0.1.0` trên mẫu Counter riêng: thinking MEDIUM, maxOutputTokens 8192, timeout 120 giây. API trả modelVersion `gemini-3.8-flash`, finishReason `STOP`, output `{"findings":[]}`; tổng 840 token. Một lần thử trước đó trả 503.
- Kiểm tra đạt đường đi API và JSON cho findings rỗng; chưa chứng minh độ chính xác audit, phát hiện không rỗng, mẫu dài/nhiều file hoặc độ ổn định ba lượt. Không tính mẫu thử vào benchmark.
- Free Tier do người chạy xác nhận; `serviceTier: standard` không chứng minh billing tier. Không bật billing, hết quota thì dừng và báo.
- Lần thử ngày 05/12 sử dụng protocol `0.2.0`. Benchmark chính thức lưu input, output và metadata theo [quy trình chạy](execution-protocol.md).
