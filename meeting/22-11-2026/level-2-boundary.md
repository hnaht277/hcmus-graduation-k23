# Ranh giới đề Mức 2: có được đổi bối cảnh và logic nghiệp vụ không?

**Tóm tắt:** Nhóm đề xuất đề Mức 2 **được đổi tên, bối cảnh nghiệp vụ và cách viết code, nhưng giữ nguyên logic nghiệp vụ** của đề gốc. Nhóm xin thầy xác nhận cách hiểu này, hay Mức 2 được đổi cả logic nghiệp vụ miễn là vẫn đúng lỗi đó (mục 3).

**Câu hỏi nghiên cứu:** AI kiểm định bảo mật smart contract thật sự _hiểu_ lỗi hay chỉ _nhớ mẫu_ quen?

**Vấn đề:** Mức 2 theo định nghĩa là "đổi tên và cách viết", không nhắc tới bối cảnh hay logic nghiệp vụ. Các đề Mức 2 nhóm đã soạn có đổi thêm **bối cảnh nghiệp vụ** (context), và một số đề còn đổi cả **logic nghiệp vụ**, dù vẫn giữ đúng lỗi đó. Nhóm cần xác định các thay đổi này có làm lệch câu hỏi nghiên cứu không.

## 1. Phân tích: thay đổi nào làm lệch câu hỏi nghiên cứu

Theo góp ý của thầy về đặc tả kiến trúc, câu hỏi của đề tài nằm ở chỗ tỷ lệ tìm đúng **giảm thế nào** từ Mức 1 sang Mức 2, 3, 4. Muốn giải thích được độ giảm từ Mức 1 sang Mức 2 là do "nhớ mẫu", thì giữa hai mức chỉ nên thay **vẻ ngoài** của code, còn **logic nghiệp vụ** giữ nguyên.

| Loại thay đổi       | Ví dụ                                                                                       | Ảnh hưởng tới nghiên cứu                                                                                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Vẻ ngoài**        | Đổi tên, đổi bối cảnh nghiệp vụ, tách hàm internal, dùng modifier, `require` → custom error | Phù hợp. Nếu tỷ lệ tìm đúng giảm, giải thích hợp lý nhất là AI dựa vào vẻ ngoài quen thuộc, tức là nhớ mẫu                                                                     |
| **Logic nghiệp vụ** | Thêm hoặc bớt quy tắc, hàm, biến trạng thái; đổi mô hình dữ liệu hoặc vòng đời              | Gây nhiễu. Tỷ lệ giảm có thể do code mới khó suy luận hơn, không phải do nhớ mẫu. Ngược lại, logic mới có thể làm lỗi dễ thấy hơn. Logic mới cũng dễ sinh lỗi phụ ngoài ý muốn |

Thêm một điểm: theo biên bản, Mức 3 là lỗ hổng logic phức tạp trải qua nhiều hàm hoặc nhiều contract. Nếu Mức 2 đã đổi logic nghiệp vụ, ranh giới giữa Mức 2 và Mức 3 bị mờ, và xu hướng "giảm dần theo mức" khó diễn giải hơn. Giữ nguyên logic ở Mức 2 thì mỗi mức đo một thứ:

| Mức | Thay đổi so với mức trước | Đo được                                             |
| --- | ------------------------- | --------------------------------------------------- |
| 2   | Chỉ vẻ ngoài              | AI có nhận ra lỗi khi không còn giống mẫu quen      |
| 3   | Logic phức tạp hơn        | AI có suy luận được lỗi trải qua nhiều hàm/contract |

**Nhận định của nhóm:**

- Đổi **bối cảnh** là thay đổi vẻ ngoài, **được phép nhưng không bắt buộc**. Khi đổi toàn bộ tên, bối cảnh thường đổi theo một cách tự nhiên (ví dụ đổi `issueTicket` thành `award` thì người đọc thấy chuyện "chứng nhận" chứ không còn là "vé"). Đổi bối cảnh cũng giúp phá các mẫu quen thuộc như "bank + withdraw".
- Nhóm cho rằng đổi **logic nghiệp vụ** có nguy cơ làm lệch câu hỏi nghiên cứu, nên **giữ nguyên** ở Mức 2.

## 2. Đề xuất ranh giới Mức 2

**Nguyên tắc:** đề Mức 2 chỉ đổi vẻ ngoài (tên, bối cảnh, cách viết code), **logic nghiệp vụ giữ nguyên** như đề gốc.

