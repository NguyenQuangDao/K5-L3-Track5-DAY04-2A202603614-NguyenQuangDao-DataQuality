# Lineage cấp cột · pipeline doanh thu và đặc trưng tài xế · Cá nhân NguyenQuangDao

> Mốc: trước buổi Ngày 5. Đọc bốn file `du-lieu/sql/01…04_*.sql` và chạy `python3 scripts/chay_pipeline.py` để xem các bảng phía sau.
> Mỗi dòng là **một cạnh**: cột đích lấy giá trị (hoặc bị ảnh hưởng) từ một cột nguồn. Viết cột dạng `bang.cot`, đúng tên trong pipeline.
> Loại và kiểu con theo OpenLineage (column lineage facet):
>
> - `DIRECT`: giá trị cột đích tính từ cột nguồn. Kiểu con `IDENTITY` (chép nguyên), `TRANSFORMATION` (biến đổi từng dòng), `AGGREGATION` (gộp nhiều dòng: SUM, AVG, COUNT, MAX).
> - `INDIRECT`: cột nguồn không vào giá trị nhưng quyết định dòng nào có mặt hoặc nhóm thế nào. Kiểu con `FILTER` (WHERE), `JOIN` (ON), `GROUP_BY`, `SORT`, `WINDOW`, `CONDITIONAL` (CASE WHEN).
>
> Cạnh INDIRECT là cạnh hay bị bỏ sót nhất, và cũng là cạnh làm hỏng báo cáo khi nguồn đổi giá trị. Cần ít nhất 12 cạnh,
> có cạnh tới `doanh_thu_theo_kenh` và `dac_trung_tai_xe`, có ít nhất một cạnh `FILTER`, `JOIN` và `CONDITIONAL`.
> Hai dòng đầu là ví dụ đã điền; giữ hoặc sửa, rồi điền tiếp. Xóa các dòng "…" còn thừa.

| Cột đích                          | Cột nguồn                  | Loại     | Kiểu con       | Bước SQL                   |
| --------------------------------- | -------------------------- | -------- | -------------- | -------------------------- |
| stg_chuyen_di.gia_cuoc_vnd        | chuyen_di.gia_cuoc_vnd     | DIRECT   | IDENTITY       | 01_stg_chuyen_di.sql       |
| stg_chuyen_di.gia_cuoc_vnd        | chuyen_di.trang_thai       | INDIRECT | FILTER         | 01_stg_chuyen_di.sql       |
| stg_chuyen_di.chuyen_id           | chuyen_di.chuyen_id        | DIRECT   | IDENTITY       | 01_stg_chuyen_di.sql       |
| stg_chuyen_di.kenh                | chuyen_di.kenh             | DIRECT   | IDENTITY       | 01_stg_chuyen_di.sql       |
| stg_chuyen_di.ket_thuc_luc        | chuyen_di.ket_thuc_luc     | DIRECT   | IDENTITY       | 01_stg_chuyen_di.sql       |
| stg_thanh_toan.so_tien            | thanh_toan.so_tien         | DIRECT   | IDENTITY       | 02_stg_thanh_toan.sql      |
| stg_thanh_toan.so_tien            | thanh_toan.trang_thai      | INDIRECT | FILTER         | 02_stg_thanh_toan.sql      |
| stg_thanh_toan.chuyen_id          | thanh_toan.chuyen_id       | DIRECT   | IDENTITY       | 02_stg_thanh_toan.sql      |
| doanh_thu_theo_kenh.ngay          | stg_chuyen_di.ket_thuc_luc | DIRECT   | TRANSFORMATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.kenh          | stg_chuyen_di.kenh         | DIRECT   | IDENTITY       | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen     | stg_chuyen_di.chuyen_id    | DIRECT   | AGGREGATION    | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.so_tien     | DIRECT   | AGGREGATION    | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.chuyen_id    | INDIRECT | JOIN           | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.chuyen_id   | INDIRECT | JOIN           | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.kenh         | INDIRECT | GROUP_BY       | 03_doanh_thu_theo_kenh.sql |
| dac_trung_tai_xe.tai_xe_id        | chuyen_di.tai_xe_id        | DIRECT   | IDENTITY       | 04_dac_trung_tai_xe.sql    |
| dac_trung_tai_xe.so_chuyen_dat    | chuyen_di.tai_xe_id        | INDIRECT | FILTER         | 04_dac_trung_tai_xe.sql    |
| dac_trung_tai_xe.ty_le_huy        | chuyen_di.trang_thai       | INDIRECT | CONDITIONAL    | 04_dac_trung_tai_xe.sql    |
| dac_trung_tai_xe.gia_tb_vnd       | chuyen_di.gia_cuoc_vnd     | DIRECT   | AGGREGATION    | 04_dac_trung_tai_xe.sql    |
| dac_trung_tai_xe.gia_tb_vnd       | chuyen_di.trang_thai       | INDIRECT | CONDITIONAL    | 04_dac_trung_tai_xe.sql    |
| dac_trung_tai_xe.chuyen_cuoi_luc  | chuyen_di.ket_thuc_luc     | DIRECT   | AGGREGATION    | 04_dac_trung_tai_xe.sql    |

## Phân tích tác động

