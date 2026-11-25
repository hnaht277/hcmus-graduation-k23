Nguyễn Thị Trà My_23127428

# GIẢI THÍCH LỖI

## Lab 1: Lỗi rút tiền nhiều lần (Reentrancy)

- **Vị trí lỗi:** hàm `withdraw()`, dòng 15 (`msg.sender.call{value: amount}("")`) và dòng 18 (`balances[msg.sender] = 0`).

- **Giải thích:**
  - Hàm `withdraw()` gửi ETH cho người gọi bằng `call` trước khi đặt số dư về 0.
  - Nếu người gọi là một contract, hàm `receive()` của nó sẽ tự động chạy khi nhận ETH và gọi lại `withdraw()` trong khi số dư vẫn chưa bị trừ ---> bank tiếp tục gửi tiền ---> lặp lại cho đến khi rút sạch toàn bộ tiền trong bank (bao gồm cả tiền của người dùng khác).

- **Mức độ:** High, vì kẻ tấn công lấy được toàn bộ ETH trong contract.

- **Cách sửa:** đặt `balances[msg.sender] = 0` trước lệnh `call` (theo thứ tự Checks-Effects-Interactions).

## Lab 2: Thiếu kiểm tra quyền (access control)

- **Vị trí lỗi:** hàm `withdrawAll` dòng 22

- **Giải thích:**
  - Hàm `withdrawAll` là `external` nên ai cũng gọi được từ bên ngoài, nhưng hàm không có modifier `onlyOwner` để kiểm tra người gọi có phải owner không.
  - Attacker gọi `withdrawAll(địa chỉ của mình)` và nhận toàn bộ ETH trong kho bạc.

- **Mức độ:** High, vì kẻ tấn công lấy được toàn bộ ETH trong contract.

- **Cách sửa:** sử dụng modifier `onlyOwner` trong hàm `withdrawAll`. (Thêm ``onlyOwner` sau `external`)

## Lab 3: Không kiểm tra giá trị trả về (unchecked return)

- **Vị trí lỗi:** `TokenVault.sol` dòng 18, gọi `transferFrom()` nhưng không kiểm tra giá trị `bool` trả về. `SilentToken.transferFrom()` (dòng 27) khi không đủ số dư chỉ `return false`, mà **không revert**.

- **Giải thích:**
  - Khi `transferFrom()` thất bại, giao dịch vẫn chạy tiếp và dòng 19 vẫn cộng `deposits[msg.sender] += amount` -> ghi nhận số dư ảo dù không có token nào được chuyển vào.
  - Attacker (không có token nào) gọi `deposit(100)` để có số dư ảo, rồi gọi `withdraw(100)` -> rút token thật của Alice đang nằm trong vault.

- **Mức độ:** High, vì kẻ tấn công không cần vốn mà vẫn lấy được toàn bộ token của người dùng khác trong vault.

- **Cách sửa:** bọc lời gọi trong `require` để revert khi chuyển thất bại: `require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");` -> không còn ghi số dư ảo. Thực tế nên dùng `SafeERC20.safeTransferFrom` của OpenZeppelin (xử lý được cả token trả `false` lẫn token không trả về gì như USDT).

## Lab 4: chia trước nhân (divide before multiply)

- **Vị trí lỗi:** `RewardPool.sol` dòng 26, `rewards[user] += stakes[user] / totalStaked * msg.value;` chia trước nhân

- **Giải thích:**
  - Solidity không có số thập phân, phép chia số nguyên luôn làm tròn xuống (bỏ phần lẻ). Chia trước thì phần lẻ mất, nhân sau không lấy lại được.
  - Trong test, totalStaked = 6 + 4 = 10 ether, chia thưởng 1 ether:
    - alice: `6 ether / 10 ether = 0` -> `0 * 1 ether = 0`
    - bob: `4 ether / 10 ether = 0` -> `0 * 1 ether = 0`
  - => không ai nhận được reward (chỉ người nắm 100% stake mới nhận được), và 1 ether tiền thưởng bị kẹt lại trong contract.

- **Mức độ:** Medium, vì attacker không lấy được tiền nhưng người dùng mất phần thưởng và tiền thưởng bị khoá trong contract.

- **Cách sửa:** cho nhân trước, để phép chia cuối cùng. Sửa dòng 26 thành `rewards[user] += stakes[user] * msg.value / totalStaked ;`

## Lab 5: Sai thứ tự kiểm tra

- **Vị trí lỗi:** `MiniLending.sol` hàm `withdrawCollateral`, dòng 25 và 26 bị sai thứ tự: kiểm tra sức khoẻ khoản vay trước rồi mới trừ thế chấp.

```
require(_isHealthy(msg.sender), "Position not healthy");
collateral[msg.sender] -= amount;
```

- **Giải thích:**
  - `_isHealthy` được gọi khi thế chấp **chưa bị trừ**, nên nó kiểm tra trạng thái cũ (trước khi rút) chứ không phải trạng thái mới (sau khi rút) -> lần rút nào cũng qua được kiểm tra.
  - Attacker thế chấp 15 ether, vay 10 ether (vừa đủ 150%), rồi gọi `withdrawCollateral(15 ether)`: dòng 25 vẫn thấy thế chấp 15 ether nên cho qua -> attacker rút lại toàn bộ thế chấp mà vẫn còn nợ 10 ether, quỹ mất 10 ether (phần cho vay).

- **Mức độ:** High, vì kẻ tấn công lấy được tiền của quỹ (vay mà không cần thế chấp) và có thể lặp lại cho đến khi rút cạn quỹ.

- **Cách sửa:** đổi thứ tự của 2 dòng đó lại, sửa thành

```
collateral[msg.sender] -= amount;
require(_isHealthy(msg.sender), "Position not healthy");
```
