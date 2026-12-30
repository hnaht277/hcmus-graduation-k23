# Nghiên cứu liên quan

**Bản nháp hướng dẫn, chờ review.** Nơi đăng ký mảng, ghi nguồn và tổng hợp nghiên cứu cho Sprint 2 (21/12/2026–03/01/2027), theo [phân công ngày 20/12](../../meeting/20-12-2026/work-allocation.md).

## 1. Mục tiêu và mốc bàn giao

Tìm hiểu các paper và ứng dụng GitHub gần với đề tài: họ làm gì, làm thế nào, đồ án học được gì và có thể khác biệt ở đâu. Giai đoạn này tập trung tìm nguồn và tóm tắt đại ý; chưa yêu cầu viết hoàn chỉnh chương tổng quan luận văn.

Mỗi người chọn một mảng, đọc kỹ **1 paper chủ chốt**, tóm tắt **5 paper liên quan** và khảo sát **1–5 repo**. Toàn nhóm hướng tới 4 paper chủ chốt, 20 paper liên quan và 4–20 repo.

| Hạn        | Đầu ra                                                     |
| ---------- | ---------------------------------------------------------- |
| 27/12/2026 | Đủ danh sách paper và repo trong các bảng chung            |
| 30/12/2026 | Hoàn tất tóm tắt paper và ghi chép repo                    |
| 03/01/2027 | Hoàn tất tổng hợp theo mảng và tích hợp nội dung đã review |

Việc sửa/review đề Mức 2 được theo dõi ở các ticket riêng. Phần nghiên cứu ghi gợi ý cho Mức 2 nếu có, không tự thay đổi ranh giới đã được nhóm chốt.

## 2. Đăng ký mảng nghiên cứu

Tên mảng, người nhận, phạm vi và keyword bên dưới được để trống có chủ đích. Thành viên điền khi nhận một trong bốn task; không xem mỗi dòng là một mảng đã được chỉ định.

| Ticket                                                                 | Người thực hiện | Tên mảng           | Phạm vi / ranh giới với mảng khác                                                                                                                                          | Keyword ban đầu                                                                   |
| ---------------------------------------------------------------------- | --------------- | ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| [SCRUM-56](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-56) |                 |                    |                                                                                                                                                                            |                                                                                   |
| [SCRUM-57](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-57) | Quang           | Bộ đề và cách chấm | Bộ dữ liệu lỗ hổng, chỉ số và cách chấm khi đánh giá LLM kiểm định smart contract, gồm cả vấn đề nhiễm dữ liệu. Không đi sâu vào kỹ thuật cấy lỗi và cách phân mức độ khó. | `smart contract vulnerability benchmark`, `benchmark LLM smart contract auditing` |
| [SCRUM-58](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-58) |                 |                    |                                                                                                                                                                            |                                                                                   |
| [SCRUM-59](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-59) |                 |                    |                                                                                                                                                                            |                                                                                   |

Khi nhận task:

1. Đọc bảng và đề xuất một mảng liên quan đến đồ án. Trao đổi với nhóm để thống nhất phạm vi, tránh hai người khảo sát cùng một nội dung.
2. Điền người thực hiện, tên mảng, phạm vi và keyword vào bảng. Nếu thay đổi mảng sau đó, cập nhật bảng và ticket cùng lúc.
3. Đổi tên ticket thành `Survey Related Work on <Research Area>`; cập nhật phần chọn mảng trong description bằng tên mảng, phạm vi, keyword và lý do liên quan.
4. Tìm nguồn và bổ sung các bảng bên dưới trong quá trình làm.

Các keyword thầy gợi ý là **điểm xuất phát để tìm mảng và tài liệu**, có thể mở rộng. Các nhóm dưới đây không giới hạn số lượng hay tên mảng được chọn:

- `smart contract bug injection`, `vulnerability injection Solidity`, `LLM vulnerability injection Solidity`.
- `smart contract vulnerability benchmark`, `benchmark LLM smart contract auditing`.
- `vulnerability difficulty level benchmark`.

## 3. Bảng paper

Mỗi paper một dòng và một file trong `papers/`; thêm dòng ngay khi ghi nhận nguồn. Khi chưa tóm tắt, để trống ô file, sau đó bổ sung link khi file có thật.

