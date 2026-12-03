# Hợp đồng chất lượng dữ liệu · nguồn chuyến đi và thanh toán · Cá nhân NguyenQuangDao

> Mốc: trước buổi Ngày 5. Hợp đồng là cam kết giữa bên sinh dữ liệu (ứng dụng, hệ thống thanh toán) và bên dùng
> (Data Engineering, báo cáo doanh thu, mô hình tài xế). Mỗi cột ghi kiểu, đơn vị hoặc định dạng, miền giá trị hợp lệ,
> mã quy tắc trong `quy-tac-cde.md` kiểm cột đó, và chiều theo chuẩn ODCS (Open Data Contract Standard):
> `accuracy`, `completeness`, `conformity`, `consistency`, `coverage`, `timeliness`, `uniqueness` (có thể ghi nhiều, cách nhau dấu phẩy).

**Bên cung cấp:** Đội Ứng dụng Đặt xe (bảng `chuyen_di`) và Hệ thống Thanh toán & Cổng Đối tác (bảng `thanh_toan`)
**Bên sử dụng:** Data Engineering, Dashboard Doanh thu theo kênh (Giám đốc Kinh doanh), Kế toán Tài chính và Nhóm Khoa học dữ liệu (mô hình chấm điểm tài xế)
**Owner hợp đồng (chức danh):** Trưởng khối Tài chính

| Cột | Kiểu | Đơn vị hoặc định dạng | Miền giá trị hợp lệ | Quy tắc (mã) | Chiều ODCS |
|---|---|---|---|---|---|
| chuyen_di.gia_cuoc_vnd | INTEGER | Đồng Việt Nam (VND), số nguyên | `≥ 5000` với chuyến `hoan_thanh` không có mã khuyến mãi; `= 0` chỉ khi có `ma_khuyen_mai` hợp lệ (`FREE100`); NULL khi `huy`; không âm | DQ-R01, DQ-R02, DQ-R03 | completeness, conformity, accuracy |
| chuyen_di.trang_thai | TEXT | Chuỗi snake_case không dấu | Thuộc tập `{'hoan_thanh', 'huy'}`; bắt buộc `'hoan_thanh'` nếu có thanh toán `thanh_cong` | DQ-R04, DQ-R05 | conformity, consistency |
| chuyen_di.tai_xe_id | TEXT | Chuỗi định dạng `TX` + 4 chữ số | Khớp mẫu `TX[0-9]{4}` (không hậu tố `-B`), không NULL ở chuyến `hoan_thanh` | DQ-R06, DQ-R07 | completeness, uniqueness, conformity |
| chuyen_di.kenh | TEXT | Chuỗi snake_case không dấu | Thuộc tập `{'ung_dung', 'doi_tac', 'doanh_nghiep'}` | DQ-R09 | conformity |
| thanh_toan.so_tien | INTEGER | Đồng Việt Nam (VND), số nguyên | `≥ 0` VND; khi `don_vi = 'VND'` và `trang_thai = 'thanh_cong'` phải khớp `chuyen_di.gia_cuoc_vnd` (chênh lệch ≤ 1.000 VND) | DQ-R13 | consistency, accuracy |
| thanh_toan.don_vi | TEXT | Mã tiền tệ chuẩn | Cố định `'VND'` (không chấp nhận `'nghin_VND'` hay đơn vị khác) | DQ-R12 | conformity |

## Thay đổi và vi phạm

**Số ngày báo trước khi đổi kiểu hoặc đơn vị:** 14
**Khi bên cung cấp vi phạm hợp đồng, ai quyết định chặn pipeline:** Trưởng khối Tài chính
**dbt contract có bắt được đổi đơn vị không:** Không. Model contract của dbt chỉ kiểm tra tên cột, số lượng cột và kiểu dữ liệu (schema/data type) lúc build. Khi `thanh_toan.so_tien` đổi từ `74000` (VND) sang `74` (nghìn VND), giá trị vẫn là kiểu `INTEGER` hợp lệ nên dbt contract vẫn chạy xanh. Chỉ các kiểm tra ở tầng ngữ nghĩa trong hợp đồng này — cụ thể là quy tắc cố định giá trị cột đơn vị (`DQ-R12`), quy tắc miền giá trị (`DQ-R03`) và quy tắc đối chiếu chéo giữa hai bảng (`DQ-R13`) — mới bắt được lỗi đổi đơn vị.