> Chọn một thay đổi có thật ở nguồn (ví dụ hệ thống thanh toán bắt đầu ghi một phần `so_tien` theo nghìn đồng,
> hoặc ứng dụng thêm giá trị mới cho `trang_thai`). Lần theo bảng lineage ở trên tới các cột cuối cùng.

**Thay đổi:** Hệ thống thanh toán gửi 15 giao dịch có `thanh_toan.don_vi = 'nghin_VND'` và `thanh_toan.so_tien` ghi theo nghìn đồng (ví dụ `74` thay vì `74000`), trong khi bước `02_stg_thanh_toan.sql` không kiểm tra cột `don_vi` mà chỉ lọc `trang_thai = 'thanh_cong'`.
**Cột hạ nguồn bị ảnh hưởng:** `thanh_toan.so_tien` → (`DIRECT / IDENTITY`, `02_stg_thanh_toan.sql`) `stg_thanh_toan.so_tien` → (`DIRECT / AGGREGATION`, `03_doanh_thu_theo_kenh.sql`) **`doanh_thu_theo_kenh.doanh_thu_vnd`**. Hệ quả: doanh thu các kênh bị tụt giả gần 1.000 lần cho 15 giao dịch này (ví dụ kênh `doi_tac` lẻ tới `6.436.512` đồng do cộng lẫn số nghìn đồng), làm sai báo cáo doanh thu tuần của Giám đốc Kinh doanh và đối soát Tài chính.
**Báo cho:** Trưởng khối Tài chính (Owner `thanh_toan.so_tien`/`don_vi`), Giám đốc Kinh doanh (người dùng dashboard `doanh_thu_theo_kenh`), Kế toán trưởng và Data Engineering.
**Chặn, cảnh báo hay cách ly:** Chặn pipeline (áp dụng quy tắc `DQ-R12` ở mức sự cố 1, SLA khoanh vùng 2 giờ).
**Vì sao:** Lỗi đơn vị làm sai lệch trực tiếp số tiền thật trên báo cáo điều hành và đối soát kế toán; nếu chỉ cảnh báo để số liệu sai lên dashboard, lãnh đạo sẽ ra quyết định sai về hiệu quả kênh và ngân sách marketing. Chấp nhận trễ dashboard tối đa 2 giờ để chặn và sửa ở hệ thống thanh toán tốt hơn nhiều so với công bố doanh thu sai.

## Chất lượng cho mô hình

> Bước 4 do nhóm Khoa học dữ liệu chạy mỗi thứ Hai để chấm điểm tài xế (xếp chuyến ưu tiên, thưởng tuần).

**Đặc trưng nào bị lỗi tuần 48 làm sai, và sai theo hướng nào:**

- `dac_trung_tai_xe.gia_tb_vnd`: bị kéo giảm mạnh do cộng lẫn `gia_cuoc_vnd` âm (`-103000`, `-145000`), giá ghi theo nghìn đồng (`26`, `90`, `105`, `107`) và bỏ sót 3 chuyến `'hoan thanh'` (thiếu gạch dưới nên không khớp nhánh `CASE WHEN trang_thai = 'hoan_thanh'`).
- `dac_trung_tai_xe.ty_le_huy` và `so_chuyen_dat`: bị tách đôi lịch sử tài xế khi `tai_xe_id` có hậu tố `-B` (`TX0023-B`, `TX0041-B` thành tài xế riêng), bị nhân bản mẫu số do 3 dòng trùng `chuyen_id`, và bỏ sót 4 chuyến thiếu `tai_xe_id` do `WHERE tai_xe_id IS NOT NULL`.
- `dac_trung_tai_xe.chuyen_cuoi_luc`: bị đẩy sang tháng tương lai (`2026-12-29`) bởi 2 dòng `ket_thuc_luc > :ngay_trich`, làm mô hình tưởng tài xế hoạt động rất gần đây.
  **Lệch giữa lúc huấn luyện và lúc chạy:** `04_dac_trung_tai_xe.sql` đọc thẳng bảng nguồn `chuyen_di` thay vì đi qua lớp staging `01_stg_chuyen_di.sql`. Nếu nhóm kỹ thuật chuẩn hóa `trang_thai` (`'hoan thanh'` → `'hoan_thanh'`), lọc giá âm hoặc khử trùng `chuyen_id` ở lớp staging/luồng chạy thực tế nhưng tập huấn luyện của bước 4 vẫn đọc bảng thô (hoặc ngược lại), phân phối của `ty_le_huy`, `gia_tb_vnd`, `so_chuyen_dat` lúc huấn luyện sẽ lệch hẳn so với lúc mô hình chấm điểm thực tế (**train-serve skew**), dẫn đến xếp hạng ưu tiên và thưởng tuần cho tài xế bị sai lệch có hệ thống.
  **Quy tắc nào của nhóm nên chạy trước bước 4:** Phải chạy cổng kiểm tra chất lượng trước khi tạo `dac_trung_tai_xe` với các quy tắc: `DQ-R02` (giá âm), `DQ-R03` (đơn vị nghìn đồng), `DQ-R04` (`trang_thai` hợp lệ), `DQ-R06` (thiếu `tai_xe_id`), `DQ-R07` (`tai_xe_id` trùng hậu tố `-B`), `DQ-R08` (trùng `chuyen_id`), `DQ-R11` (`ket_thuc_luc` ở tương lai) và `DQ-R15` (`ket_thuc_luc < dat_luc`).
