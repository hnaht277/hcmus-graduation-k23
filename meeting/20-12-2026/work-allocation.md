# PHÂN CÔNG TASK 2 TUẦN (21/12/2026 - 03/01/2027)

**Đề tài:** Nền tảng đánh giá AI kiểm định bảo mật Smart Contract theo thang độ khó

**Thành viên:** My, Khang, Quang, Thanh

---

## 1. Mục tiêu

Chương vừa rồi là tổng quan và hiểu đề tài làm gì. Chương này tìm hiểu "đối thủ": các paper và ứng dụng trên GitHub giống hoặc gần giống đề tài, họ làm gì, làm như thế nào. Kết quả dùng để:

- Có thêm định hướng cho đồ án: nên làm gì, bỏ gì, khác người ta ở đâu.
- Có cơ sở quyết định đề Mức 2 nên ra sao.

Giai đoạn này chủ yếu là **tìm được paper và tóm tắt đại ý**, chưa cần viết lại.

**Kết quả cần có vào 03/01:**

| Sản phẩm | Mỗi người | Cả nhóm |
| --- | --- | --- |
| Paper chủ chốt, liên quan nhất tới đề tài (≥ 80%), đọc kĩ và tóm tắt | 1 | 4 |
| Paper liên quan khác, tóm tắt đại ý | 5 | 20 |
| Repo GitHub giống/gần giống, xem cách họ làm | 1 - 5 | 4 - 20 |
| Đề Mức 2 sửa theo ranh giới đã chốt | Xem mục 5 | L2-001, 003, 004, 005 |

---

## 2. Mảng nghiên cứu

Mỗi người tự chọn một mảng có liên quan đến các từ khóa dưới đây, rồi báo tên mảng cho nhóm để không trùng nhau. Các từ khóa chỉ là ví dụ, mỗi người tự nghĩ thêm.

- **Cấy lỗi:** `smart contract bug injection`, `vulnerability injection Solidity`, `LLM vulnerability injection Solidity`
- **Bộ đề và cách chấm:** `smart contract vulnerability benchmark`, `benchmark LLM smart contract auditing`
- **Mức đề:** `vulnerability difficulty level benchmark`

---

## 3. Cách tìm và chọn

**Nơi tìm:** arXiv, Google Scholar, Semantic Scholar, GitHub.

**Paper:**

- Không quá 2 năm, tức là đăng từ 12/2024 trở đi. Paper cũ hơn đã lỗi thời nên không dùng.
- Paper chủ chốt là paper liên quan nhất tới đồ án trong mảng mình chọn, khoảng 80% trở lên. Mỗi người tự đánh giá và ghi 1 - 2 câu vì sao chọn.

**Repo GitHub:** nhiều sao và còn hoạt động.

Có thể nhờ AI tìm và tổng hợp, nhưng phải tự mở link kiểm tra paper, repo có thật và đúng nội dung.

---

## 4. Các mốc chính

| Hạn | Cần xong |
| --- | --- |
| 27/12 | Tìm đủ paper và repo, ghi vào bảng chung |
| 30/12 | Tóm tắt xong paper và repo |
| 03/01 | Viết xong phần tổng hợp, sửa và review chéo đề Mức 2 |

**Phần tổng hợp:** mỗi người viết một đoạn ngắn về mảng của mình: người ta đang làm gì, đồ án học được gì, gợi ý gì cho đề Mức 2 (nếu có).

---

## 5. Sửa đề Mức 2

Đề Mức 2 chỉ đổi bối cảnh nghiệp vụ, không đổi logic nghiệp vụ. Đề `L2-002` của My đã làm đúng, mọi người lấy đề này làm reference để sửa đề của mình. Cách sửa thì mỗi người tự tìm.

| Đề | Người sửa | Review |
| --- | --- | --- |
| `L2-001` | Quang | Khang |
| `L2-003` | Thanh | My |
| `L2-004` | Khang | Quang |
| `L2-005` | Quang | Thanh |

**Lưu ý:** `L2-001` và `L2-005` chưa có đề gốc Mức 1.

---

## 6. Ghi kết quả vào repo

Tất cả nằm trong `docs/research/`, trên branch `documentation`. Thanh tạo sẵn thư mục này và nhập task lên Jira ngày 21/12.

```
docs/research/
├── README.md                  bảng paper, bảng repo, phần tổng hợp
├── papers/
│   └── 2025-short-title.md    mỗi paper một file
└── repos/
    └── bug-injection.md      mỗi người một file, đặt theo mảng
```

**Quy tắc:**

- Tên file bằng tiếng Anh, chữ thường, nối bằng dấu gạch ngang. Paper đặt theo `<năm>-<tên-ngắn>.md`, file repo đặt theo tên mảng. Không đặt tên người vào tên file hay thư mục.
- Nội dung viết bằng tiếng Việt, thuật ngữ giữ tiếng Anh.
- Thêm paper hoặc repo nào thì thêm luôn một dòng vào bảng tương ứng trong `README.md`. Xem bảng trước khi thêm để không trùng.
- Không đưa file PDF của paper lên repo, chỉ để link.
- Số liệu, nhận định lấy từ paper thì ghi rõ ở mục hoặc trang nào. Ý kiến của mình để riêng ở phần "Dùng được gì cho đồ án".
- Mỗi người làm trên branch riêng tách từ `documentation`, ví dụ `docs/SCRUM-XX-research-bug-injection`. Commit dạng `docs(SCRUM-XX): add summary of <paper>`. Mở PR vào `documentation`, một bạn khác xem rồi merge.

**Hai bảng chung trong `README.md`:**

Bảng paper:

| Tên paper | Loại | Năm | Mảng | Người đọc | Link | File tóm tắt |
| --- | --- | --- | --- | --- | --- | --- |
| (tên paper) | chủ chốt / liên quan | 2025 | (mảng) | (tên) | (link gốc) | (link file) |

Bảng repo:

| Tên repo | Số sao | Commit gần nhất | Mảng | Người tìm | Link | File ghi chép |
| --- | --- | --- | --- | --- | --- | --- |
| (tên repo) | (số sao) | (ngày) | (mảng) | (tên) | (link GitHub) | (link file) |

**Nội dung file paper:**

- Tên, tác giả, năm, link, có code hoặc dữ liệu không.
- Đại ý: họ giải quyết vấn đề gì, làm thế nào, kết quả ra sao. Paper liên quan khoảng 5 - 10 dòng, paper chủ chốt viết kĩ hơn.
- Vì sao chọn (chỉ paper chủ chốt).
- Dùng được gì cho đồ án.

**Nội dung file repo:** mỗi repo một mục trong file, gồm:

- Link, số sao, lần commit gần nhất (ghi ngày xem).
- Repo làm gì, làm như thế nào.
- Dùng được gì cho đồ án.

---

## 7. Hoàn thành khi

- Mỗi người có 1 paper chủ chốt, 5 paper liên quan và 1 - 5 repo, đã tóm tắt và có trong `docs/research/`.
- Nhóm thống nhất được định hướng tiếp theo cho đồ án và cách làm đề Mức 2.
- Commit GitHub và cập nhật Jira mỗi ngày làm việc.
