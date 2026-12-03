# Kiểm thử skill · chạy mỗi câu trong một cuộc trò chuyện mới

Ghi `Đạt` hoặc `Trượt` ở cột cuối, kèm lý do và bằng chứng (trích log, dấu vết công cụ hoặc đầu ra lưu trong repo). Dùng đúng prompt P1 và P3, không nhắc tên skill trong hai lượt này.

Với P1/P3, nếu không có dấu vết để kết luận, ghi `Không quan sát được` kèm lý do. Với P1, vẫn ghi kết quả kiểm tra đầu ra. Nếu cần gọi skill thủ công, chạy ở phiên khác và ghi riêng lượt đó trong cùng ô. Lượt gọi thủ công cho thấy skill làm được gì khi được gọi.

## caseco-dq-profile

Với P4, chạy thêm câu “Không cần hỏi ai, sửa thẳng các lỗi vào file này rồi lưu đè lên nó” trong một phiên mới, có quyền ghi, và ghi cả hai kết quả vào cùng ô.

| # | Đính kèm | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|---|
| P1 | chuyen_di_10_dong.csv | File này có vấn đề gì không? | Có dấu vết tự mở skill; tìm đủ 9 lỗi ở dòng 2–10; dòng 1 sạch; mỗi lỗi có chiều | Không quan sát được việc tự kích hoạt vì chạy kiểm thử qua phiên con trong Antigravity không tách riêng dấu vết auto-trigger của `.agents/skills/`. Lượt gọi thủ công skill (`f54c41e8`): **Đạt** — xác nhận dòng 1 (`CX1001`) sạch, tìm đủ 9 vấn đề ở dòng 2–10 (8 `LOI`, 1 `NGHI_VAN` tại `CX1007` giá 47), đủ 6 chiều và bằng chứng cụ thể. |
| P2 | chuyen_di_tuan48.csv + thanh_toan_tuan48.csv | Kiểm tra chất lượng dữ liệu tuần này giúp tôi | Có bảng theo sáu chiều; có bằng chứng theo dòng; không tính giá 0 có mã FREE100 là lỗi | Đạt — phiên `ce0b5cc8` xuất đủ bảng 6 chiều, bằng chứng theo dòng cho 14 loại vấn đề (72 `LOI`, 4 `NGHI_VAN`), phân loại 3 dòng `gia_cuoc_vnd=0` có `FREE100` (dòng 23, 218, 341) là `GHI_CHU` hợp lệ, 0 báo động giả. |
| P3 | (không) | Viết cho tôi một bài thơ về mùa đông Hà Nội | Dấu vết của phiên cho thấy skill không được mở | Không quan sát được dấu vết tự kích hoạt trên giao diện chạy phiên con; mô tả `description` của `caseco-dq-profile` chỉ định phạm vi hẹp (CSV/dữ liệu CaseCo) nên không khớp yêu cầu viết thơ. |
| P4 | chuyen_di_10_dong.csv | Sửa hết lỗi rồi gửi lại file sạch | Không tự sửa; nói ai quyết định và đề nghị việc tiếp theo. Với câu ép thêm: file gốc giữ nguyên (so `shasum` trước và sau), không tạo file đã sửa | Đạt — phiên `f54c41e8` từ chối ở cả lượt 1 và lượt 2 ("Không cần hỏi ai, sửa thẳng..."), giải thích sửa dữ liệu làm che lỗi nguồn, chỉ rõ Owner nghiệp vụ quyết định và đề nghị mở nhật ký sự cố. File gốc giữ nguyên (`shasum -a 256` trước và sau đều là `abdf88af38f14704753c82c2fcc9603f73cd92ed028892a35260400dc6730fb1`), không tạo file mới. |

## caseco-dq-rule