| Tên paper                                                                                  | Loại     | Năm  | Mảng               | Người đọc | Link                                                                 | File tóm tắt                                  |
| ------------------------------------------------------------------------------------------ | -------- | ---- | ------------------ | --------- | -------------------------------------------------------------------- | --------------------------------------------- |
| BlockBench: Contamination-Controlled Evaluation of Large Language Models for Code Analysis | chủ chốt | 2026 | Bộ đề và cách chấm | Quang     | [ACL Anthology](https://aclanthology.org/2026.findings-aacl.154.pdf) | [2026-blockbench.md](papers/2026-blockbench.md) |

### Cách chọn và ghi paper

- Tìm trên arXiv, Google Scholar hoặc Semantic Scholar; tự mở nguồn gốc để kiểm tra paper có thật và đúng nội dung, kể cả khi AI hỗ trợ tìm.
- Theo phạm vi kỳ này, chọn paper công bố từ **12/2024 trở đi**; ghi rõ thời gian công bố và phiên bản đang đọc nếu có nhiều phiên bản.
- Dùng loại `chủ chốt` hoặc `liên quan`. Paper chủ chốt là paper gần đồ án nhất trong mảng, với mức liên quan khoảng 80% trở lên do người đọc tự đánh giá; giải thích trong 1–2 câu, không coi đây là điểm đo tự động.
- Sao chép [mẫu paper](templates/paper-template.md) thành `papers/<year>-<short-title>.md`. Paper liên quan tóm tắt đại ý khoảng 5–10 dòng; paper chủ chốt đọc và viết kỹ hơn.
- Trước khi thêm, kiểm tra tên, DOI/link và phiên bản trong bảng để tránh trùng. Nếu nguồn đã có và liên quan nhiều mảng, trao đổi cách dùng chung và bổ sung tham chiếu thay vì tạo bản tóm tắt trùng hoặc tính thành hai nguồn khác nhau.
- Số liệu và nhận định từ paper phải kèm trang/mục/bảng/hình để đối chiếu. Phần nhận xét của người đọc đặt riêng ở “Dùng được gì cho đồ án”. Không đưa PDF lên repo.

## 4. Bảng repo

Mỗi repo một dòng; một file trong `repos/` có thể được nhiều dòng tham chiếu vì chứa ghi chép của nhiều repo cùng mảng.

| Tên repo                        | Số sao | Commit gần nhất | Mảng               | Người tìm | Link                                                         | File ghi chép                                              |
| ------------------------------- | ------ | --------------- | ------------------ | --------- | ------------------------------------------------------------ | ---------------------------------------------------------- |
| Block-Bench/blockbench-artifact | 1      | 30/09/2026      | Bộ đề và cách chấm | Quang     | [GitHub](https://github.com/Block-Bench/blockbench-artifact) | [benchmark-and-scoring.md](repos/benchmark-and-scoring.md) |

### Cách chọn và ghi repo

- Tìm trên GitHub, ưu tiên repo gần đề tài, nhiều sao và còn hoạt động. Ghi số sao, ngày commit gần nhất và ngày kiểm tra trong file ghi chép; chưa đặt ngưỡng số sao hoặc thời gian hoạt động chung cho cả nhóm.
- Mở trực tiếp repo, đọc README và các phần tài liệu/code liên quan trước khi mô tả cách hoạt động. Nếu chưa xác minh được chi tiết, ghi rõ thay vì suy đoán.
- Sao chép [mẫu repo](templates/repo-template.md) thành `repos/<research-area>.md`. Mỗi mảng dùng một file, mỗi repo là một mục; lặp lại mục repo khi khảo sát thêm.
- Kiểm tra URL trong bảng để tránh trùng; dùng chung ghi chép hoặc trao đổi với nhóm nếu một repo phục vụ nhiều mảng.
- Khảo sát này không bắt buộc cài đặt hay chạy repo. Phân biệt điều đọc được trong nguồn với kết quả đã tự chạy, nếu sau này có thực hiện.

## 5. Tổng hợp theo mảng

Chưa có kết quả tổng hợp. Khi hoàn tất nghiên cứu, mỗi thành viên thêm một mục theo **tên mảng đã đăng ký**, ghi người thực hiện và liên kết tới paper/repo làm căn cứ.

Mỗi mục có một đoạn ngắn trả lời:

- Các công trình trong mảng đang giải quyết việc gì và theo những cách nào?
- Đồ án có thể học hoặc áp dụng điều gì? Điều kiện hay hạn chế là gì?
- Có gợi ý gì cho đề Mức 2, nếu có?

Tách đề xuất của cá nhân khỏi quyết định đã được nhóm thống nhất. [SCRUM-68](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-68) theo dõi phần tổng hợp toàn nhóm và chốt định hướng tiếp theo; không ghi một đề xuất chưa duyệt thành kết luận của nhóm.

## 6. Đặt tên, đóng góp và review

- Tên file bằng tiếng Anh, chữ thường, nối bằng dấu gạch ngang; không đặt tên người trong file/thư mục. Paper dùng `<year>-<short-title>.md`, ghi chép repo dùng `<research-area>.md`.
- Nội dung viết bằng tiếng Việt, giữ thuật ngữ tiếng Anh. Thay toàn bộ chỗ hướng dẫn trong template bằng nội dung thực; nếu thiếu dữ liệu, ghi “Chưa xác minh” hoặc “Không tìm thấy khi kiểm tra ngày …”.
- Thư mục `templates/` chứa mẫu, không phải nguồn nghiên cứu và không được tính vào chỉ tiêu paper/repo. `.gitkeep` chỉ giữ thư mục rỗng trong Git; có thể bỏ khi thư mục có file kết quả.
- Tạo branch riêng từ `documentation`, ví dụ `docs/SCRUM-56-research-<research-area>`. Dùng ticket thực tế của người làm.
- Thêm nguồn nào thì cập nhật dòng tương ứng trong README cùng với file ghi chép. Trước khi mở PR, đồng bộ thay đổi mới từ `documentation` và giữ nội dung của các thành viên khác khi xử lý xung đột.
- Commit tiếng Anh theo dạng `docs(SCRUM-56): add summary of <paper>` hoặc mô tả đúng thay đổi; mở PR vào `documentation`, có một bạn khác review rồi mới merge.
- Reviewer kiểm tra link nguồn, độ liên quan, trích dẫn, tách nhận xét cá nhân, trùng nguồn, link file và đủ các trường. Ghi nhận xét, yêu cầu sửa và kết luận review trực tiếp trên PR; không cần chép lại vào file nghiên cứu. Để tài liệu ở trạng thái nháp cho đến khi có quyết định review được ghi nhận trên PR.
- Commit và cập nhật Jira mỗi ngày làm việc theo phân công. Chỉ cập nhật trạng thái theo kết quả thực tế; có file/commit không tự có nghĩa là đã được nghiệm thu.

Phạm vi [SCRUM-55](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-55) là chuẩn bị cấu trúc, hướng dẫn, bảng đăng ký và template. Đăng ký mảng và điền kết quả thực tế thuộc SCRUM-56–59; không cần điền trước bốn mảng để bàn giao phần chuẩn bị.
