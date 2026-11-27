# Benchmark

Kho đề của nhóm. Cấu trúc thư mục và mã đề theo [quy ước đặt tên](../docs/benchmark-conventions/naming-and-folder-structure.md), đáp án theo [schema của My](../docs/benchmark-conventions/schema/answer_key.schema.json). Bản nháp, chờ nhóm duyệt.

## Chạy test

```bash
git submodule update --init                      # lần đầu clone, để tải lib/forge-std
cd benchmark
forge test                                       # tất cả đề mức 1-3
forge test --match-path "level-1/L1-001/*" -vv   # một đề
```

Đề mức 4 có `foundry.toml` riêng, chạy trong `reference/` của đề đó.

## Mã đề đã dùng

Trước khi soạn đề mới, thêm một dòng với số kế tiếp của mức rồi commit và push ngay để giữ số.

| `task_id` | Người soạn | Nguồn | Mô tả ngắn |
| --- | --- | --- | --- |
| `L1-001` | Khang | final_lab | Quỹ câu lạc bộ |

## Đổi mã

| Mã cũ | Mã mới | Ngày | Lý do |
| --- | --- | --- | --- |
