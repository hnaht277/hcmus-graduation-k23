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

### Chạy trong Docker (điều kiện để đề lên `official`)

Để chuyển `reviewed` → `official`, người review chạy test bằng image chuẩn dưới đây để mọi người có cùng môi trường:

| Thành phần | Version                                                     |
| ---------- | ----------------------------------------------------------- |
| Image      | `ghcr.io/foundry-rs/foundry:v1.9.0` (forge 1.9.0)           |
| solc       | 0.8.24 (cố định trong `foundry.toml`, forge tự tải lần đầu) |

Mở Docker Desktop, đứng ở thư mục `benchmark/` rồi chạy (PowerShell hoặc WSL).

**Lần đầu trên mỗi máy:** tạo volume `foundry-svm` để giữ solc giữa các lần chạy (container bị xóa sau mỗi lần nhờ `--rm`). Volume mới thuộc `root`, phải chuyển quyền cho user `foundry` của image, nếu không forge báo `Permission denied`:

```bash
docker run --rm -u root -v foundry-svm:/home/foundry/.svm ghcr.io/foundry-rs/foundry:v1.9.0 "chown foundry:foundry /home/foundry/.svm"
```

**Mỗi lần test một đề** (đổi `L1-001` thành mã đề cần chạy):

```bash
docker run --rm -v "${PWD}:/work" -v foundry-svm:/home/foundry/.svm -w /work ghcr.io/foundry-rs/foundry:v1.9.0 "forge test --force --match-path 'level-1/L1-001/*' -vv"
```

- Cả lệnh `forge ...` nằm trong **một** cặp ngoặc kép (entrypoint của image là `sh -c`).
- `--force` bắt forge compile lại từ đầu trong Docker, không dùng lại `out/`, `cache/` có thể đã build bằng forge trên máy.
- Lần chạy đầu forge tải solc vào volume; các lần sau dùng lại, không cần mạng.
- Đạt khi mọi test `[PASS]`, `0 failed`. Khi đó đổi `status` thành `"official"` và ghi vào `reference/notes.md` của đề: `Chạy ngày <dd/mm/yyyy> trong Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): <x>/<x> pass.`
- Xóa `foundry.lock` nếu forge tự sinh; `out/`, `cache/` đã có trong `.gitignore`.
- Đổi version image thì chỉ sửa ở mục này.

## Mã đề đã dùng

Khi soạn đề mới, thêm một dòng với số kế tiếp của mức ngay trong PR của đề. Nếu trước khi merge số đó đã bị PR khác dùng thì lấy số kế tiếp.

| `task_id` | Người soạn | Nguồn     | Mô tả ngắn                             |
| --------- | ---------- | --------- | -------------------------------------- |
| `L1-001`  | Khang      | final_lab | Quỹ câu lạc bộ                         |
| `L1-002`  | My         | lab       | Ngân hàng gửi/rút ETH                  |
| `L1-003`  | Quang      | lab       | Kho nạp và rút token ERC-20            |
| `L1-004`  | My         | final_lab | Ví chung CLB có hạn mức chi theo ngày  |
| `L1-005`  | Thanh      | lab       | Quỹ góp ETH và phân phối phần thưởng   |
| `L1-006`  | Thanh      | final_lab | Quản lý vé tham dự sự kiện             |
| `L1-007`  | Khang      | lab       | Kho ETH do một owner quản lý           |
| `L1-008`  | Khang      | lab       | Quỹ cho vay ETH có thế chấp            |
| `L1-009`  | Quang      | final_lab | Quản lý tiền cọc và lượt thuê thiết bị |
| `L1-010`  | Quang      | new_task  | Bảng nhiệm vụ và thưởng ETH trong game |
| `L2-001`  | Quang      | final_lab | Tiền bảo đảm và lượt đặt phòng họp     |
| `L2-002`  | My         | final_lab | Quỹ bảo trì chung cư có hạn mức chi    |
| `L2-003`  | Thanh      | final_lab | Quản lý chứng nhận đào tạo             |
| `L2-004`  | Khang      | lab       | Tiệm cầm đồ ETH                        |
| `L2-005`  | Quang      | new_task  | Thử thách phòng gym và thưởng ETH      |

## Đổi mã

| Mã cũ | Mã mới | Ngày | Lý do |
| ----- | ------ | ---- | ----- |
| `L2-001` | `L1-009` | 23/12/2026 | `L2-001` cũ (EquipmentRental) là code gốc, chưa biến đổi nên thuộc Mức 1; mã `L2-001` dùng lại cho biến thể RoomBooking |
