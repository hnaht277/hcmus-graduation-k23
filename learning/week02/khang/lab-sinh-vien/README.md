# Bộ 5 lab Foundry – Nhóm 3 (tuần 2)

Mỗi lab là một contract có một lỗi. Nhiệm vụ: tìm lỗi, viết test chứng minh lỗi có thật, sửa lỗi, rồi chứng minh bản sửa an toàn.

## Chuẩn bị

1. Cài Foundry (xem tài liệu "Gói học 2 tuần", phần Cài đặt công cụ). Kiểm tra bằng `forge --version`.
2. Giải nén thư mục này, mở terminal tại đây, chạy:

```
forge build
forge test
```

Lần đầu Foundry tự tải trình biên dịch Solidity 0.8.24. Thư viện `forge-std` đã có sẵn trong `lib/`.

Lúc đầu cả 5 test đều **đỏ (FAIL)** với chữ "TODO". Đó là bình thường: bạn làm xong lab nào thì test của lab đó chuyển **xanh (PASS)**.

Chạy riêng một lab: `forge test --match-path test/Lab1Reentrancy.t.sol -vvv`

## 5 lab

| Lab | Loại lỗi | Contract | File test |
| --- | --- | --- | --- |
| 1 | Rút tiền nhiều lần (reentrancy) | `src/lab1-reentrancy/Bank.sol` | `test/Lab1Reentrancy.t.sol` |
| 2 | Thiếu kiểm tra quyền | `src/lab2-access-control/Treasury.sol` | `test/Lab2AccessControl.t.sol` |
| 3 | Không kiểm tra giá trị trả về | `src/lab3-unchecked-return/TokenVault.sol` | `test/Lab3UncheckedReturn.t.sol` |
| 4 | Chia trước nhân | `src/lab4-divide-before-multiply/RewardPool.sol` | `test/Lab4DivideBeforeMultiply.t.sol` |
| 5 | Sai thứ tự kiểm tra | `src/lab5-check-order/MiniLending.sol` | `test/Lab5CheckOrder.t.sol` |

## Mỗi lab làm 4 bước

1. **Đọc contract**, chỉ ra hàm và dòng có lỗi. Viết 2–3 câu giải thích vì sao đó là lỗi.
2. **Chứng minh lỗi:** điền phần TODO trong file test, xóa dòng `revert("TODO...")`, chạy cho tới khi test xanh.
3. **Sửa lỗi:** tạo file `...Fixed.sol` cùng thư mục (ví dụ `BankFixed.sol`), chỉ sửa đúng chỗ lỗi.
4. **Chứng minh bản sửa an toàn:** viết thêm test (ví dụ `test_AttackFailsOnFixed`) tấn công y như bước 2 vào bản đã sửa; tấn công phải thất bại (gợi ý: `vm.expectRevert`), test vẫn xanh.

Xong cả 5 lab: chạy Slither trên từng contract lỗi, ghi lại Slither có báo đúng lỗi không.

## Quy định

- Tự làm, không chép lời giải trên mạng. Được hỏi AI để hiểu cú pháp, nhưng phải tự giải thích được từng dòng mình viết.
- Bí quá 30 phút thì đọc gợi ý trong file test, rồi hỏi bạn cùng nhóm.
