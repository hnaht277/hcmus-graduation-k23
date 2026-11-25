Blockchain: một sổ cái kỹ thuật số phân tán (Distributed Ledger), nơi dữ liệu được ghi theo từng block, liên kết bằng mã hóa, và không ai có thể sửa đổi.

Distributed Ledger Technology (DLT): mỗi node trong mạng lưu trữ một bản sao của sổ chung, đảm bảo tính minh bạch và an toàn.

Decentralization (Phi tập trung): Không có một cá nhân hay tổ chức nào kiểm soát toàn bộ hệ thống, mà quyền quản lý được phân chia cho nhiều máy tính trong mạng.

Transparency (Minh bạch): Mọi giao dịch trên blockchain công khai đều có thể được kiểm tra và theo dõi.

Immutability (Bất biến): Dữ liệu sau khi được xác nhận và ghi vào blockchain rất khó bị thay đổi hoặc xóa bỏ.

Trustless (Không cần bên trung gian đáng tin cậy): Người dùng không cần đặt niềm tin vào ngân hàng hay tổ chức trung gian, mà dựa vào thuật toán, mã nguồn và cơ chế đồng thuận.

**Pure function là gì?**
Pure function là một hàm trong lập trình mà đầu ra của nó chỉ phụ thuộc vào đầu vào và không gây ra bất kỳ tác động phụ nào (side effects) lên trạng thái bên ngoài. Điều này có nghĩa là mỗi lần gọi hàm với cùng một đầu vào sẽ luôn trả về cùng một kết quả, và không thay đổi bất kỳ biến hoặc trạng thái nào bên ngoài hàm đó.
Note: cấu trúc là `function x(uint a , uint b) public pure returns (uint) {}`

**View function là gì?**
View function là một loại hàm trong smart contract mà không thay đổi trạng thái của blockchain. Nó chỉ đọc dữ liệu từ blockchain và trả về kết quả mà không tạo ra bất kỳ giao dịch nào. View function thường được sử dụng để truy xuất thông tin mà không tốn gas fee.
Note: cấu trúc là `function x() public view returns (uint) {}`

**Keccak256 là gì?**
Keccak256 là một thuật toán băm (hashing algorithm) được sử dụng trong blockchain, đặc biệt là trong Ethereum. Nó tạo ra một giá trị băm 256-bit từ dữ liệu đầu vào, giúp đảm bảo tính toàn vẹn và bảo mật của dữ liệu. Keccak256 được sử dụng để tạo địa chỉ ví, xác thực giao dịch và nhiều ứng dụng khác trong hệ sinh thái blockchain.
Note: cấu trúc là `keccak256(abi.encodePacked(x))`
