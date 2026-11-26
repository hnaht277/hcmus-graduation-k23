**LỘ TRÌNH BỔ SUNG KIẾN THỨC 2 TUẦN**

Blockchain và audit smart contract cơ bản

Đề tài: Nền tảng đánh giá AI kiểm định bảo mật smart contract theo thang độ khó

# **1\. Mục tiêu**

Sau 2 tuần, mỗi sinh viên tự viết được một contract Solidity có lỗi kèm một bài test Foundry chứng minh lỗi đó có thật. Đây cũng là sản phẩm nộp của chặng 1 trong đề cương Nhóm 3\.

Cuối tuần 2, mỗi người làm được 4 việc:

1. Đọc một contract ngắn (khoảng 50 dòng) và chỉ ra dòng có lỗi.

2. Viết test Foundry đóng vai kẻ tấn công, chạy forge test ra kết quả đạt.

3. Nhận ra 5 loại lỗi của đề tài: rút tiền nhiều lần (reentrancy), thiếu kiểm tra quyền, không kiểm tra giá trị trả về, chia trước nhân, sai thứ tự kiểm tra.

4. Chạy Slither trên một contract và đọc được cảnh báo của nó.

Nhóm không cần thành chuyên gia blockchain. Đề tài là đo xem AI có tìm ra lỗi không, nên chỉ cần đủ để tự viết và kiểm chứng được đề.

# **2\. Học gì và bỏ qua gì**

Chỉ học phần phục vụ đề tài. Những phần không liên quan và không cần thiết thì có thể bỏ qua.

| Nội dung | Học tới đâu | Vì sao |
| :---- | :---- | :---- |
| Khái niệm blockchain: địa chỉ, giao dịch, gas, ETH | Hiểu và giải thích được bằng lời | Đọc được code và báo cáo lỗi |
| Contract đưa lên rồi không sửa được | Hiểu | Lý do audit quan trọng |
| Solidity cơ bản: biến, hàm, mapping, require, msg.sender, msg.value, gửi ETH | Viết được contract khoảng 50 dòng | Viết đề mức 1–2 |
| Gọi contract khác, kế thừa, modifier | Đọc hiểu được | Viết đề mức 3 |
| Foundry: forge test, vm.prank, vm.deal, vm.expectRevert | Viết được test tấn công | Trọng tâm: mọi đề đều cần test chứng minh |
| 5 loại lỗi của đề tài | Nhận ra, khai thác và sửa được | Chính là nội dung các đề |
| Slither | Chạy được, đọc được cảnh báo | Mốc so sánh với AI |

**Bỏ qua:** thuật toán đồng thuận và đào coin, NFT, đưa contract lên mạng thật (Sepolia, MetaMask), DeFi nâng cao (vay nhanh, oracle), giao diện web3.

# **3\. Lịch 2 tuần**

Tuần 1 học nền tảng và công cụ, tuần 2 học 5 loại lỗi qua 5 bài lab. Mỗi tuần 5 buổi; nhóm tự xếp buổi vào lịch của mình.

| Buổi | Học gì | Tài liệu | Làm gì |
| :---- | :---- | :---- | :---- |
| 1 | Blockchain là gì: địa chỉ, giao dịch, gas; vì sao contract đưa lên rồi không sửa được; vì sao cần audit | Slide "Tổng quan Blockchain & Smart Contract Audit"; video buổi học 11/03 | Trả lời ngắn 5 câu: địa chỉ là gì, giao dịch là gì, gas để làm gì, vì sao không sửa được contract, audit là gì |
| 2 | Solidity 1: biến, hàm, mapping, require | CryptoZombies bài 1–2 | Hoàn thành 2 bài CryptoZombies |
| 3 | Solidity 2: msg.sender, msg.value, payable, gửi ETH bằng call, modifier | CryptoZombies bài 3; Solidity by Example (Payable, Sending Ether, Function Modifier) | Ghi chú 1 trang các cú pháp vừa học |
| 4 | Viết contract đầu tiên | Remix; bài SimpleBank của khóa trước | Viết SimpleBank (gửi tiền, rút tiền, xem số dư) và chạy thử trên Remix |
| 5 | Foundry: cài đặt, forge init, đọc test mẫu, viết test đầu tiên | Tài liệu Foundry | Viết test cho SimpleBank: gửi 1 ETH rồi rút ra đúng 1 ETH. **Nộp tuần 1** |
| 6 | Lỗi rút tiền nhiều lần (reentrancy); các mức độ nghiêm trọng | Slide "Phân loại bug"; bài VulnerableBank của khóa trước | Lab 1 |
| 7 | Thiếu kiểm tra quyền | Solidity by Example (mục Hacks) | Lab 2 |
| 8 | Không kiểm tra giá trị trả về; chia trước nhân | Solidity by Example (mục Hacks) | Lab 3 và Lab 4 |
| 9 | Sai thứ tự kiểm tra; công cụ Slither | Tài liệu Slither | Lab 5; chạy Slither trên cả 5 lab, ghi lại Slither báo được lab nào |
| 10 | Bài cuối | Bộ lab vừa làm | Mỗi người tự viết 1 contract có lỗi (không chép lab), bản đã sửa và test; trình bày chéo 10 phút. **Nộp tuần 2** |

