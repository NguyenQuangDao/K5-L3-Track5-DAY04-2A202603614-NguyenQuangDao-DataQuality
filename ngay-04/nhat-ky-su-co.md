# Nhật ký sự cố chất lượng dữ liệu · Cá nhân NguyenQuangDao

> Mỗi sự cố một mục, đánh mã DQ-1, DQ-2… theo thứ tự. Lab 4 cần ít nhất một mục cho lỗi nặng nhất của tuần 48.
> Skill 3 nháp, nhóm duyệt. Mỗi lần "vì sao" dẫn một dữ kiện trong danh sách, ví dụ "(D2)". Thiếu dữ kiện thì dừng và ghi **Cần hỏi thêm:**, không bịa.
> Nhánh xương cá chọn một trong: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường.
> Owner là chức danh nghiệp vụ trong `references/owners.md`, không phải Data Engineering hay IT.

### DQ-1 · Lỗi đơn vị nghin_VND ở thanh_toan làm tụt doanh thu báo cáo

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | DQ-R12 (`thanh_toan.don_vi = 'VND'`, trước tuần 48 chưa bật cổng chặn tự động; kiểm kiểu `INTEGER` vẫn chạy xanh) |
| Phát hiện lúc, bởi | 06:00 ngày 30/11/2026 · phát hiện khi chạy hồ sơ dữ liệu tuần 48 (`profile.py`) và đối chiếu dashboard `doanh_thu_theo_kenh` |
| Mức độ | 1 · Lỗi làm sai lệch trực tiếp tiền bạc và doanh thu báo cáo tuần 48 (15 giao dịch bị nhỏ hơn 1.000 lần), ảnh hưởng trực tiếp tới quyết định điều hành |
| Owner | Trưởng khối Tài chính |
| SLA | 2 giờ (khoanh vùng theo Mức độ 1) |
| Ảnh hưởng | Bảng `doanh_thu_theo_kenh.doanh_thu_vnd` (kênh `doi_tac` bị tụt giả và lẻ tới `6.436.512` đồng trên dashboard của Giám đốc Kinh doanh) và đối soát doanh thu tuần 48 của Khối Tài chính |
| Trạng thái | Đang xử lý |

**Dữ kiện:** (D1) File `thanh_toan_tuan48.csv` (trích lúc 06:00 ngày 30/11/2026) có 15 giao dịch ghi `don_vi = 'nghin_VND'` và `so_tien` nhỏ hơn 1.000 lần (ví dụ `CX48011` ghi `160` thay vì `160000`). (D2) Bước `02_stg_thanh_toan.sql` chỉ lọc `WHERE trang_thai = 'thanh_cong'` mà không kiểm tra `don_vi = 'VND'`. (D3) Bước `03_doanh_thu_theo_kenh.sql` cộng thẳng `SUM(t.so_tien)` thành `doanh_thu_vnd`, làm doanh thu kênh `doi_tac` tụt giả và lẻ (`6.436.512` đồng). (D4) Hệ thống thanh toán / cổng tích hợp đối tác đổi đơn vị sang nghìn đồng nhưng không có hợp đồng chất lượng dữ liệu ràng buộc thời hạn báo trước và không có validation cố định `don_vi = 'VND'` ở đầu vào. (D5) Trước tuần 48, pipeline chưa có cổng chặn tự động kiểm tra `thanh_toan.don_vi` hay đối chiếu `so_tien` với `chuyen_di.gia_cuoc_vnd` (kiểm kiểu `INTEGER` vẫn chạy xanh).

**5 lần vì sao**

1. Vì sao doanh thu kênh `doi_tac` trên dashboard của Giám đốc Kinh doanh bị tụt giả và lẻ (`6.436.512` đồng)? Vì bước `03_doanh_thu_theo_kenh.sql` cộng thẳng `SUM(t.so_tien)` từ 15 giao dịch bị ghi nhỏ hơn 1.000 lần theo đơn vị `nghin_VND` (D3, D1).
2. Vì sao 15 giao dịch có `don_vi = 'nghin_VND'` vẫn đi lọt vào `stg_thanh_toan`? Vì bước `02_stg_thanh_toan.sql` chỉ lọc `WHERE trang_thai = 'thanh_cong'` mà không kiểm tra `don_vi = 'VND'` (D2, D1).
3. Vì sao lỗi sai đơn vị này không bị pipeline chặn lại tự động trước khi đẩy lên báo cáo? Vì trước tuần 48 pipeline chưa có quy tắc chất lượng tự động (cổng chặn) kiểm tra `thanh_toan.don_vi` hay đối chiếu `so_tien` với `chuyen_di.gia_cuoc_vnd`, trong khi kiểm kiểu `INTEGER` vẫn chạy xanh (D5).
4. Vì sao file nguồn `thanh_toan_tuan48.csv` xuất hiện 15 giao dịch ghi `nghin_VND`? Vì hệ thống thanh toán / cổng tích hợp đối tác đổi đơn vị sang nghìn đồng mà không có validation cố định `don_vi = 'VND'` ở đầu vào (D4, D1).
5. Vì sao cổng tích hợp đối tác có thể đổi đơn vị âm thầm và để dữ liệu sai xuyên thẳng tới báo cáo? Vì chưa có hợp đồng chất lượng dữ liệu ràng buộc đơn vị chuẩn `VND` kèm thời hạn báo trước khi thay đổi ở nguồn, đồng thời thiếu cổng chặn ở lớp staging (D4, D5).

**Nguyên nhân gốc:** Thiếu hợp đồng chất lượng dữ liệu với hệ thống thanh toán/đối tác (không ràng buộc đơn vị `VND` và số ngày báo trước) kết hợp thiếu validation đầu vào và thiếu cổng chặn kiểm tra `don_vi` trong pipeline (D4, D5). · **Nhánh xương cá:** quy trình

**Sửa ở nguồn:** Chuẩn hóa đầu xuất cổng thanh toán/đối tác về duy nhất `VND`, khóa cứng validation `don_vi = 'VND'`, ký hợp đồng chất lượng dữ liệu báo trước 14 ngày (`hop-dong-chat-luong.md`), và xuất lại nguồn tuần 48 sau khi Kế toán trưởng xác nhận thực thu để backfill. · **Quy tắc mới:** Bật cổng chặn `DQ-R12` (`thanh_toan.don_vi = 'VND'`, mức 1, SLA 2 giờ) và quy tắc đối chiếu chéo `DQ-R13` (`|thanh_toan.so_tien - chuyen_di.gia_cuoc_vnd| <= 1000`) trong `capstone/chat-luong/dq_rules.sql` trước bước `03_doanh_thu_theo_kenh.sql`. · **Cần hỏi thêm:** Hỏi Kế toán trưởng và đối tác thời điểm chính xác bắt đầu đổi sang `nghin_VND` (có ảnh hưởng tuần 47 không) và xác nhận dòng tiền thực thu của 15 giao dịch; hỏi Data Engineering các báo cáo downstream khác dùng `stg_thanh_toan`.
