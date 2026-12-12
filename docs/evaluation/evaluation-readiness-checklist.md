# Checklist bàn giao SCRUM-19

Cập nhật: 05/12/2026 — dự thảo, chờ nhóm duyệt.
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
- [ ] Nhóm review prompt: các trường JSON, vị trí dòng, mảng rỗng, nhiều file, không gợi ý lỗi mục tiêu.
- [x] Ghi model ID chính xác và cấu hình chạy tại mục 2 của quy trình.
- [x] Chạy thử prompt audit trên mẫu riêng, nhận JSON hợp lệ; phạm vi kiểm tra ghi trong notes.
- [ ] Các thành viên kiểm tra API trên project dự kiến dùng và xác nhận Free Tier/quota.
- [ ] Các đề được phân công chạy chính thức có `status: official` **và** bản ghi kiểm chứng gần nhất ở `task_commit` hiện tại là `pass`; đã đối chiếu `result.json` và `forge.log` trong `results/verification/<task_id>/<task-commit>/<thời-gian-chạy>/` theo [đặc tả MVP, mục 7.5](../architecture/mvp-specification.md#75-kết-quả-kiểm-chứng). Mọi test phải pass trong Docker theo image/lệnh chuẩn ở `benchmark/README.md` trên `dev`. Người review đổi trạng thái theo [quy ước mục 3.6](../benchmark-conventions/answer-schema-and-severity-matrix.md#36-trạng-thái-đề-status); ghi chú trong `reference/notes.md` không thay thế bản ghi kiểm chứng đúng commit.
- [ ] Nhóm duyệt model, cấu hình, ba lượt độc lập/đề, thử lại và cách lưu input/output, metadata.
- [ ] Ghi ngày duyệt thực tế, phiên bản và kết luận review; bổ sung link PR/Jira khi có và khi được yêu cầu.

## Notes

- Thanh chọn `gemini-3.8-flash` ngày 05/12/2026: Neon bị rào cản Paid; Hydrogen liên tục trả 503 qua API. Giữ nguyên biên bản lịch sử.
- Ngày 05/12/2026 lúc 17:43–17:45 (+07:00), Thanh chạy prompt `scrum-19-prompt-0.1.0` trên mẫu Counter riêng: thinking MEDIUM, maxOutputTokens 8192, timeout 120 giây. API trả modelVersion `gemini-3.8-flash`, finishReason `STOP`, output `{"findings":[]}`; tổng 840 token. Một lần thử trước đó trả 503. Chỉ giữ tóm tắt, không lưu folder bằng chứng chạy thử trong docs.
- Kiểm tra đạt đường đi API và JSON cho findings rỗng; chưa chứng minh độ chính xác audit, phát hiện không rỗng, mẫu dài/nhiều file hoặc độ ổn định ba lượt. Không tính mẫu thử vào benchmark.
- Free Tier do người chạy xác nhận; `serviceTier: standard` không chứng minh billing tier. Không bật billing, hết quota thì dừng và báo.
- Bỏ bằng chứng smoke trong docs không thay yêu cầu lưu input chính xác, raw output và metadata cho các lượt benchmark chính thức theo ticket và luật chấm.
- Hạn kế hoạch 04/12 đã qua; chưa có bản ghi nhóm duyệt. Ghi ngày thực tế và thống nhất lại mốc pilot, không ghi lùi ngày.

## Review

Prompt: `scrum-19-prompt-0.1.0`; quy trình: `scrum-19-protocol-0.2.0`.

| Thành viên | Kết luận / ngày review / tham chiếu nếu có |
| --- | --- |
| My | Chờ review |
| Khang | Chờ review |
| Quang | Chờ review |
| Thanh | Chờ review |

Kết luận nhóm: chưa ghi nhận. Ghi kết luận review trong PR và cập nhật bản ghi này sau khi nhóm duyệt.