# **4\. Tài liệu**

Phần lớn tài liệu đã có trong folder đồ án (GVHD gửi) hoặc miễn phí trên mạng. Tài liệu tiếng Anh chỉ cần đọc phần được ghi.

| Tài liệu | Ở đâu | Buổi |
| :---- | :---- | :---- |
| Slide "Tổng quan Blockchain & Smart Contract Audit" (43 trang, khóa trước) | Folder đồ án: Nhom1/DATN K23 N1/slide/week3+4 | 1 |
| Video buổi học ngày 11/03/2026 | Folder đồ án: Nhom1/DATN K23 N1/record | 1 |
| [CryptoZombies](https://cryptozombies.io) bài 1–3 | Web, học trực tiếp trên trình duyệt | 2–3 |
| [Solidity by Example](https://solidity-by-example.org) | Web | 3, 6–9 |
| [Remix](https://remix.ethereum.org) | Web, không cần cài | 4 |
| Bài SimpleBank, VulnerableBank và Attack của khóa trước | Folder đồ án: Nhom2/.../1. Tự học Blockchain và Audit/Quốc Tấn | 4, 6 |
| [Foundry](https://getfoundry.sh) (tài liệu chính thức) | Web | 5–10 |
| Slide "Phân loại bug" (25 trang, khóa trước) | Folder đồ án: Nhom1/DATN K23 N1/slide/week3+4 | 6 |
| Bộ 5 lab của Nhóm 3 |  | 6–9 |
| [Slither](https://github.com/crytic/slither) | Web | 9 |

Làm thêm nếu muốn: [Ethernaut](https://ethernaut.openzeppelin.com) (cần ví MetaMask và ETH thử trên mạng Sepolia) và các khóa Foundry, Security miễn phí của [Cyfrin Updraft](https://updraft.cyfrin.io).

# **5\. Cài đặt công cụ**

Cài một lần ở buổi 5; Remix dùng từ buổi 4 và không cần cài. Máy Windows dùng WSL (Ubuntu), vì công cụ cài Foundry không chạy trong PowerShell hay Command Prompt; sau này chạy Docker cũng cần WSL.

1. **Remix:** mở [remix.ethereum.org](https://remix.ethereum.org) trên trình duyệt.

2. **WSL (chỉ Windows):** mở PowerShell bằng quyền admin, chạy wsl \--install, khởi động lại máy, mở Ubuntu.

3. **Foundry:** trong Ubuntu chạy curl \-L https\://foundry.paradigm.xyz \| bash, mở lại terminal, chạy foundryup. Kiểm tra bằng forge \--version.

4. **Bộ lab:** giải nén lab-sinh-vien.zip, mở terminal trong thư mục đó, chạy forge build rồi forge test. Thấy 5 test đỏ có chữ TODO là đúng.

5. **Slither (buổi 9):** chạy pip install slither-analyzer (cần Python 3.8 trở lên). Trong thư mục lab chạy slither . \--filter-paths "lib\|test" để bỏ qua thư viện và file test.

Bộ lab đã chạy thử đạt với Foundry 1.5.1, Solidity 0.8.24 và Slither 0.11.6.

# **6\. 5 bài lab Foundry**

Mỗi lab là một contract ngắn có đúng một lỗi, ứng với một trong 5 loại lỗi của đề tài. Làm xong, mỗi lab có đủ 4 phần của một đề trong bộ đề Nhóm 3: code có lỗi, bản đã sửa, giải thích và test. Đây chính là đề mức 1\.

| Lab | Loại lỗi | Câu chuyện | Test phải chứng minh |
| :---- | :---- | :---- | :---- |
| 1 | Rút tiền nhiều lần (reentrancy) | Ngân hàng nhỏ: ai gửi bao nhiêu thì rút bấy nhiêu | Kẻ tấn công gửi 1 ETH nhưng lấy về nhiều hơn, bằng tiền của người khác |
| 2 | Thiếu kiểm tra quyền | Kho bạc của một nhóm: chỉ chủ (owner) được rút | Một người lạ rút được hết 10 ETH |
| 3 | Không kiểm tra giá trị trả về | Két giữ token; loại token này khi chuyển thất bại thì trả về false chứ không báo lỗi | Người không có token nào lấy được 100 token của Alice |
| 4 | Chia trước nhân | Quỹ thưởng chia theo tỷ lệ góp vốn | Alice góp 60%, Bob góp 40%, chia 1 ETH thưởng nhưng hai người nhận sai |
| 5 | Sai thứ tự kiểm tra | Cho vay có thế chấp: phải thế chấp ít nhất 150% khoản vay | Kẻ tấn công rút lại toàn bộ thế chấp trong khi vẫn còn nợ |

Mỗi lab làm 4 bước:

1. **Đọc contract**, chỉ ra hàm và dòng có lỗi, viết 2–3 câu giải thích vì sao.

2. **Chứng minh lỗi:** điền phần TODO trong file test, xóa dòng revert("TODO..."), chạy cho tới khi test xanh.

3. **Sửa lỗi:** tạo file ...Fixed.sol cùng thư mục và chỉ sửa đúng chỗ lỗi.

4. **Chứng minh bản sửa an toàn:** viết thêm test tấn công y như bước 2 vào bản đã sửa; tấn công phải thất bại và test vẫn xanh.

Trong file test có sẵn phần chuẩn bị và gợi ý. Bí quá 30 phút thì đọc gợi ý rồi hỏi bạn cùng nhóm. Đáp án do GVHD giữ.

# **7\. Nộp bài và cách kiểm tra**

Mỗi người nộp 2 lần:

**Cuối tuần 1:**

* 5 câu trả lời ngắn của buổi 1

* Ảnh hoàn thành CryptoZombies bài 1–3

* SimpleBank chạy trên Remix và test Foundry của nó chạy đạt

**Cuối tuần 2:**

* 5 lab: mỗi lab có bản sửa, 2 test xanh (tấn công bản lỗi thành công, tấn công bản sửa thất bại) và 2–3 câu giải thích	

* Bảng Slither: mỗi lab ghi Slither báo đúng lỗi, báo lỗi khác hay không báo

* Bài cuối: 1 contract có lỗi do tự viết, bản đã sửa, giải thích và test

Bài đạt khi chỉ đúng hàm và dòng lỗi, giải thích được vì sao, và forge test xanh. Bản sửa có thể khác đáp án, miễn tấn công thất bại.

# **8\. Sau 2 tuần**

Nhóm học tiếp trong lúc làm đề, không dừng lại để học riêng.

| Khi nào | Học thêm | Tài liệu |
| :---- | :---- | :---- |
| Tuần 3–6, lúc viết đề mức 1–2 | Nhiều biến thể của từng loại lỗi | Tài liệu "20 công thức ra đề"  |
| Tuần 9–10, lúc viết đề mức 3 | Kế thừa, modifier, lỗi nằm qua hai hàm hoặc hai contract | Solidity by Example; đề mẫu mức 3 |
| Từ tuần 11, lúc viết đề mức 4 | Đọc một dự án thật nhiều file | Bài audit PuppyRaffle và test của khóa trước (folder Nhom2/.../1. Tự học Blockchain và Audit); khóa Security của Cyfrin Updraft |

