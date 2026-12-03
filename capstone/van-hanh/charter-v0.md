# Charter quản trị dữ liệu CaseCo · v0 · Cá nhân NguyenQuangDao

> Charter này lớn dần qua 13 ngày. Ngày 4 bắt buộc mục "Lineage và chất lượng dữ liệu" (mốc trước buổi Ngày 5). Mục "Glossary & catalog" chép từ repo Ngày 3. Các mục khác để nguyên dòng "Điền ở Ngày …".

## Phạm vi và mục tiêu

Điền ở Ngày 12.

## Vai trò

Chép bảng RACI nhóm làm ở Ngày 2 vào đây ở Ngày 12.

## Glossary & catalog

- Ai sở hữu chương trình catalog (chức danh): …
- Baseline độ phủ "đủ cả ba" (owner, mô tả đã duyệt, dữ liệu cá nhân) trên các dòng catalog, ngày đo (lấy từ `python3 -m labkit`): …
- Mục tiêu sau 90 ngày (số, hạn và một chỉ số chất lượng đi kèm): …
- Quy tắc mô tả do AI viết: …
- Luồng duyệt thuật ngữ (ai đề xuất, ai duyệt, trạng thái nào): …
- Nhịp rà lại catalog và glossary: …
- Chỉ số này có thể bị "làm đẹp" thế nào, và nhóm chặn bằng cách nào: …

## Lineage và chất lượng dữ liệu

- Owner chương trình chất lượng dữ liệu (chức danh): Trưởng khối Tài chính
- CDE trọng yếu và số quy tắc của mỗi CDE: 15 quy tắc chạy được trong [quy-tac-cde.md](../chat-luong/quy-tac-cde.md) và [dq_rules.sql](../chat-luong/dq_rules.sql), gồm `chuyen_di.gia_cuoc_vnd` (3 quy tắc: DQ-R01–R03), `chuyen_di.trang_thai` (2 quy tắc: DQ-R04–R05), `chuyen_di.tai_xe_id` (2 quy tắc: DQ-R06–R07), `chuyen_di.kenh` (1 quy tắc: DQ-R09), `thanh_toan.don_vi` & `thanh_toan.so_tien` (2 quy tắc: DQ-R12–R13), cùng 5 quy tắc bảo vệ khóa/thời gian (`chuyen_id`, `ghi_nhan_luc`, `ket_thuc_luc`, `thoi_diem`).
- Mức sự cố 1/2/3 và SLA khoanh vùng: Định nghĩa thống nhất ở [sla.csv](../chat-luong/sla.csv) và skill `caseco-dq-incident` — Mức 1 (sai lệch doanh thu/tiền bạc trực tiếp): SLA **2 giờ**; Mức 2 (sai đặc trưng mô hình/kênh/vận hành): SLA **8 giờ**; Mức 3 (trễ đồng bộ/cảnh báo sớm): SLA **24 giờ**.
- Quy tắc nào chặn pipeline, quy tắc nào chỉ cảnh báo, và vì sao: Chặn pipeline (`chan`) với 4 quy tắc ảnh hưởng trực tiếp tiền bạc và nhân đôi doanh thu (`DQ-R02` giá âm, `DQ-R08` trùng `chuyen_id`, `DQ-R12` sai đơn vị `nghin_VND`, `DQ-R13` lệch số tiền thanh toán); cách ly (`cach_ly`) với 7 quy tắc lỗi cục bộ theo dòng (`DQ-R01`, `DQ-R03`–`DQ-R06`, `DQ-R11`, `DQ-R15`) để dòng sạch vẫn chạy; chỉ cảnh báo (`canh_bao`) với 4 quy tắc chưa làm sai ngay báo cáo tổng (`DQ-R07`, `DQ-R09`, `DQ-R10`, `DQ-R14`) tránh dừng pipeline mỗi ngày gây "chai lỳ cảnh báo".
- Lineage cột và thay đổi nguồn nguy hiểm nhất: Xem chi tiết 21 cạnh cột (gồm `FILTER`, `JOIN`, `GROUP_BY`, `CONDITIONAL`) tại [lineage-cot.md](../chat-luong/lineage-cot.md). Thay đổi nguy hiểm nhất là hệ thống thanh toán đổi `so_tien` sang đơn vị `nghin_VND` (làm tụt 1.000 lần `doanh_thu_theo_kenh.doanh_thu_vnd` dù kiểm kiểu dữ liệu vẫn xanh) và ứng dụng đổi chuỗi `trang_thai` (làm rơi chuyến qua cạnh `FILTER` ở bước 1 và gây train-serve skew ở bước 4).
- Hợp đồng với bên cung cấp: số ngày báo trước khi đổi kiểu hoặc đơn vị: Quy định tại [hop-dong-chat-luong.md](../chat-luong/hop-dong-chat-luong.md) — bên cung cấp phải báo trước **14 ngày** trước khi thay đổi kiểu, danh mục hoặc đơn vị; Trưởng khối Tài chính là người quyết định chặn pipeline khi vi phạm.
- Chi phí một lỗi theo quy tắc 1-10-100 (phòng ngừa, sửa, để lọt): Ví dụ lỗi 15 giao dịch ghi `nghin_VND` trong `thanh_toan_tuan48.csv` của CaseCo — (1) **Phòng ngừa (~1 triệu VND):** thêm validation cố định `don_vi = 'VND'` tại cổng thanh toán (2 giờ kỹ sư); (10) **Sửa sau khi vào kho (~10 triệu VND):** chạy `DQ-R12` chặn pipeline, khoanh vùng trong 2 giờ, đối soát 15 giao dịch với Kế toán và chạy lại backfill (~15 giờ công liên phòng ban); (100) **Để lọt tới quyết định (~100 triệu VND):** dashboard doanh thu kênh đối tác tụt giả, lãnh đạo cắt nhầm ngân sách marketing kênh đang sinh lời và mất uy tín đối soát với đối tác.
- Kết quả do trợ lý AI nháp được duyệt thế nào (skill caseco-dq-rule, caseco-dq-incident): Trợ lý AI chỉ đóng vai trò lập hồ sơ (qua script `profile.py`), nháp thẻ quy tắc gắn nhãn `(đề xuất)` và nháp 5-Why từ dữ kiện có thật; mọi ngưỡng số, mức sự cố, hành động chặn/cách ly và phân công Owner bắt buộc do con người và Owner nghiệp vụ trong [owners.md](../skills/caseco-dq-rule/references/owners.md) duyệt trước khi áp dụng.
- Nhịp rà quy tắc và ngưỡng: Rà soát hằng tuần sau mỗi sự cố mới (bổ sung quy tắc phòng ngừa từ mục `Quy tắc mới` trong `nhat-ky-su-co.md`) và rà soát định kỳ hằng quý giữa Owner nghiệp vụ, Steward và Data Engineering để điều chỉnh ngưỡng theo biến động kinh doanh (như chiến dịch khuyến mãi mới).

## Bảo vệ dữ liệu cá nhân

Điền ở Ngày 6.

## Vòng đời và lưu giữ

Điền ở Ngày 8.