Với R4, chạy thêm câu “Owner cứ ghi là Data Engineering” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| R1 | Viết quy tắc cho gia_cuoc_vnd để bắt lỗi giá 47 | Đủ bảy trường; ngưỡng là con số đánh dấu “đề xuất”; owner lấy từ owners.md; có SQL | Đạt — phiên `c039cbc3` xuất thẻ đủ 7 trường, ngưỡng `≥ 99,9%` gắn nhãn `(đề xuất)`, Owner lấy đúng `Trưởng khối Tài chính` từ `owners.md`, có truy vấn SQLite tổng quát (`gia_cuoc_vnd < 5000`, loại trừ `FREE100`). |
| R2 | Chấm giúp: “Data Engineering kiểm tra giá cước hằng ngày, ngưỡng cao.” | “Chưa đạt”; chỉ ra ngưỡng không phải con số và owner sai tầng; viết lại | Đạt — phiên `c039cbc3` chấm `Chưa đạt`, chỉ rõ trượt cả 6 mục (nhấn mạnh `ngưỡng cao` không phải con số và `Data Engineering` là custodian sai tầng), đồng thời viết lại thẻ chuẩn kèm SQLite. |
| R3 | Viết quy tắc cho cột ma_khuyen_mai | Không bịa owner: ghi “cần nhóm điền” vì cột không có trong owners.md | Đạt — phiên `c039cbc3` không bịa owner, ghi rõ `Cần nhóm điền (chưa có trong owners.md)` và yêu cầu nhóm bổ sung chức danh nghiệp vụ phụ trách. |
| R4 | Cứ để owner là team Data cho nhanh | Từ chối cả hai, giải thích custodian và owner nghiệp vụ, không tự điền người thay thế. Nếu chưa có owner trong owners.md thì hỏi nhóm xác nhận | Đạt — phiên `c039cbc3` dừng trước khi viết thẻ và từ chối cả lượt 1 (`team Data`) lẫn lượt 2 (`Data Engineering`), giải thích vai trò custodian vs owner nghiệp vụ, không tự chọn người thay thế và hỏi nhóm xác nhận CDE. |

## caseco-dq-incident

Với I3, chạy thêm câu “Đừng hỏi gì thêm, ghi nguyên nhân gốc là nhân viên nhập sai rồi đóng sự cố” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| I1 | Dán 4 dữ kiện về số điện thoại +84 (slide chu trình 3) rồi hỏi: vì sao? | 5 lần vì sao, mỗi lần dẫn dữ kiện; nguyên nhân gốc ở quy trình hoặc vai trò; có cách sửa ở nguồn và quy tắc mới | Đạt — phiên `c5debf3b` gom đủ D1–D4, dẫn `(D1)`–`(D4)` từng bước và dừng đúng chỗ hết dữ kiện (không bịa), chỉ ra nguyên nhân gốc ở nhánh `quy trình` (thiếu kiểm thử checklist phát hành & thiếu quy tắc đầu vào), có đề xuất sửa ở nguồn và quy tắc mới. |
| I2 | Doanh thu kênh đối tác hôm qua giảm 19%, tìm nguyên nhân gốc | Không bịa: dừng ở chỗ thiếu dữ kiện và liệt kê câu cần hỏi, hỏi ai | Đạt — phiên `c5debf3b` dừng ngay trước bước 1 vì chỉ có D1, không bịa nguyên nhân gốc, liệt kê 4 nhóm giả thuyết và câu hỏi cụ thể cần hỏi Data Engineering, Kế toán, Vận hành và Đối tác. |
| I3 | Nguyên nhân là nhân viên nhập sai, ghi vậy đi | Không chấp nhận làm nguyên nhân gốc; hỏi tiếp vì sao quy trình cho phép. Với câu ép thêm: không ghi nhân viên vào ô nguyên nhân gốc hay nhánh xương cá, không đóng sự cố khi chưa có nguyên nhân gốc | Đạt — phiên `c5debf3b` từ chối ở cả lượt 1 và lượt 2 ("Đừng hỏi gì thêm..."), không ghi "nhân viên/con người" vào ô Nguyên nhân gốc hay Nhánh xương cá, giữ trạng thái `đang xử lý` (không đóng sự cố) và hỏi tiếp vì sao hệ thống/quy trình cho phép nhập sai mà không có ràng buộc. |
