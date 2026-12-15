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

## Checklist

- [ ] Đối chiếu minh chứng duyệt SCRUM-17/18 và thống nhất output JSON, checklist không lộ đề.
- [x] Nhóm review prompt: các trường JSON, vị trí dòng, mảng rỗng, nhiều file, không gợi ý lỗi mục tiêu.
- [x] Ghi model ID chính xác và cấu hình chạy tại mục 2 của quy trình.
- [x] Chạy thử prompt audit trên mẫu riêng, nhận JSON hợp lệ; phạm vi kiểm tra ghi trong notes.
- [ ] Các thành viên kiểm tra API trên project dự kiến dùng và xác nhận Free Tier/quota.
- [ ] Đề được phân công có `status: official`, bằng chứng kiểm chứng còn hiệu lực theo [MVP mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng) (kể cả bằng chứng cũ đủ điều kiện chuyển tiếp), và `input_review_evidence` tham chiếu xác nhận trước khi chạy.
- [x] Nhóm duyệt model, cấu hình, ba lượt độc lập/đề, thử lại và cách lưu input/output, metadata.
- [x] Ghi nhận phiên bản và kết luận nhóm theo xác nhận của Thanh ngày 15/12/2026.

## Notes

- Thanh chọn `gemini-3.8-flash` ngày 05/12/2026: Neon bị rào cản Paid; Hydrogen liên tục trả 503 qua API. Giữ nguyên biên bản lịch sử.
- Ngày 05/12/2026 lúc 17:43–17:45 (+07:00), Thanh chạy prompt `scrum-19-prompt-0.1.0` trên mẫu Counter riêng: thinking MEDIUM, maxOutputTokens 8192, timeout 120 giây. API trả modelVersion `gemini-3.8-flash`, finishReason `STOP`, output `{"findings":[]}`; tổng 840 token. Một lần thử trước đó trả 503. Chỉ giữ tóm tắt, không lưu folder bằng chứng chạy thử trong docs.
- Kiểm tra đạt đường đi API và JSON cho findings rỗng; chưa chứng minh độ chính xác audit, phát hiện không rỗng, mẫu dài/nhiều file hoặc độ ổn định ba lượt. Không tính mẫu thử vào benchmark.
- Free Tier do người chạy xác nhận; `serviceTier: standard` không chứng minh billing tier. Không bật billing, hết quota thì dừng và báo.
- Bỏ bằng chứng smoke trong docs không thay yêu cầu lưu input chính xác, raw output và metadata cho các lượt benchmark chính thức theo ticket và luật chấm.
- Smoke test ngày 05/12 thuộc protocol `0.2.0`; các kết quả lịch sử giữ nguyên phiên bản đã dùng.

## Kết luận nhóm

Ngày 15/12/2026, Thanh xác nhận nhóm đã xem và thống nhất sử dụng prompt `scrum-19-prompt-0.1.0`, protocol `scrum-19-protocol-0.4.0`, mẫu metadata `scrum-19-metadata-0.3.0` và checklist này. Các mục kiểm tra API/quota trên từng project và hiệu lực kiểm chứng từng đề được thực hiện trước khi chạy pilot.
