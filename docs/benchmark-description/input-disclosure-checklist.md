# Checklist đầu vào AI: không lộ đề

Phiên bản: v1 — nhóm đã chốt. Áp dụng cho [SCRUM-18](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18), theo [phân công ngày 22/11](../../meeting/22-11-2026/phan_cong.md) và [quy ước của Khang](../benchmark-conventions/naming-and-folder-structure.md).

Nhóm chốt tài liệu theo xác nhận của Thanh ngày 15/12/2026.

Người soạn tự kiểm tra, sau đó người review kiểm tra lại **đúng nội dung và file AI thực sự được nhận**. Checklist là tài liệu nội bộ, không đính kèm đầu vào AI. Các ô dưới đây chưa được đánh dấu vì chưa review một package cụ thể.

## 1. Phạm vi nội dung được gửi

- [ ] Dữ liệu riêng của đề chỉ gồm `task.sol` và nội dung `description.md` đã điền. Prompt audit dùng bản chuẩn hóa chung của nhóm, không thêm gợi ý riêng cho đề.
- [ ] Không đính kèm đáp án, JSON Schema đáp án, bảng mã loại lỗi, ma trận nghiêm trọng, metadata mức độ khó hoặc mức nghiêm trọng của đề.
- [ ] Không đính kèm code gốc có ghi chú, bản sửa, diff bản sửa, file test, log Foundry, báo cáo Slither, báo cáo audit hoặc kết quả AI từ lượt trước.
- [ ] Không đưa tên lab, đường dẫn gốc chứa tên lỗi, cấu trúc kho đề, link nguồn bài tập, nội dung ticket hoặc ghi chú review vào đầu vào AI.

## 2. Code và tên AI nhìn thấy

- [ ] File đầu vào được đặt tên trung tính `task.sol`; tên contract, hàm, biến, error và chuỗi `require`/`revert` không gợi ý lỗi mục tiêu (ví dụ `Vulnerable`, `unsafe`, `Fixed`, `noCheck`).
- [ ] Đã bỏ toàn bộ comment, gồm `//`, `/* ... */`, NatSpec và dòng SPDX. Thông tin giấy phép/nguồn được giữ ở bản tham chiếu nội bộ khi cần.
- [ ] Việc bỏ comment hoặc đổi tên không làm thay đổi hành vi và lỗi cần đánh giá; giữ nguyên các dấu giống comment nằm trong string literal. Bản đã làm sạch vẫn biên dịch được.
- [ ] Đã chốt bản `task.sol` cuối cùng trước khi ghi số dòng đáp án. Số dòng tính từ 1, gồm dòng trống, trên đúng file gửi AI; không dùng số dòng của bản gốc hoặc bản in có tiền tố số dòng.

## 3. Mô tả chức năng

- [ ] `description.md` có đúng 2–3 câu hoàn chỉnh bằng tiếng Anh theo [template](template.md) và [hướng dẫn](guidelines.md), không còn placeholder, hướng dẫn điền hoặc giải thích nội bộ.
- [ ] Bản tiếng Anh giữ đúng ý nghiệp vụ, không thêm hoặc mất thông tin do dịch; dùng nguyên văn cùng bản mô tả cho mọi model/lượt chạy. Prompt chung cũng dùng tiếng Anh theo quy định đợt đánh giá.
- [ ] Mô tả đúng vai trò, thao tác và mục đích nghiệp vụ; không thêm chức năng không có trong contract hoặc khẳng định contract đã an toàn.
- [ ] Không nhắc tên/loại/số lượng lỗi, vị trí lỗi, tên hàm để gợi ý lỗi, triệu chứng đặc thù, kịch bản khai thác hoặc cách sửa.
- [ ] Không dùng mô tả lỗi trong đáp án thay cho mô tả chức năng; không sao chép bảng “cần tránh” từ tài liệu ví dụ vào đầu vào AI.

## 4. Kiểm tra cách chuyển đầu vào

- [ ] Với API/chat: xem lại toàn bộ payload hoặc tệp đính kèm trước khi gửi; chỉ có prompt chung và hai thành phần được phép. Dùng phiên mới cho mỗi lượt chạy, không mang lịch sử chứa đáp án vào phiên.
- [ ] Với agent đọc file: chỉ cung cấp một môi trường làm việc sạch chứa các file được phép; agent không có quyền đọc repo gốc, đáp án, bản sửa, test hay ghi chú qua thư mục cha, thư mục gắn thêm, symlink hoặc công cụ khác. Chỉ copy file chưa đủ nếu agent vẫn truy cập được repo gốc.
- [ ] Nếu chưa xác nhận được giới hạn truy cập của agent, chưa chạy đề ở chế độ đó; dùng API/chat với payload đã kiểm tra.
- [ ] Cùng một đề dùng cùng code, mô tả và prompt chung cho mọi model/lượt chạy. Lưu phiên bản hoặc hash đầu vào và cấu hình ở hồ sơ nội bộ để đối chiếu; không gửi metadata này như gợi ý cho AI.

## 5. Kết luận review

Chỉ cho phép chạy khi các mục áp dụng đã đạt. Mục không áp dụng cần ghi lý do, chẳng hạn dùng API nên không áp dụng bước môi trường agent. Nếu sửa code/mô tả sau review, kiểm tra lại các mục bị ảnh hưởng và cập nhật số dòng đáp án khi cần.

| Thông tin nội bộ | Giá trị cần điền |
| --- | --- |
| Mã đề | |
| Phiên bản/hash code và mô tả | |
| Phiên bản prompt chung | |
| Cách chạy: API/chat hoặc agent | |
| Người soạn / ngày tự kiểm tra | |
| Người review / ngày review | |
| Mục không áp dụng và lý do | |
| Kết luận: đạt hoặc cần sửa | |
| Link PR/Jira hoặc biên bản review | |

Việc package đạt checklist và việc **cả nhóm duyệt bộ template v1** là hai bước riêng. Với SCRUM-18, cần lưu minh chứng nhóm duyệt [hướng dẫn](guidelines.md), [template](template.md), [ví dụ](example.md) và checklist này trước khi đóng ticket.
