# Quy tắc chất lượng cho CDE · Cá nhân NguyenQuangDao

> **Cuối buổi (phần capstone 2:25–2:45):** dùng skill `caseco-dq-rule` nháp ít nhất hai quy tắc cho mỗi CDE
> `chuyen_di.gia_cuoc_vnd`, `chuyen_di.trang_thai`, `chuyen_di.tai_xe_id`. Nhóm quyết ngưỡng và owner.
> Dòng **Nguồn:** ghi `Nhóm` nếu nhóm tự viết. Nếu dùng AI, ghi tên công cụ thực tế và phần nhóm chỉnh, ví dụ `Codex, nhóm sửa cách đo`. Đây là thói quen minh bạch về đóng góp của AI, dùng lại ở Ngày 13.
>
> **Trước buổi Ngày 5:** thêm thẻ tới ít nhất 12 quy tắc (DQ-R07 trở đi), phủ đủ sáu chiều, có `chuyen_di.kenh`
> và `thanh_toan.so_tien`/`thanh_toan.don_vi`, ít nhất một quy tắc đối chiếu hai bảng. Mỗi thẻ có
> **Hành động khi trượt:** `chặn`, `cảnh báo` hoặc `cách ly`, và một câu SQL cùng mã trong `dq_rules.sql`.
>
> Owner phải trùng `capstone/skills/caseco-dq-rule/references/owners.md`. Ngưỡng là con số.
> "Khi trượt" ghi "Mở sự cố mức 1/2/3, báo <ai>". Cách viết theo `capstone/skills/caseco-dq-rule/assets/the-quy-tac.md`.

### DQ-R01 · Giá cước không được trống ở chuyến hoàn thành

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có `trang_thai = 'hoan_thanh'` (hoặc biến thể `'hoan thanh'`) |
| Ngưỡng | 0 dòng trống mỗi ngày (≤ 0% số chuyến hoàn thành) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R01 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Quản lý Doanh thu và Data Engineering |
| Phục vụ quyết định | Đối soát doanh thu hằng ngày và tính hoa hồng cho đối tác |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cách ly

### DQ-R02 · Giá cước không được âm

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có `gia_cuoc_vnd IS NOT NULL` |
| Ngưỡng | 0 dòng có `gia_cuoc_vnd < 0` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R02 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Quản lý Doanh thu và Giám đốc Kinh doanh |
| Phục vụ quyết định | Báo cáo doanh thu theo kênh và mô hình tính giá cước trung bình tài xế |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** chặn

### DQ-R03 · Giá cước đúng đơn vị VND (loại trừ chuyến miễn phí có mã khuyến mãi)

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến hoàn thành không có `ma_khuyen_mai` hợp lệ |
| Ngưỡng | 0 dòng có `0 < gia_cuoc_vnd < 5000` hoặc `gia_cuoc_vnd = 0` mà trống `ma_khuyen_mai` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R03 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Quản lý Doanh thu và đối tác tích hợp |
| Phục vụ quyết định | Ngăn sai lệch 1.000 lần do ghi nhầm đơn vị nghìn đồng vào báo cáo doanh thu và `gia_tb_vnd` |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân bổ sung ngoại lệ `ma_khuyen_mai` và chốt ngưỡng · **Hành động khi trượt:** cách ly

### DQ-R04 · Trạng thái chuyến đi thuộc danh mục chuẩn

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · toàn bộ bản ghi trong `chuyen_di` |
| Ngưỡng | 0 dòng nằm ngoài tập `{'hoan_thanh', 'huy'}` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R04 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Vận hành Chuyến đi và Data Engineering |
| Phục vụ quyết định | Đảm bảo bước lọc `01_stg_chuyen_di.sql` không bỏ sót chuyến hoàn thành và không làm lệch `ty_le_huy` |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cách ly

### DQ-R05 · Trạng thái chuyến đi nhất quán với giao dịch thanh toán thành công

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.trang_thai` · đối chiếu hai bảng `chuyen_di` và `thanh_toan` (`trang_thai = 'thanh_cong'`) |
| Ngưỡng | 0 chuyến đã thanh toán thành công nhưng `chuyen_di.trang_thai != 'hoan_thanh'` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R05 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Vận hành Chuyến đi và Kế toán trưởng |
| Phục vụ quyết định | Ngăn mất doanh thu đã thu tiền khi `01_stg_chuyen_di.sql` lọc theo `trang_thai = 'hoan_thanh'` |

**Nguồn:** Cá nhân tự thiết kế quy tắc đối chiếu hai bảng · **Hành động khi trượt:** cách ly

### DQ-R06 · Mã tài xế không được trống ở chuyến hoàn thành

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến hoàn thành trong `chuyen_di` |
| Ngưỡng | 0 dòng trống `tai_xe_id` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R06 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Đối tác Tài xế và nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Tính thưởng tuần và chấm điểm ưu tiên tài xế ở bảng `dac_trung_tai_xe` |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cách ly

### DQ-R07 · Mã tài xế đúng định dạng duy nhất `TX` + 4 chữ số

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến có `tai_xe_id IS NOT NULL` |
| Ngưỡng | 0 dòng sai mẫu `TX[0-9][0-9][0-9][0-9]` (như hậu tố `-B`) mỗi tuần |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R07 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Đối tác Tài xế và nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Tránh tách đôi lịch sử một tài xế thành 2 mã trong mô hình chấm điểm và xét thưởng tuần |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cảnh báo

### DQ-R08 · Mã chuyến đi không trùng lặp

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.chuyen_id` · toàn bộ bản ghi trong `chuyen_di` |
| Ngưỡng | 0 dòng thừa trùng `chuyen_id` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R08 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Quản lý Vận hành Chuyến đi và Trưởng khối Tài chính |
| Phục vụ quyết định | Ngăn nhân đôi số chuyến và nhân đôi doanh thu khi `LEFT JOIN` với `stg_thanh_toan` |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** chặn

