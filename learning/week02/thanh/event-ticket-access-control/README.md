# Bài cuối tuần 2 – Quản lý vé sự kiện

Mỗi địa chỉ có thể có một vé đang hiệu lực. Người triển khai contract là ban tổ chức (`organizer`) và có quyền cấp hoặc hủy vé. Trạng thái `hasActiveTicket` cho biết một địa chỉ có vé đang hiệu lực hay không.

## Lỗi và cách sửa

Trong [bản lỗi](src/EventTickets.sol#L25), `cancelTicket()` ở dòng 25–29 chỉ kiểm tra vé có đang hiệu lực rồi đặt `hasActiveTicket[attendee]` về `false` ở dòng 28. Người ngoài chỉ cần biết địa chỉ người tham dự là có thể hủy vé của họ.

Trong [bản sửa](src/EventTicketsFixed.sol#L25), dòng 26 kiểm tra `msg.sender` ngay khi vào hàm. Lời gọi từ địa chỉ khác `organizer` bị revert với `NotOrganizer()` trước khi trạng thái vé bị thay đổi.

## Chạy test

Trong thư mục bài, chạy lệnh sau. Thư viện `forge-std` đã có trong `lib/`, nên có thể chép riêng thư mục bài để chạy trên máy có Foundry và Solidity 0.8.24.

```bash
forge test --offline -v
```

Đã kiểm thử với Solidity 0.8.24, kết quả **3 PASS, 0 FAIL**. [File test Foundry](test/EventTickets.t.sol)

| Test | Kết quả xác nhận |
| --- | --- |
| `test_OutsiderCanCancelTicketOnOriginal` | Người ngoài hủy được vé của người tham dự. |
| `test_OutsiderCannotCancelTicketOnFixed` | Cùng lời gọi bị revert với `NotOrganizer()` và vé vẫn có hiệu lực. |
| `test_OrganizerCanStillCancelTicketOnFixed` | Ban tổ chức vẫn hủy được vé. |
