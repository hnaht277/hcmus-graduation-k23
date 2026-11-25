# Lab 2 - Kết quả Slither

## Lệnh chạy

```bash
cd lab-sinh-vien
slither . --filter-paths "lib"
```

## Output liên quan đến lab này

```
Detector: arbitrary-send-eth
Treasury.withdrawAll(address) (src/lab2-access-control/Treasury.sol#22-25) sends eth to arbitrary user
	Dangerous calls:
	- (ok,None) = to.call{value: address(this).balance}() (src/lab2-access-control/Treasury.sol#23)
```

## Kết luận

**Slither báo đúng lỗi**, tuy tên detector không phải "access-control" mà là `arbitrary-send-eth`. Slither không có detector chuyên kiểm tra modifier `onlyOwner`, nó phát hiện qua dấu hiệu khác: hàm `withdrawAll()` gửi toàn bộ ETH của contract tới một địa chỉ `to` do người gọi tự truyền vào, mà không có điều kiện nào ràng buộc ai được gọi hàm này. Đây chính là hệ quả trực tiếp của việc thiếu `onlyOwner`, nên vẫn coi là Slither đã bắt đúng lỗi.

`TreasuryFixed.sol` không nằm trong danh sách `arbitrary-send-eth` cho hàm `withdrawAll`, vì đã thêm `onlyOwner`, chỉ owner mới gọi được nên không còn bị coi là "gửi ETH tới người dùng bất kỳ".
