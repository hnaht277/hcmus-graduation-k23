# Hướng dẫn viết mô tả chức năng benchmark

Phiên bản: v1 dự thảo — chờ nhóm review và duyệt. Ticket: [SCRUM-18](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18).

## Mục đích và phạm vi

Mỗi đề có một `description.md` gồm 2–3 câu mô tả nghiệp vụ trung tính, đi kèm `task.sol` khi gửi cho AI. Cùng một đề phải dùng cùng mô tả cho mọi model và mọi lượt chạy. Mô tả giúp AI hiểu contract phục vụ việc gì, không chỉ dẫn cách tìm lỗi.

Tài liệu này dành cho người soạn và người review. Chỉ sao chép phần mô tả đã điền vào `description.md` của đề; không gửi cả tài liệu hướng dẫn này cho AI. Prompt audit và định dạng output được thống nhất riêng trong task prompt chuẩn hóa.

## Khuôn 2–3 câu

Sao chép [template](template.md) vào `description.md` của đề, rồi điền các phần trong ngoặc vuông. File template chỉ chứa khuôn tiếng Anh, không chứa hướng dẫn nội bộ.

| Câu | Cần điền | Cách viết |
| --- | --- | --- |
| 1 | Đối tượng được quản lý và mục đích | Mô tả chức năng tổng thể, không nêu nguồn lab hoặc loại lỗi. |
| 2 | Vai trò và thao tác chính | Bao quát các thao tác liên quan ở mức nghiệp vụ, không chọn riêng hàm chứa lỗi để nhấn mạnh. |
| 3, tùy chọn | Quy tắc nghiệp vụ hoặc tương tác cần thiết | Chỉ thêm khi thiếu thông tin này sẽ khó hiểu mục đích contract; bỏ cả câu nếu không cần. |

## Quy tắc điền

- Viết 2 hoặc 3 câu hoàn chỉnh, ngắn gọn, bằng tiếng Anh theo template; xóa mọi placeholder. Câu thứ ba là tùy chọn; nếu không cần thì xóa cả câu.
- Mô tả hành vi nghiệp vụ dự kiến, không khẳng định code hiện tại thực hiện đúng hay an toàn. Quy tắc như phân phối theo tỷ lệ góp vốn được phép nêu, nhưng không mô tả phép tính sai hoặc cách sửa.
- Đối chiếu với code để không thêm chức năng chưa có, chẳng hạn khả năng rút vốn khi contract chỉ hỗ trợ nhận thưởng.
- Không nêu tên lỗi, số lượng lỗi, vị trí/dòng lỗi, kịch bản khai thác, hậu quả đặc thù của lỗi hoặc giải pháp sửa.
- Không nhắc tên hàm để hướng sự chú ý tới vị trí lỗi; ưu tiên diễn đạt thao tác theo nghiệp vụ.
- Không đưa mức độ khó, mức nghiêm trọng, đáp án, mã phân loại lỗi, kết quả Slither hay nguồn bài tập vào mô tả.
- Không dùng câu nhắc kiểm tra như “hãy chú ý thứ tự cập nhật”, “kiểm tra giá trị trả về” hoặc “tìm lỗi làm tròn”. Các ví dụ bị cấm này chỉ nằm trong hướng dẫn nội bộ.
- Với biến thể cùng chức năng, giữ mô tả tương đương về lượng thông tin; không bổ sung gợi ý theo lỗi đã cấy. Chốt mô tả trước khi chạy và không sửa theo kết quả của từng model.

## Ngôn ngữ trong đợt đánh giá

- Dùng tiếng Anh cho mọi `description.md` và prompt audit chung trong đợt benchmark này; tài liệu hướng dẫn và ghi chú review nội bộ có thể dùng tiếng Việt. Quy định cho prompt cần được áp dụng khi soạn task prompt chuẩn hóa.
- Cố định ngôn ngữ để giảm khác biệt điều kiện thí nghiệm giữa các đề và model. Đây là lựa chọn thiết kế benchmark, không phải khẳng định tiếng Anh luôn cho kết quả tốt hơn hoặc model phải dịch sang tiếng Anh trước khi suy luận.
- Cùng một đề dùng nguyên văn một bản mô tả tiếng Anh cho mọi model và lượt chạy. Không tự chọn ngôn ngữ hoặc dịch lại mô tả ở từng lượt.
- Người review kiểm tra bản tiếng Anh giữ đúng ý nghiệp vụ, không thêm hoặc mất thông tin và không vô tình gợi ý lỗi. Nếu nghiên cứu ảnh hưởng của ngôn ngữ sau này, tổ chức thành thí nghiệm riêng với các bản mô tả tương đương.

## Cách sử dụng và duyệt v1

1. Đọc bản code dự kiến đưa cho AI; điền khuôn thành `description.md` cạnh `task.sol` theo quy ước kho đề.
2. Đối chiếu với [ví dụ hoàn chỉnh](example.md) và thực hiện [checklist đầu vào](input-disclosure-checklist.md).
3. Người review kiểm tra tính đúng nghiệp vụ, độ dài và nguy cơ lộ đề. Ghi người review, ngày review, phiên bản tài liệu và kết luận trong PR hoặc Jira.
4. Cả nhóm duyệt bốn tài liệu (hướng dẫn, template, ví dụ và checklist) của SCRUM-18 để chốt v1; lưu link minh chứng vào ticket. Chưa coi trạng thái dự thảo là đã được nhóm duyệt.

## Tham chiếu

- [Phân công ngày 22/11, mục 2 và 8.4](../../meeting/22-11-2026/phan_cong.md).
- [Quy ước tên file và thư mục của Khang, mục 2 và 4](../../task_n_output/Khang/benchmark-naming-and-folder-conventions.md).
