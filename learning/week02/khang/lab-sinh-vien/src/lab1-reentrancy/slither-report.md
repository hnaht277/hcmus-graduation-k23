# Lab 1 - Kết quả Slither

## Lệnh chạy

```bash
cd lab-sinh-vien
slither . --filter-paths "lib"
```

## Output liên quan đến lab này

```
Detector: reentrancy-eth
Reentrancy in Bank.withdraw() (src/lab1-reentrancy/Bank.sol#11-19):
	External calls:
	- (ok,None) = msg.sender.call{value: amount}() (src/lab1-reentrancy/Bank.sol#15)
	State variables written after the call(s):
	- balances[msg.sender] = 0 (src/lab1-reentrancy/Bank.sol#18)
	Bank.balances (src/lab1-reentrancy/Bank.sol#5) can be used in cross function reentrancies:
	- Bank.balances (src/lab1-reentrancy/Bank.sol#5)
	- Bank.deposit() (src/lab1-reentrancy/Bank.sol#7-9)
	- Bank.withdraw() (src/lab1-reentrancy/Bank.sol#11-19)
```

## Kết luận

**Slither báo đúng lỗi.** Detector `reentrancy-eth` chỉ thẳng ra hàm `Bank.withdraw()`, đúng dòng 15 (external call) và chỉ ra state `balances[msg.sender]` bị ghi (dòng 18) sau khi đã gọi external call, đúng với nguyên nhân gốc đã phân tích trong `bug-and-explanations.md`.

`BankFixed.sol` không xuất hiện trong danh sách báo lỗi `reentrancy-eth`, vì state đã được cập nhật trước khi gọi external call, đúng như kỳ vọng sau khi sửa.
