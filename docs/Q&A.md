# CÂU HỎI

**Câu 1:** Phần đặc tả yêu cầu kiến trúc phần mềm sơ khởi. Hiện nhóm em dự kiến gồm:

1. Mô hình dữ liệu kho đề (ERD) và Use Case theo actor (nghiên cứu viên, đội audit).
2. Tổng quan kiến trúc và sơ đồ Component.
3. Luồng chấm điểm (Sequence, Activity diagram): nhận đề → AI giải → chấm.
4. Đặc tả Input/Output cho MVP (chỉ file .sol + mô tả) và các ràng buộc để không lộ đề.
   Thầy xem giúp nhóm em hiểu như vậy đã đúng chưa, có chỗ nào thiếu hoặc cần điều chỉnh không ạ.

**Câu 2:** Hiện tại quy tắc chấm điểm nhóm đang triển khai theo Lấy trung bình Recall và Precision trên các lượt có giá trị, đồng thời báo rõ số lượt được dùng. Nhóm đang cảm thấy cách tính này có thể khá đơn giản thì liệu rằng cách chấm này nên giữ hay có phương pháp khác không mong thầy đề xuất ạ.

# GÓP Ý CỦA GIẢNG VIÊN

## _1. ERD và Use case_

- Thêm một actor nữa: _người ra đề_, tức chính nhóm, người thêm đề vào kho và chạy kiểm chứng. Không có actor này thì module kho đề không có ai dùng.
- ERD tối thiểu cần các bảng: Đề, Đáp án, Model, Lần chạy, Câu trả lời của AI, Kết quả chấm.
- Mỗi _lần chạy_ phải lưu đủ: model và phiên bản model, prompt đã dùng, phiên bản kho đề, chi phí, thời gian. Thiếu những thứ này thì sau này không chạy lại để kiểm tra được.

## _2. Kiến trúc và sơ đồ Component_

- Bám theo 5 module trong tài liệu tổng quan đề tài.
- Giai đoạn này chỉ cần làm script chạy được, chưa cần thiết kế kỹ giao diện web.

## _3. Luồng chấm điểm_

Luồng các em đang có còn thiếu mấy bước. Đầy đủ phải là:

1. Đề được kiểm chứng (forge test xanh) thì mới vào kho.
2. Làm sạch đề trước khi đưa cho AI.
3. AI giải đề, Slither chạy song song trên cùng đề.
4. Đọc câu trả lời của AI ra thành danh sách cảnh báo.
5. Chấm.

Phải vẽ thêm nhánh xử lý khi _AI trả lời sai định dạng_ và khi _hết ngân sách_.

## _4. Input/Output và ràng buộc không lộ đề_

Đúng. Ghi rõ thành danh sách:

- AI được nhận: code .sol và 2–3 câu mô tả chức năng.
- AI không được nhận: file test, bản sửa, đáp án, comment, tên file hoặc tên contract làm lộ lỗi.

## _5. Cách chấm_

Đơn giản là tốt, không cần phương pháp phức tạp hơn. Nhưng nên sửa 4 chỗ:

- _Đừng lấy trung bình precision của từng lượt._ Lượt nào AI không báo gì thì precision không tính được, và nếu bỏ các lượt đó đi thì model "im lặng" lại được lợi. Hãy cộng dồn rồi mới chia: tỷ lệ cảnh báo đúng = tổng cảnh báo đúng / tổng cảnh báo High/Medium. Báo thêm số báo nhầm trung bình mỗi đề cho dễ hiểu.
- _Không bỏ lượt hỏng._ Lượt AI trả lời sai định dạng hay bị lỗi thì tính là _bỏ sót_, đồng thời ghi riêng số lượt hỏng. Nếu bỏ ra ngoài thì model hay hỏng lại trông tốt hơn thực tế.
- _Chia kết quả theo mức và theo loại lỗi_, đừng chỉ ra một con số chung. Câu hỏi của đề tài nằm ở chỗ tỷ lệ tìm đúng giảm thế nào từ mức 1 sang mức 2, 3, 4.
- _Ghi cả số đếm, không chỉ phần trăm._ Ví dụ "8/20 đề (40%)": kho còn nhỏ nên một đề đã là 5%. Mỗi đề chạy 3 lần thì ghi thêm đề nào tìm được cả 3/3 lần, đề nào chỉ 1–2/3 lần, để thấy AI có ổn định không.

Ngoài ra ghi thêm _chi phí trên mỗi đề tìm đúng_, để so các model với nhau.

Luật chấm nên viết thành văn bản riêng, kèm 1–2 ví dụ chấm thử trên một đề cụ thể.
