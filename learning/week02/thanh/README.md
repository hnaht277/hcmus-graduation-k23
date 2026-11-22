# Bài học tuần 2 của Ngô Hồng Thanh

MSSV 23127475.

- [Báo cáo 5 lab và bài cuối](23127475-report.md).
- [Bản PDF đã xuất](23127475-report.pdf).
- [Kết quả Slither trên dự án gốc](slither-report.json).
- [Bài cuối về quản lý vé sự kiện](event-ticket-access-control/README.md).

Cài Foundry và Solidity 0.8.24. Thư viện forge-std có sẵn trong lib của mỗi project.

Chạy 5 lab trong thư mục chứa README này.

```bash
forge test --offline -v
```

Chạy riêng Lab 4.

```bash
forge test --offline --match-path 'lab4/*.t.sol' -v
```

Chạy bài cuối bằng project riêng.

```bash
cd event-ticket-access-control
forge test --offline -v
```

PDF là bản xuất đã lưu. Markdown chứa hướng dẫn chạy theo cấu trúc hiện tại. JSON Slither lưu kết quả của dự án gốc với cấu trúc src/test, được giải thích trong báo cáo.
