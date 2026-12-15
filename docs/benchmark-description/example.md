# Ví dụ điền template mô tả

Phiên bản: v1 — nhóm đã chốt. Tài liệu nội bộ cho [SCRUM-18](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-18).

Nhóm chốt tài liệu theo xác nhận của Thanh ngày 15/12/2026.

## Nội dung để đặt vào `description.md`

Ví dụ điền [template](template.md) theo [hướng dẫn](guidelines.md). Chỉ sao chép đoạn tiếng Anh trong khối bên dưới, không sao chép tiêu đề hoặc phần giải thích nội bộ.

```text
The contract manages ETH contributions and rewards for a shared pool. Members can contribute ETH and claim their credited rewards; the pool manager can supply ETH for reward distribution. Rewards are intended to be allocated in proportion to each member’s share of the total contributions.
```

## Đối chiếu nội bộ

Ví dụ dựa trên [RewardPool của Thanh ở tuần 2](../../learning/week02/thanh/lab4/RewardPool.sol). Đường dẫn này chỉ dành cho người review, không gửi AI vì chứa tên lab và thông tin phân loại. Đây là ví dụ mô tả, chưa phải package benchmark đã chuyển đổi hoặc được nghiệm thu.

| Thành phần template | Nội dung đã điền | Đối chiếu với code |
| --- | --- | --- |
| Câu 1: đối tượng và mục đích | Quản lý khoản góp ETH và phần thưởng của quỹ | Có số vốn góp và phần thưởng riêng cho từng địa chỉ. |
| Câu 2: vai trò và thao tác | Thành viên góp/nhận thưởng; người quản lý nạp/phân phối thưởng | Tương ứng với `stake`, `claimReward` và `distribute`; không mô tả khả năng rút vốn vì code không có thao tác đó. |
| Câu 3: quy tắc nghiệp vụ | Phân bổ thưởng theo tỷ lệ đóng góp | Nêu mục đích nghiệp vụ, không khẳng định phép tính trong code chính xác. |

Đoạn mô tả viết bằng tiếng Anh, có đúng 3 câu, không chứa tên loại lỗi, tên hàm, số dòng, số lượng lỗi, mức độ khó, mức nghiêm trọng, cách khai thác hay cách sửa. Mô tả bao quát chức năng thay vì chỉ nhấn mạnh một vị trí trong code.

Khi chuyển bài này thành benchmark, cần chuẩn bị `task.sol` đã làm sạch và chạy [checklist đầu vào](input-disclosure-checklist.md) trên package thực tế. Ví dụ này không thay thế việc review code và kiểm chứng bằng Foundry.

## Ví dụ cách viết cần tránh (chỉ dành cho người soạn)

| Câu không dùng | Lý do |
| --- | --- |
| “Hãy tìm lỗi chia trước nhân trong quỹ thưởng.” | Nêu thẳng loại lỗi và hướng phân tích. |
| “Chú ý phép tính trong hàm distribute.” | Chỉ vị trí cần kiểm tra. |
| “Một số thành viên có thể nhận 0 ETH do mất độ chính xác.” | Tiết lộ triệu chứng của lỗi mục tiêu. |
| “Hãy đổi thứ tự phép nhân và phép chia.” | Tiết lộ cách sửa. |

Các câu bị cấm ở bảng trên không thuộc `description.md` và không được đưa cho AI.
