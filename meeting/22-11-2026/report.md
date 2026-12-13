# DÀN Ý BÁO CÁO VỚI THẦY – KẾT QUẢ 2 TUẦN (23/11 – 13/12/2026)

## Thứ tự trình bày

| #   | Phần                       | Ý nhỏ cần báo cáo                                                                                                                                                                                                                                                                                  | Nguồn / người phụ trách                       |
| --- | -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| 0   | Mở đầu                     | (a) 7 mục tiêu 2 tuần · (b) Kết quả kỳ vọng so với thực tế: kho đề 13–17 đề, tài liệu kiến trúc, kết quả chấm Gemini, báo cáo nghiệm thu (đạt / chưa đạt)                                                                                                                                          | `phan_cong.md:11–23`                          |
| 1   | Quy ước v1 đã chốt (25/11) | (a) Schema `answer_key.json` · (b) Ma trận nghiêm trọng (impact × likelihood) · (c) Đặt tên file đề + cấu trúc thư mục kho đề · (d) Luật chấm + mã chấm + ví dụ chấm Lab 3 · (e) Template mô tả đề                                                                                                 | (a)(b) My · (c) Khang · (d) Quang · (e) Thanh |
| 2   | Kho đề                     | (a) Tổng số đề: · (b) Thống kê theo mức khó · theo mức nghiêm trọng (c) Trạng thái đề (`draft`/`reviewed`/`official`) · (d) Quy trình chuyển đề + review chéo + kiểm chứng Foundry trong Docker                                                                                                    | `benchmark/README.md` (branch `dev`); cả nhóm |
| 3   | Đặc tả kiến trúc sơ khởi   | (a) Tổng quan kiến trúc + sơ đồ component (6 thành phần) · (b) Đặc tả MVP: phạm vi, actor, UC-01–07, input/output · (c) ERD + use case · (d) Luồng chấm (activity + sequence) · (e) Ràng buộc "không lộ đề" + prompt chuẩn hóa                                                                     | (a) Khang · (b)(e) Thanh · (c) My · (d) Quang |
| 4   | Khó khăn & đề xuất         | (a) Khó khăn trong 2 tuần · (b) Đề xuất cho giai đoạn tiếp theo                                                                                                                                                                                                                                    | Cả nhóm (biểu mẫu nghiệm thu)                 |
| 5   | Câu hỏi cần thầy xác nhận  | (a) "Mức lỗi" trong ma trận nghiêm trọng = likelihood (khả năng khai thác) – `phan_cong.md:190` · (b) **Ranh giới đề Mức 2** (chọn A/B) – `level-2-boundary.md`; chặn phần 4 · (c) Q1–Q3 ở mục 10 "Câu hỏi cần review" trong `initial-system-architecture.md` · (d) Các câu hỏi khác nhóm gom được | My                                            |

---

## Tài liệu trên repo theo từng phần

Ghi đúng branch khi đưa link cho thầy.

| Phần    | File                                                                                                                                   | Branch                                      |
| ------- | -------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| 1(a)(b) | `docs/benchmark-conventions/answer-schema-and-severity-matrix.md`, `docs/benchmark-conventions/schema/answer_key.schema.json`          | `documentation`                             |
| 1(c)    | `docs/benchmark-conventions/naming-and-folder-structure.md`, `docs/benchmark-conventions/README.md`                                    | `documentation`                             |
| 1(d)    | `docs/evaluation/scoring-rules.md`, `scoring-codes.md`, `examples/lab-3-scoring-example.md`, `examples/sample-scoring.csv`             | `documentation`                             |
| 1(e)    | `docs/benchmark-description/template.md`, `guidelines.md`, `example.md`                                                                | `documentation`                             |
| 2       | `benchmark/README.md`, `benchmark/level-1/L1-001…L1-008`, `benchmark/level-2/L2-001…L2-005`, `benchmark/schema/answer_key.schema.json` | `dev`                                       |
| 3(a)    | `docs/architecture/initial-system-architecture.md`, `docs/architecture/component-diagram.md`, **đang cần sửa**                         | `docs/SCRUM-36-initial-system-architecture` |
| 3(b)    | `docs/architecture/mvp-specification.md`                                                                                               | `documentation`                             |
| 3(c)    | `docs/erd-usecase/ERD-diagram.md`, `ERD.png`, `use-case.md`, `useCase.png`                                                             | `documentation`                             |
| 3(d)    | `docs/evaluation/scoring-workflow.md` (SCRUM-36 có bản sửa)                                                                            | `documentation`, `docs/SCRUM-36-…`          |
| 3(e)    | `docs/benchmark-description/input-disclosure-checklist.md`, `docs/evaluation/evaluation-prompt.md`                                     | `documentation`                             |
| 3(f)    | `docs/Q&A.md`                                                                                                                          | `documentation`                             |
| 5(b)    | `meeting/22-11-2026/level-2-boundary.md`                                                                                               | `documentation`                             |
| 0       | `docs/project-overview.md`, `meeting/22-11-2026/Meeting_22_11_2026.md`, `phan_cong.md`                                                 | `documentation`                             |