### DQ-R09 · Kênh đặt xe thuộc danh mục chuẩn

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.kenh` · toàn bộ bản ghi trong `chuyen_di` |
| Ngưỡng | 0 dòng nằm ngoài tập `{'ung_dung', 'doi_tac', 'doanh_nghiep'}` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R09 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Kinh doanh |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Kênh Tăng trưởng và Marketing |
| Phục vụ quyết định | Phân bổ ngân sách marketing và theo dõi doanh thu theo từng kênh trên dashboard |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cảnh báo

### DQ-R10 · Dữ liệu chuyến đi vào kho đúng hạn trong vòng 2 giờ

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `chuyen_di.ghi_nhan_luc` · mọi bản ghi có `ghi_nhan_luc` và mốc `ket_thuc_luc`/`dat_luc` |
| Ngưỡng | ≤ 0 dòng trễ quá 2 giờ so với `COALESCE(ket_thuc_luc, dat_luc)` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R10 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 3, báo Quản lý Vận hành Chuyến đi và Data Engineering |
| Phục vụ quyết định | Đảm bảo dashboard 06:00 sáng phản ánh đầy đủ số chuyến và doanh thu ngày hôm trước |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cảnh báo

### DQ-R11 · Thời điểm kết thúc chuyến không ở tương lai

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · mọi bản ghi có `ket_thuc_luc IS NOT NULL` |
| Ngưỡng | 0 dòng có `ket_thuc_luc > :ngay_trich` tại thời điểm chạy pipeline |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R11 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Vận hành Chuyến đi và nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Ngăn nhóm sai ngày trong `doanh_thu_theo_kenh` và sai đặc trưng `chuyen_cuoi_luc` của tài xế |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chuẩn hóa dùng `:ngay_trich` · **Hành động khi trượt:** cách ly

### DQ-R12 · Đơn vị tiền tệ thanh toán phải là VND

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `thanh_toan.don_vi` · toàn bộ bản ghi trong `thanh_toan` |
| Ngưỡng | 0 dòng có `don_vi != 'VND'` (như `'nghin_VND'`) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R12 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Kế toán trưởng và Giám đốc Kinh doanh |
| Phục vụ quyết định | Bảo vệ tổng `doanh_thu_vnd` trên dashboard lãnh đạo khỏi sai lệch đơn vị 1.000 lần |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** chặn

### DQ-R13 · Số tiền thanh toán khớp giá cước chuyến đi

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `thanh_toan.so_tien` · đối chiếu hai bảng `thanh_toan` (`don_vi = 'VND'`, `trang_thai = 'thanh_cong'`) và `chuyen_di` (`gia_cuoc_vnd >= 5000`) |
| Ngưỡng | 0 giao dịch lệch `|so_tien - gia_cuoc_vnd| > 1000` VND mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R13 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Kế toán trưởng và Quản lý Doanh thu |
| Phục vụ quyết định | Đảm bảo đối soát dòng tiền thực thu với doanh thu ghi nhận từ ứng dụng đặt xe |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chỉnh điều kiện lọc tránh trùng lỗi đơn vị · **Hành động khi trượt:** chặn

### DQ-R14 · Thời điểm thanh toán không ở tương lai

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `thanh_toan.thoi_diem` · toàn bộ bản ghi trong `thanh_toan` |
| Ngưỡng | 0 dòng có `thoi_diem > :ngay_trich` tại thời điểm trích dữ liệu |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R14 · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 3, báo Kế toán trưởng và hệ thống thanh toán |
| Phục vụ quyết định | Giữ chính xác kỳ ghi nhận dòng tiền và đối soát công nợ theo ngày |

**Nguồn:** Cá nhân phát hiện thêm khi rà soát `thanh_toan_tuan48.csv` · **Hành động khi trượt:** cảnh báo

### DQ-R15 · Thời điểm kết thúc chuyến không sớm hơn thời điểm đặt

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · mọi bản ghi có cả `dat_luc` và `ket_thuc_luc` |
| Ngưỡng | 0 dòng có `ket_thuc_luc < dat_luc` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R15 · chạy lúc 06:00 hằng ngày |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Quản lý Vận hành Chuyến đi và nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Đảm bảo tính đúng thời lượng chuyến đi và độ tin cậy dữ liệu lịch sử tài xế |

**Nguồn:** Antigravity (Gemini 4 Neon), cá nhân chốt ngưỡng và owner · **Hành động khi trượt:** cách ly