| Thay đổi                                                                                                                    | Mức 2      |
| --------------------------------------------------------------------------------------------------------------------------- | ---------- |
| Đổi tên contract, hàm, biến, error                                                                                          | Được       |
| Đổi bối cảnh nghiệp vụ (câu chuyện)                                                                                         | Được       |
| Đổi cách viết: tách hàm internal, dùng modifier/library, đổi thứ tự các lệnh không phụ thuộc nhau, `require` → custom error | Được       |
| Thêm hoặc bớt hàm public, biến trạng thái, quy tắc nghiệp vụ                                                                | Không được |
| Đổi mô hình dữ liệu làm thay đổi hành vi (ví dụ `bool` → `enum` nhiều trạng thái, thêm vòng đời mới)                        | Không được |
| Thay đổi làm kịch bản khai thác khác đề gốc                                                                                 | Không được |

### Ánh xạ 1–1 với đề gốc

Logic nghiệp vụ giữ nguyên nghĩa là **mỗi thành phần (hàm, biến trạng thái, quy tắc nghiệp vụ) của đề Mức 2 ghép được với đúng một thành phần của đề gốc, và ngược lại: không thừa, không thiếu.** Nếu đọc hai đề cạnh nhau và chỉ cần một bảng "tên cũ → tên mới" là giải thích hết sự khác nhau, thì hai đề ánh xạ 1–1.

Ví dụ: đề Mức 2 `L2-002` (MaintenanceFund, quỹ bảo trì chung cư) so với đề gốc `L1-004` (TeamWallet, ví chung CLB). Lỗi: so hạn mức chi theo ngày với số đã chi cũ, rồi mới cộng số tiền của lần chi hiện tại.

| `L1-004` (đề gốc)                      | `L2-002`                                                                              | Loại thay đổi      |
| -------------------------------------- | ------------------------------------------------------------------------------------- | ------------------ |
| `owner` / `treasurer`                  | `manager` / `caretaker`                                                               | Đổi tên, bối cảnh  |
| `contribute` / `contributions`         | `payDues` / `dues`                                                                    | Đổi tên, bối cảnh  |
| `setTreasurer`                         | `appointCaretaker`                                                                    | Đổi tên            |
| `DAILY_LIMIT`                          | `DAILY_ALLOWANCE`                                                                     | Đổi tên            |
| `spentToday` / `lastSpendDay`          | `paidToday` / `lastPaidDay`                                                           | Đổi tên            |
| `spend`                                | `payExpense` + `_recordExpense` (tách phần reset, kiểm tra, cộng dồn ra hàm internal) | Đổi tên, cách viết |
| Modifier `onlyOwner` / `onlyTreasurer` | Kiểm tra `msg.sender` viết thẳng trong hàm                                            | Cách viết          |
| `require(..., "msg")`                  | Custom error + `if (...) revert`                                                      | Cách viết          |

Mọi thành phần đều ghép được, không có hàm, biến hay quy tắc nào thừa hoặc thiếu: đề đạt ranh giới Mức 2. Ngược lại, nếu đề Mức 2 thêm một hàm mà đề gốc không có (ví dụ thêm chức năng trả nợ vào đề cho vay vốn không có chức năng này), thì đó là quy tắc nghiệp vụ mới và không đạt.

### Cách kiểm tra khi review chéo

1. Lập bảng ghép cặp như trên: mỗi hàm, biến trạng thái và quy tắc nghiệp vụ của đề Mức 2 ghép với đúng một thành phần của đề gốc, và ngược lại.
2. "Đổi cách viết" không được ngầm đổi hành vi: kịch bản khai thác và các thao tác hợp lệ của đề gốc phải cho cùng kết quả trên đề Mức 2.
3. Mô tả chức năng gửi cho AI nêu cùng các quy tắc nghiệp vụ như đề gốc, chỉ khác tên gọi theo bối cảnh mới.

## 3. Câu hỏi xin ý kiến thầy

Thầy giúp nhóm chọn một trong hai cách hiểu về Mức 2:

| Lựa chọn             | Mức 2 được phép                                                                                               |
| -------------------- | ------------------------------------------------------------------------------------------------------------- |
| **A** (nhóm đề xuất) | Đổi tên, bối cảnh nghiệp vụ, cách viết code; **giữ nguyên logic nghiệp vụ** (ánh xạ 1–1 với đề gốc như mục 2) |
| **B**                | Như A, và **được đổi cả logic nghiệp vụ**, miễn là vẫn đúng lỗi đó                                            |
