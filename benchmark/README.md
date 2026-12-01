# Benchmark

Kho đề của nhóm. Cấu trúc thư mục, mã đề và cách đưa đề lên `dev` theo [quy ước đặt tên](https://github.com/hnaht277/hcmus-graduation-k23/blob/documentation/docs/benchmark-conventions/naming-and-folder-structure.md) trên branch `documentation`. Đáp án kiểm tra theo [schema](schema/answer_key.schema.json), bản copy từ schema của My trong `docs/`; sửa schema thì sửa cả hai bản. Bản nháp, chờ nhóm duyệt.

## Chạy test

```bash
git submodule update --init                      # lần đầu clone, để tải benchmark/lib/forge-std
cd benchmark
forge test                                       # tất cả đề mức 1-3
forge test --match-path "level-1/L1-001/*" -vv   # một đề
```

Đề mức 4 có `foundry.toml` riêng, chạy trong `reference/` của đề đó.

## Mã đề đã dùng

Khi soạn đề mới, thêm một dòng với số kế tiếp của mức ngay trong PR của đề. Nếu trước khi merge số đó đã bị PR khác dùng thì lấy số kế tiếp.

| `task_id` | Người soạn | Nguồn | Mô tả ngắn |
| --- | --- | --- | --- |
| `L1-001` | Khang | final_lab | Quỹ câu lạc bộ |
| `L1-002` | My | lab | Ngân hàng gửi/rút ETH |
| `L1-003` | Quang | lab | Kho nạp và rút token ERC-20 |
| `L1-004` | My | final_lab | Ví chung CLB có hạn mức chi theo ngày |
| `L1-005` | Thanh | lab | Quỹ góp ETH và phân phối phần thưởng |
| `L1-006` | Thanh | final_lab | Quản lý vé tham dự sự kiện |
| `L1-007` | Khang | lab | Kho ETH do một owner quản lý |
| `L1-008` | Khang | lab | Quỹ cho vay ETH có thế chấp |
| `L2-001` | Quang | final_lab | Quản lý tiền cọc và lượt thuê thiết bị |

## Đổi mã

| Mã cũ | Mã mới | Ngày | Lý do |
| --- | --- | --- | --- |
