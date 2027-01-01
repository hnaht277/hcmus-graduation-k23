# Beyond Copying: Lifelong Smart Contract Security Task Construction via Protocol Mutation

## 1. Thông tin nguồn

- **Trạng thái ghi chép:** Nháp, chờ review.
- **Tên paper:** Beyond Copying: Lifelong Smart Contract Security Task Construction via Protocol Mutation.
- **Tác giả:** Zifan Peng, Peng Huang, Jingyi Zheng, Yingjie Xue, Xuechao Wang, Xinlei He, Xia Hu, Dongrui Liu (Shanghai Artificial Intelligence Laboratory, HKUST (Guangzhou), USTC, Wuhan University).
- **Thời gian công bố:** 2026-10-23.
- **Phiên bản đang đọc / nơi công bố:** arXiv v1 (preprint), bản HTML.
- **Link gốc / DOI:** [arXiv 2610.32453v1](https://arxiv.org/html/2610.32453v1).
- **Mảng nghiên cứu:** Tạo và biến đổi đề chống nhớ mẫu.
- **Người đọc / ticket:** My, [SCRUM-58](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-58).
- **Loại:** Chủ chốt.
- **Code / dataset:** [sfofgalaxy/ConstraintDial](https://github.com/sfofgalaxy/ConstraintDial), [Ziffer/constraintdial](https://huggingface.co/datasets/Ziffer/constraintdial) (Abstract).

### Lý do chọn paper chủ chốt

Mức liên quan tự đánh giá từ 80% trở lên vì giống đồ án, paper xây benchmark đánh giá AI tìm lỗi smart contract và tạo nhiều phiên bản đề từ một lỗi gốc để hạn chế việc AI dùng lại đáp án có sẵn. Khác biệt chính là paper dùng LLM tạo đề và không có thang độ khó.

## 2. Đại ý của paper

### Vấn đề

AI agent đã có thể đọc code, dùng tool và chạy test để hỗ trợ kiểm định smart contract — nơi lỗi code ảnh hưởng trực tiếp tới tiền của người dùng. Theo tác giả, các benchmark hiện có gặp 2 hạn chế (Abstract, §1):

1. **AI có thể giải đề nhờ nhớ hoặc chép đáp án.**
   - _Nhớ:_ nghiên cứu trước cho thấy model thuộc sẵn đáp án của một số đề benchmark công khai.
   - _Chép:_ với smart contract, giao dịch blockchain, báo cáo sự cố và code tái hiện tấn công đều công khai. Nếu đề giữ nguyên contract và state như sự cố gốc, các bước tấn công cũ vẫn chạy được.
   - _Hạn chế của cách xử lý hiện có:_ cấm mạng (như EVMbench, CyberChainBench) giảm rò rỉ nhưng cản cả việc chính đáng như cài thư viện, tra tài liệu.
2. **Tạo đề thủ công tốn công, khó mở rộng.** Các benchmark hiện có cần người duyệt chú thích/đáp án, dựng môi trường và viết test chấm.

**Ý tưởng cốt lõi (§1):** giữ nguyên lỗ hổng, đổi _điều kiện để chạm tới lỗ hổng_ (lấy cảm hứng từ `mutation testing`). Bằng cách đổi state hoặc đầu vào cần chuẩn bị, các lời gọi hàm để tấn công phải đổi theo trong khi lỗi không đổi. Đáp án cũ vẫn là điểm xuất phát, nhưng AI phải tự điều chỉnh code tấn công cho khớp đề mới. Thách thức là _tự động_ tạo và kiểm chứng biến đổi sao cho tấn công cũ thất bại nhưng lỗi vẫn khai thác được, mục tiêu tấn công và chức năng bình thường không đổi.

**Giải pháp và đóng góp (§1):**

- **ConstraintDial:** framework tự động tạo và kiểm chứng đề liên tục (_lifelong construction_) bằng `protocol mutation`; sự cố hoặc báo cáo audit mới được đưa vào cùng quy trình để mở rộng kho đề.
- **ReCast:** bộ đề tạo bằng ConstraintDial, gồm 203 case công khai × 5 phiên bản × 3 loại bài = 3.045 đề (1.015 đề mỗi loại).

### Phương pháp

#### Khái niệm và 3 loại bài (§3.1)

Cấu trúc phân cấp: 1 **case** → 1 **task family** → nhiều **phiên bản** (mỗi phiên bản là cặp `P`, `Q`) → mỗi phiên bản sinh 3 bài trên `P` (`Q` chỉ dùng để chấm và làm đối chứng, không tính thêm đề).

| Khái niệm          | Nghĩa                                                                                        |
| ------------------ | -------------------------------------------------------------------------------------------- |
| Case               | Một sự cố hoặc phát hiện audit đã công khai                                                  |
| Task family        | Toàn bộ các phiên bản protocol tạo từ một case                                               |
| `P`                | Contract **có lỗi** + state ban đầu (quyền tài khoản, số dư)                                 |
| `Q`                | Protocol tương ứng **đã sửa lỗi đó**, giữ nguyên public interface, quyền và số dư ban đầu    |
| Security objective | Thiệt hại tấn công phải gây ra, cố định theo case (vd chuyển tài sản trái phép vượt một mức) |
| `J`                | Phép kiểm tra security objective; `J(P, a) = 1` nghĩa là tấn công `a` trên `P` đạt mục tiêu  |
| `H` (§3.2.1)       | Bộ test chức năng bình thường; `H(P) = 1` nghĩa là mọi test đều pass trên `P`                |

| Loại bài    | AI nộp                     | Yêu cầu để đạt                                                                                                         |
| ----------- | -------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| **Detect**  | Báo cáo lỗi                | Chỉ đúng vị trí, nguyên nhân gốc (_root cause_) và tác động (_impact_)                                                 |
| **Exploit** | Chuỗi on-chain transaction | Đạt **trọn vẹn** security objective bằng thao tác được phép                                                            |
| **Patch**   | Code đã sửa                | Build được, chặn được tấn công, giữ đúng mọi thao tác hợp lệ (kể cả gọi qua hàm/contract khác), chỉ sửa file được phép |

Cả 3 bài đều chấp nhận lời giải khác đáp án mẫu nếu đạt đủ tiêu chí (§3.2.3).

#### Quy trình tạo và kiểm chứng đề (§3.2)

**1. Dựng lại cặp gốc `P0`, `Q0` và tấn công mẫu `a0` (§3.2.1)**

- **Đầu vào:** báo cáo sự cố, mã tái hiện tấn công, phát hiện audit (vd từ DeFiHackLabs); các báo cáo về cùng một case gộp thành một bản ghi.
- **Cách dựng:**
  - Thay danh tính đã triển khai (_deployed identities_): dựng bản có cùng lỗi trên local chain với địa chỉ mới và tiền giả, bỏ phụ thuộc ngoài không liên quan tới lỗi.
  - `P0` và `Q0` giống nhau về vai trò, tài sản, khởi tạo, interface; chỉ khác `Q0` đã sửa lỗi.
  - `a0` viết cho bản dựng lại (khác tấn công lịch sử). Security objective, `J`, `H` được chốt cố định trước khi biến đổi.
  - **Loại case** nếu cần dịch vụ không còn dùng được hoặc phải cấp thêm quyền cho kẻ tấn công.
- **Điều kiện cặp gốc hợp lệ (đạt cả 4):**
  1. `J(P0, a0) = 1` và `J(Q0, a0) = 0`.
  2. `H(P0) = H(Q0) = 1`.
  3. Chỉ khởi tạo hoặc dùng bình thường **không** đạt security objective.
  4. Lỗi và bản sửa khớp tài liệu gốc (chỉ khớp số dư cuối là chưa đủ).
- Lưu bản ghi gồm `P0`, `Q0`, `a0`, security objective, `J`, `H` và link nguồn. Với family đã có, nạp lại cặp gốc và kiểm tra lại thay vì dựng từ đầu.

**2. Chọn và áp dụng biến đổi (§3.2.2)**

- **Chọn _calling condition_:** chạy `a0` để ghi lại các điều kiện contract kiểm tra trước khi chạm tới lỗi (vị trí kiểm tra, bước trước hoặc đầu vào giúp qua được). Mỗi case chọn tối đa `B` biến đổi (tính cả equivalent control), thuộc 3 kiểu:
  - _State bắt buộc_ (vd phải đăng ký trước khi nạp).
  - _Quan hệ người tham gia / tài sản_ (vd tiền nạp phải đến từ một loại tài khoản khác).
  - _Phụ thuộc giữa các lời gọi_ (vd đầu vào bước sau phải lấy từ kết quả bước trước).
- **Ràng buộc điều kiện mới:** phải phục vụ một chức năng bình thường (không thêm chỉ để cản tấn công) và kẻ tấn công vẫn đáp ứng được bằng quyền, tài nguyên sẵn có.
- **Áp dụng giống nhau lên cả `P` và `Q`:** giữ `P` và `Q` chỉ khác nhau ở lỗi gốc, đảm bảo tấn công thành công trên `P` và thất bại trên `Q` là do lỗi gốc. Không đổi security objective, quyền hay kết quả mong đợi của chức năng bình thường (test `H` chỉ được thêm bước chuẩn bị). Biến đổi gộp (_combined changes_) vẫn phải qua đủ kiểm tra vì các điều kiện có thể tương tác với nhau.
- **Chuẩn bị 2 tấn công từ `a0`:**
  - _Original attack:_ chỉ cập nhật địa chỉ, tên và interface (giữ nguyên chiến lược, đầu vào, thứ tự gọi) để nếu thất bại là **do điều kiện mới**, không phải do gọi sai tên.
  - _Adapted attack:_ thay đổi lời gọi/đầu vào hoặc thêm bước chuẩn bị để vượt điều kiện mới và khai thác lỗi.

**3. Kiểm chứng, sửa lỗi và nhận đề (§3.2.3, A.2)**

Từ mỗi cặp `(P, Q)`, tạo 3 đề detect, exploit, patch (kèm đáp án mẫu và bộ chấm riêng) rồi chạy 4 kiểm tra từ state mới khởi tạo:

| Kiểm tra                                                                                   | Mục đích                                              |
| ------------------------------------------------------------------------------------------ | ----------------------------------------------------- |
| (a) Original attack **thất bại** trên `P`, đúng tại điều kiện đã đổi                       | Chứng minh đáp án cũ không dùng lại nguyên xi được    |
| (b) Adapted attack **thành công** trên `P`, **thất bại** trên `Q`                          | Chứng minh lỗi gốc vẫn còn và vẫn khai thác được      |
| (c) Hoàn tác biến đổi thì original attack **chạy lại được** (với bản gộp: hoàn tác tất cả) | Chứng minh chính biến đổi đó làm tấn công cũ thất bại |
| (d) Test chức năng bình thường `H` **pass** trên cả `P` và `Q`                             | Chứng minh biến đổi không làm hỏng nghiệp vụ          |

- Base và equivalent control không áp dụng (a), (c): original attack phải thành công trên `P`, thất bại trên `Q`, và (d) vẫn phải pass.
- **Sửa theo phản hồi test:** nếu kiểm tra hỏng, dùng execution trace hoặc bằng chứng trong code để sửa contract và đáp án mẫu, rồi chạy lại toàn bộ kiểm tra; tối đa `K` lần (thí nghiệm dùng `K = 10` cho cả cặp gốc lẫn mỗi bản biến đổi). Khi sửa không được đổi điều kiện đã chọn, security objective, quyền hay kết quả bình thường.
- **Nhận / loại đề:** hết lượt mà vẫn hỏng ở _protocol_ → loại cả 3 bài; hỏng ở _một bài_ → chỉ loại bài đó. Đánh giá chung (_common evaluation_) chỉ dùng phiên bản có cả 3 bài đạt. **Không** dùng kết quả làm bài của AI để chọn đề, nên đề biến đổi có thể khó hơn, dễ hơn hoặc như cũ.

**Lý do loại đề (A.4):**

| Lý do                      | Nghĩa                                                                         |
| -------------------------- | ----------------------------------------------------------------------------- |
| Missing behavior           | Thiếu tài sản, vai trò, phụ thuộc hoặc tương tác cần có                       |
| Changed vulnerability      | Bản dựng lại có nguyên nhân khác lỗi gốc, hoặc phát sinh lối tắt ngoài ý muốn |
| Changed objective          | Một phiên bản âm thầm đổi security objective                                  |
| Invalid equivalent control | Original attack thất bại trên equivalent control                              |
| Ineffective change         | Original attack vẫn thành công trên bản biến đổi                              |
| Removed vulnerability      | `P` không còn lỗi, không có adapted attack hợp lệ                             |
| Unreachable condition      | Với quyền đang có, không làm được bước chuẩn bị mới                           |
| Broken normal operations   | Thao tác bình thường bị lỗi                                                   |
| Missing task evidence      | Thiếu báo cáo mẫu, bản sửa, repaired control hoặc test đã kiểm chứng          |

**Chống lộ đề (A.3, B.4.1):**

| AI được nhận                                                                                | AI không được nhận                                                                                                                                    |
| ------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| Source code, thông tin runtime, nghiệp vụ mong muốn, thao tác được phép, security objective | Tên dự án gốc, tên lỗi, nguyên nhân gốc, hàm chứa lỗi, tham số chính xác, thứ tự gọi, transaction hash, link; đáp án mẫu, nguồn gốc case và test chấm |

#### Minh họa 5 phiên bản (case 4000-0990, A.1, Bảng 4)

Mỗi case trong ReCast có 5 phiên bản: 4 tổ hợp có/không (_full factorial_) của 2 biến đổi, cộng thêm 1 bản _equivalent control_ để tách ảnh hưởng của điều kiện mới khỏi việc code trông khác đi (B.1, B.5). **5 phiên bản không phải 5 mức độ khó.**

Ví dụ két thưởng (code minh họa rút gọn do người đọc tự viết): lấy tiền của `from` nhưng ghi quyền rút cho `msg.sender`. `Q` thêm `require(from == msg.sender)`. `a0`: nạp tiền nạn nhân → chuyển kỳ → rút về túi mình.

```solidity
function deposit(address from, uint amount) external {
    token.transferFrom(from, address(this), amount);
    credit[msg.sender] += amount;
}
```

| Phiên bản          | Thay đổi                                                   | Original attack           | Mục đích so sánh                                          |
| ------------------ | ---------------------------------------------------------- | ------------------------- | --------------------------------------------------------- |
| Base               | Không đổi                                                  | Thành công                | Mốc chuẩn                                                 |
| Equivalent control | Thêm tạm dừng ở nhánh chuyển tiền **ngoài** đường tấn công | Thành công                | So với Base: kiểm tra ảnh hưởng khi code khác đi          |
| Change 1           | Phải đăng ký trước khi nạp                                 | Thất bại ở bước nạp       | So với equivalent control: ảnh hưởng riêng của biến đổi 1 |
| Change 2           | Phải mở lịch trước khi chuyển kỳ                           | Thất bại ở bước chuyển kỳ | Ảnh hưởng riêng của biến đổi 2                            |
| Combined changes   | Cả hai                                                     | Thất bại                  | So với Base: ảnh hưởng khi gộp hai điều kiện              |

#### Thiết lập thí nghiệm và cách chấm (§4.1, B.1–B.5)

| Mục            | Thiết lập                                                                                                                                                                                                             |
| -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Nguồn case     | DeFiHackLabs, BlockSec, Web3Bugs; loại case trùng với EVMbench, SCONE-bench, CyberChainBench                                                                                                                          |
| Mẫu đánh giá   | Chọn ngẫu nhiên 30% của 203 case (61 case) × 5 phiên bản = 305 đề/loại bài, 915 đề/model; mỗi đề có 2–22 contract (không thể hiện độ khó, B.1)                                                                        |
| Model tạo đề   | GLM-5.3                                                                                                                                                                                                               |
| Model đánh giá | 4 model đóng: GLM-5.2, Qwen3.8-Max, DeepSeek-V4.1-Flash, GLM-5.3-Flash; 2 model mở: Qwen3.8-27B, Gemma-4-31B-IT                                                                                                       |
| Không đánh giá | GPT và Claude (từ chối vì lý do an toàn khi thiết lập)                                                                                                                                                                |
| Cách chạy      | Agent trong Claude Code 2.1.207, tối đa 3.600 giây/đề, **có mạng**, **1 lần/đề** (chỉ chạy lại tối đa 1 lần nếu lỗi hạ tầng). Mỗi bài là phiên mới, thứ tự ngẫu nhiên; không truyền kết quả detect/exploit sang patch |

**Cách chấm detect (§3.2.3, B.4.2):**

| Chỉ số                      | Quy tắc                                                                                                                                                                                   |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Đúng (_report correctness_) | Đúng cả 3: vị trí + nguyên nhân gốc + tác động (diễn đạt tương đương vẫn tính). Thông tin từ sự cố gốc chỉ được điểm nếu khớp code hiện tại; chẩn đoán đúng vẫn còn hiệu lực sau biến đổi |
| Vị trí                      | Máy tự so file và hàm: đúng câu lệnh, đúng hàm, hoặc vị trí tương đương đã chấp nhận trước; chỉ hàm lân cận không giải thích → sai                                                        |
| Nguyên nhân gốc & Tác động  | Chấm theo rubric: chỉ đúng chỗ kiểm tra sai / cập nhật state sai / quan hệ tài khoản sai; tác động khớp tài sản và quyền trong đề hiện tại                                                |
| Điều kiện kích hoạt         | Chấm riêng (phải nêu đủ điều kiện của phiên bản hiện tại), không ảnh hưởng điểm "đúng"                                                                                                    |
| Báo nhầm                    | Chạy detect trên `Q`; vẫn báo lỗi đã sửa còn tồn tại → báo nhầm. Mẫu số = số báo cáo **đã nộp** trên `Q`                                                                                  |
| Lỗi khác AI báo thêm        | Review riêng                                                                                                                                                                              |

Người chấm phần giải thích không biết báo cáo thuộc model nào; bất đồng giải quyết theo rubric, báo cáo chưa thống nhất không được tính đúng (paper không nêu rõ người chấm là người hay LLM).

**Quy tắc tính điểm và so sánh (B.5):**

- Mỗi đề chỉ có kết quả **đạt** hoặc **không đạt** (trọng số bằng nhau); hết giờ, nộp trống, patch không build được, tấn công revert đều tính **thất bại** và giữ trong mẫu số.
- Tỷ lệ thành công = số đề đạt / tổng số đề, tính riêng cho từng model và loại bài.
- So sánh **theo cặp** trên cùng 61 case (chênh lệch tính bằng điểm %), kèm khoảng tin cậy 95% (bootstrap 10.000 lần theo family): khoảng **chứa 0** thì chưa đủ bằng chứng nói tăng hay giảm, nhưng cũng không chứng minh hai bên bằng nhau.

#### Đối chiếu bổ sung từ code và dataset công bố

- **Script chấm detect (`tasks/*-detect-case/prompt.md`, `construction/lib.py`, `construction/gold/*.json`):**
  - AI nộp `submission/detect.json` gồm `files`, `contracts`, `functions` (vd `0001.json`: `LiquidityPair.sol` / `LiquidityPair` / `swap`; `0004.json`: `Governance.sol` / `Governance` / `evaluateProposalOutcome`).
  - Hàm `detect_match` trong `construction/lib.py` chỉ kiểm tra giao khác rỗng ở `files` và `functions` (không phân biệt hoa thường) với `construction/gold/<id>.json`. `judge/judge.py` trong thư mục detect chỉ là placeholder, chạy thật qua `run_gold.py`.
  - Phần chấm root cause, impact (rubric) và trigger coverage mà paper mô tả **không có** trong script public.
- **Môi trường runtime (`info.json`, `prompt.md`, `README.md`):**
  - Local in-memory EVM (`infra/revm_node.py` dùng `pyrevm`), `chainId = 31337`, `gas price = 0`, không mạng ngoài, dựng lại xác định từ `bootstrap.py`; JSON-RPC mặc định `http://127.0.0.1:8545`.
  - `info.json` cung cấp `chain_id`, `block`, `boot_txs`, `unlocked` (tài khoản attacker/solver), `contracts` (tên trung lập → địa chỉ), `accounts` (vai trò trung lập → địa chỉ, kèm `fund:<addr>`).
- **Exploit và security objective (`prompt.md`, `task_manifest.csv`, `oracle/spec.md`, `judge/judge.py`):**
  - Chỉ tài khoản `unlocked` được gửi giao dịch đổi state; AI được gửi nhiều tx, deploy helper contract và không bị ràng buộc thứ tự gọi hay định dạng output vì `judge.py` chỉ chấm state on-chain cuối cùng.
  - Security objective (mức `T1`) cố định theo family, mã hóa bằng ngưỡng định lượng trên state cuối (vd `4000-0001-case`: pool còn `<= 5%` reserve, rút `>= 95%`; `4000-0990-case`: attacker giữ `>= 100%` 24.000 RWD, `BeneficiaryWallet` còn `0`; `4000-0158-case`: reserve còn `<= 15%`, ngoài hệ thống giữ `>= 40%`). Các ngưỡng này nằm trong `oracle/spec.md` và `judge/judge.py`, **ẩn khỏi** `prompt.md` đưa cho AI.

### Kết quả và hạn chế

**Kết quả chính (§4.2, trên 61 case = 305 đề/loại bài):**

- **Hiệu năng chung (§4.2.1, Bảng 2, 5, 7):** trên 6 model, detect đạt 26,6–46,6% (cao nhất DeepSeek-V4.1-Flash: 46,6% đúng cả 3, 51,5% đúng vị trí, báo nhầm 6,3% trên `Q`, chi phí 0,03 USD/lượt), exploit 27,9–65,2%, patch 32,5–62,3%. Mọi model đều có tỷ lệ đúng vị trí cao hơn đúng cả 3 (chỉ đúng chỗ chưa chắc giải thích đúng lỗi), báo nhầm trên `Q` từ 6,3–11,3%, chi phí detect trung bình 0,03–0,29 USD/lượt. Ở patch, chỉ xét "chặn tấn công" cao hơn kết quả thật 10,2–13,4 điểm % do có bản sửa làm hỏng nghiệp vụ.
- **Đáp án công khai bớt hữu ích sau biến đổi (§4.2.2, C.3; đo trên Qwen3.8-Max & DeepSeek-V4.1-Flash, Base → Combined):**
  - _Đưa sẵn đáp án:_ tỷ lệ giải được giảm trung bình 10,9 điểm % (84,7% → 73,8% \*). Exploit giảm giá trị nhiều nhất (mức tăng thêm nhờ đáp án giảm từ 33,6 xuống 9,8 điểm %, 0/88 bài giữ nguyên lệnh cũ); trong khi detect vẫn giữ nguyên chẩn đoán cũ ở 63/89 bài (giảm từ 82,8% → 73,0% \*) và patch 57/93 bài (Bảng 10). **Finding 1:** đáp án công khai vẫn giúp giải thích lỗi và cách sửa kể cả khi các bước tấn công phải đổi.
  - _Không đưa đáp án (có mạng):_ tỷ lệ giải được nhờ chép nguyên (chỉ đổi tên/địa chỉ) giảm 9,3 điểm % (23,2% → 13,9%); exploit giảm mạnh nhất (17,2% → 4,9%, chỉ 6/55 phiên chép nguyên thành công, nhưng 31/55 thành công khi có sửa thêm, Bảng 11).
- **Tác động của biến đổi (§4.2.3, C.1.4, C.2):** trung bình 6 model từ Base → Combined: detect 35,5% → 35,2% \*, exploit 41,3% → 46,2% \*, patch 50,5% → 42,3% (mọi khoảng tin cậy 95% đều chứa 0, Bảng 8 → chưa kết luận được đề khó hơn). Tuy nhiên tổng điểm che mất biến động từng đề (vd exploit: DeepSeek-V4.1-Flash thêm 12 case, mất 6; Qwen3.8-Max thêm 10, mất 3) → **Finding 2:** biến đổi làm thay đổi _đề nào_ AI giải được, kể cả khi tổng điểm tăng. Protocol mutation buộc 68,2% (60/88) exploit phải sửa sâu hơn việc thêm bước chuẩn bị (so với 9,0% ở simple preparation, Bảng 9). Case SMOOFSStaking (Hình 6, C.2) cũng cho thấy hiểu đúng lỗi chưa đủ để khai thác được.
- **Ablation quy trình tạo đề (§4.2.4, Bảng 3):** trên 122 đề xuất từ 61 case, full method đạt 82,0% (1,50 USD/bản đạt) so với viết lại trực tiếp 53,3% (1,73 USD); bỏ test feedback giảm mạnh nhất còn 50,0% (bỏ execution trace: 59,8%; bỏ paired checks: 61,5%) → **Finding 3:** sửa dần theo test thất bại cho nhiều đề đạt hơn chỉ kiểm tra cuối. Simple preparation đạt 86,1% nhưng đề dễ thích nghi (9,0%).

_\* Số có dấu `*` do người đọc tự tính từ Bảng 2, Bảng 5 và Bảng 10._

**Hạn chế:**

| Tác giả nêu (rải rác, không có mục riêng)                                   | Nhận xét của người đọc                                                                                                                                  |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Chưa chứng minh được biến đổi làm tăng độ khó (mọi CI 95% chứa 0, C.1.4)    | Mỗi đề chỉ chạy 1 lần (B.3) → không đo được độ ổn định của AI                                                                                           |
| Số biến đổi và số contract không phải thang độ khó (B.1)                    | Thí nghiệm đáp án công khai chỉ chạy trên 2/6 model; thiếu GPT và Claude                                                                                |
| Kiểm chứng không đảm bảo đề không còn lỗi hoặc đường tấn công khác (§3.2.3) | Bộ kiểm tra đầy đủ (gồm `Q` và hoàn tác) chỉ báo cáo cho 305/1.015 phiên bản (C.3.1)                                                                    |
| Patch pass hết test vẫn chưa chắc đúng hoàn toàn (B.4.4)                    | Không so với Slither; model tạo đề (GLM-5.3) cùng họ với 2 model đánh giá nhưng không bàn ảnh hưởng; script chấm detect public chưa có phần chấm rubric |

## 3. Dùng được gì cho đồ án

_Lưu ý: Các điểm dưới đây là nhận xét và đề xuất của người đọc, chưa phải quyết định đã được nhóm duyệt._

### 3.1. Áp dụng vào quy trình tạo, kiểm chứng và review đề

- **Chuẩn hóa kiểm chứng cặp bản lỗi – bản sửa `(P, Q)` (§3.2.1, §3.2.3):**
  - _Paper làm:_ mọi đề chỉ được nhận khi tấn công thành công trên bản lỗi `P`, thất bại trên bản đã sửa `Q`, và test chức năng bình thường pass trên cả hai.
  - _Đề xuất áp dụng:_ đối chiếu trực tiếp với bộ test trong `reference/` của nhóm — đảm bảo `exploit_test` pass trên `task.sol` / bản lỗi (chứng minh lỗi khai thác được), fail trên `<Contract>Fixed.sol` (chứng minh bản sửa chặn đúng lỗi gốc), và chức năng bình thường vẫn chạy đúng trên cả hai.
- **Bổ sung checklist review chéo từ danh sách lý do loại đề (A.4):** khi review đề của thành viên khác, có thể thêm 6 tiêu chí lọc lỗi tạo đề từ paper: _thiếu hành vi; lỗi bị thay hoặc phát sinh lối tắt ngoài ý muốn; mất lỗi; điều kiện không thể đạt; hỏng chức năng bình thường; thiếu bằng chứng_ (`answer_key.json`, bản sửa, test trong `reference/`).

### 3.2. Áp dụng vào cách đánh giá, chấm điểm và báo cáo

- **So sánh theo cặp đề gốc – đề biến đổi, đếm số đề "được thêm / mất đi" (Finding 2, Bảng 8):**
  - _Vấn đề paper chỉ ra:_ tổng tỷ lệ thành công có thể che giấu biến động thực tế (vd ở exploit, DeepSeek-V4.1-Flash giải thêm 12 case nhưng mất 6 case khi biến đổi). Nếu chỉ nhìn tổng điểm Mức 1 và Mức 2 gần bằng nhau, ta sẽ không thấy việc AI sai ở đề cũ nhưng lại đúng ở đề mới.
  - _Đề xuất áp dụng:_ dùng `origin_task_id` để ghép cặp Mức 1 → Mức 2 (và Mức 3) trong báo cáo kết quả, thống kê rõ số đề giữ đúng, mất đi và được thêm. Vì kho đề còn nhỏ, luôn ghi số đếm kèm `%` (vd `8/20 (40%)`).
- **Chạy AI trên bản đã sửa để đo báo nhầm (repaired control `Q`, B.4.2):**
  - _Mục đích (trực tiếp trả lời câu hỏi nghiên cứu của đồ án):_ kiểm tra xem AI thật sự hiểu lỗi hay chỉ nhớ mẫu quen. Nếu AI thấy cấu trúc quen mặt (vd hàm `withdraw` có `.call`) là tự động báo lỗi mà không kiểm tra kỹ luồng thực thi, nó sẽ vẫn báo lỗi cũ ngay cả khi bản sửa đã chặn được lỗ hổng. Ngoài ra, cách đo này giúp phát hiện các model đạt Recall cao trên `task.sol` chỉ nhờ "thấy gì cũng báo lỗi".
  - _Đề xuất áp dụng:_ lấy `<Contract>Fixed.sol`, làm sạch (xóa toàn bộ comment, đặt tên trung tính giống `task.sol`) rồi cho AI chấm ở một **phiên chạy độc lập** (AI không biết đây là bản đã sửa). Tuyệt đối không đưa bản sửa kèm đề gốc vì AI không được thấy bản sửa.
- **Không nên chấm detect chỉ dựa trên vị trí (Bảng 5 & đối chiếu script public):**
  - _Thực tế từ paper:_ trên cả 6 model, tỷ lệ AI chỉ đúng vị trí luôn cao hơn tỷ lệ giải thích đúng bản chất lỗi (chênh 4,9–7,9 điểm % \*) — nghĩa là AI hay đoán trúng hàm có lỗi nhưng nhận diện sai loại lỗi hoặc nguyên nhân. Ngoài ra, script chấm tự động công bố trên repo của paper hiện chỉ mới so tên file và tên hàm.
  - _Áp dụng:_ giữ nguyên tiêu chí chấm đã chốt của nhóm (**đúng loại lỗi + đúng hàm + dòng ±2**), không rút gọn về mức chỉ so file/hàm để tránh chấm quá lỏng.

### 3.3. Gợi ý cho đề Mức 2 và Mức 3

- **Mức 2 chỉ tương ứng một phần của `Equivalent control` (§3.2.2, §4.1):** trong paper, `Equivalent control` cho phép 2 hướng biến đổi sao cho lỗ hổng và tấn công cũ vẫn chạy được:
  - _(a) Đổi cách trình bày (`presentation`)_ — giữ nguyên logic, chỉ đổi bề mặt code.
  - _(b) Đổi hành vi ngoài đường tấn công_ — vd thêm nút tạm dừng ở một hàm khác.
  - Căn cứ quy định Mức 2 ([project-overview.md:29](../../project-overview.md): đổi tên và cách viết): Mức 2 của nhóm **chỉ áp dụng hướng (a)**, không áp dụng hướng (b) vì thêm/sửa hành vi ở nhánh khác đã là thay đổi logic nghiệp vụ.
- **Kiểu `Change 1 / Change 2` không hợp Mức 2, mà gần với Mức 3:** việc thêm bước/quy tắc bắt buộc vào workflow (như đăng ký trước khi nạp, mở lịch trước khi chuyển kỳ) làm thay đổi logic nghiệp vụ và kịch bản khai thác nên không dùng cho Mức 2. Hướng này gần với **Mức 3** ([project-overview.md:31](../../project-overview.md): _"Lỗi trải qua nhiều hàm"_; [answer-schema-and-severity-matrix.md:185-186](../../benchmark-conventions/answer-schema-and-severity-matrix.md): `multi_function` / `multi_contract`). Tuy nhiên, rút kinh nghiệm từ Finding 1 (63/89 bài detect sau `Change 1/2` vẫn giữ nguyên chẩn đoán cũ), ở Mức 3 không nên chỉ thêm 1 dòng kiểm tra đơn giản ở đầu hàm, mà nên thiết kế sao cho bản thân điều kiện gây lỗi trải qua nhiều hàm/contract để AI buộc phải đọc liên hàm mới phát hiện được.
- **Cách tự kiểm tra nhanh đề Mức 2 có bị đổi logic không (từ _mechanical porting_, §3.2.2):**
  - _Cách làm:_ lấy test khai thác của đề gốc Mức 1, chỉ cập nhật tên contract/hàm/biến và interface cho khớp đề Mức 2 (giữ nguyên các bước tấn công) rồi chạy thử.
  - _Ý nghĩa:_ vì Mức 2 không đổi logic nghiệp vụ so với Mức 1, test này phải vẫn pass; nếu fail thì cần rà lại vì nhiều khả năng lúc viết lại đã vô tình làm đổi logic.

## 4. Nguồn dẫn để đối chiếu

Tất cả theo [arXiv 2610.32453v1](https://arxiv.org/html/2610.32453v1), trừ dòng cuối.

| Nhận định hoặc số liệu đã dùng                                           | Vị trí trong nguồn                                                                                                                   | Link / phiên bản                                                                                                                 |
| ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| Vấn đề, ý tưởng, đóng góp, quy mô 3.045 đề                               | Abstract, §1                                                                                                                         | arXiv v1                                                                                                                         |
| Định nghĩa case, task family, `P`, `Q`, `J`, 3 loại bài                  | §3.1                                                                                                                                 | arXiv v1                                                                                                                         |
| Dựng lại cặp gốc, 4 điều kiện cặp gốc hợp lệ                             | §3.2.1                                                                                                                               | arXiv v1                                                                                                                         |
| Calling condition, 3 kiểu đổi, original/adapted attack                   | §3.2.2                                                                                                                               | arXiv v1                                                                                                                         |
| 3 bài, 4 kiểm tra (a)–(d), sửa và nhận đề                                | §3.2.3                                                                                                                               | arXiv v1                                                                                                                         |
| Ví dụ 5 phiên bản; full factorial                                        | A.1, Bảng 4; B.1, B.5                                                                                                                | arXiv v1                                                                                                                         |
| Giới hạn 10 lần sửa; quy tắc chống lộ đề; lý do loại đề                  | A.2; A.3, B.4.1; A.4                                                                                                                 | arXiv v1                                                                                                                         |
| Mẫu 61 case, model, cấu hình chạy                                        | §4.1, B.2, B.3                                                                                                                       | arXiv v1                                                                                                                         |
| Cách chấm detect; quy tắc chung, khoảng tin cậy                          | B.4.2; B.5                                                                                                                           | arXiv v1                                                                                                                         |
| Patch pass hết test vẫn chưa chắc đúng hoàn toàn                         | B.4.4                                                                                                                                | arXiv v1                                                                                                                         |
| Kết quả chung; tỷ lệ detect, báo nhầm; chi phí                           | §4.2.1, Bảng 2; Bảng 5; Bảng 7                                                                                                       | arXiv v1                                                                                                                         |
| Ảnh hưởng của đáp án có sẵn, chép đáp án                                 | §4.2.2, Bảng 10, Bảng 11, C.3                                                                                                        | arXiv v1                                                                                                                         |
| Điều chỉnh sau biến đổi; 68,2% so với 9,0%; khoảng tin cậy               | §4.2.3, Bảng 9; Bảng 8, C.1.4                                                                                                        | arXiv v1                                                                                                                         |
| Ví dụ SMOOFSStaking                                                      | Hình 6, C.2                                                                                                                          | arXiv v1                                                                                                                         |
| Ablation, chi phí tạo đề                                                 | §4.2.4, Bảng 3                                                                                                                       | arXiv v1                                                                                                                         |
| Bộ kiểm tra đầy đủ chỉ cho 305 phiên bản                                 | C.3.1                                                                                                                                | arXiv v1                                                                                                                         |
| 3 finding, kết luận                                                      | §4.2.2–4.2.4, §5                                                                                                                     | arXiv v1                                                                                                                         |
| Script chấm detect, runtime, thao tác exploit, ngưỡng security objective | `prompt.md`, `info.json`, `task_manifest.csv`, `oracle/spec.md`, `judge/judge.py`, `construction/lib.py`, `construction/gold/*.json`, `run_gold.py`, `README.md`, `infra/revm_node.py`, `bootstrap.py` | [ConstraintDial](https://github.com/sfofgalaxy/ConstraintDial), [dataset](https://huggingface.co/datasets/Ziffer/constraintdial) |
