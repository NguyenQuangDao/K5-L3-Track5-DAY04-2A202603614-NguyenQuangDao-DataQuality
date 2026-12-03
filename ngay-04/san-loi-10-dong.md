# Phiếu săn lỗi · 10 dòng · Chu trình 1 · Cá nhân NguyenQuangDao

> File: `du-lieu/chuyen_di_10_dong.csv`. Làm theo cặp trong 8 phút, rồi đổi phiếu với cặp bên cạnh để chấm chéo.
> Mỗi dòng ghi đúng một trong ba chữ: **Lỗi** (chắc chắn sai theo một quy tắc đã biết), **Nghi vấn** (bất thường, cần nghiệp vụ xác nhận), **Sạch**.
> Dòng Lỗi hoặc Nghi vấn ghi một trong sáu chiều: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ. Bằng chứng là cột và giá trị cụ thể, không viết "trông lạ".
> Cột "Phe thấy đau nhất" ghi Marketing, Tài chính hoặc Data Science: lỗi này làm hỏng quyết định của ai.

| Dòng | Chuyến | Lỗi hay nghi vấn | Chiều | Bằng chứng | Phe thấy đau nhất |
|---|---|---|---|---|---|
| 1 | CX1001 | Sạch | — | Đầy đủ các cột, `kenh=ung_dung`, `trang_thai=hoan_thanh`, `dat_luc=08:02 < ket_thuc_luc=08:31 < ghi_nhan_luc=08:32`, `gia_cuoc_vnd=64000` hợp lệ | — |
| 2 | CX1002 | Lỗi | Đầy đủ | `trang_thai=hoan_thanh` nhưng `gia_cuoc_vnd` bị trống (NULL) | Tài chính |
| 3 | CX1003 | Lỗi | Hợp lệ | `kenh='Doi tac'` sai định dạng, nằm ngoài danh sách hợp lệ (`ung_dung`, `doi_tac`, `doanh_nghiep`) | Marketing |
| 4 | CX1004 | Lỗi | Nhất quán | `ket_thuc_luc='2026-11-22 08:05'` sớm hơn `dat_luc='2026-11-22 08:20'` (kết thúc trước lúc đặt 15 phút) | Data Science |
| 5 | CX1005 | Lỗi | Kịp thời | `ghi_nhan_luc='2026-11-25 10:15'` trễ 73,2 giờ so với `ket_thuc_luc='2026-11-22 09:01'` (vượt ngưỡng 2 giờ) | Tài chính |
| 6 | CX1005 | Lỗi | Duy nhất | `chuyen_id='CX1005'` trùng lặp với dòng 5 (cùng `tai_xe_id=TX0044`, `dat_luc`, `ket_thuc_luc`, `gia_cuoc_vnd=112000`) | Tài chính |
| 7 | CX1007 | Nghi vấn | Chính xác | `gia_cuoc_vnd=47` quá nhỏ cho chuyến 22 phút (nghi nhập theo nghìn VND thay vì VND, cần nghiệp vụ xác nhận) | Tài chính |
| 8 | CX1008 | Lỗi | Duy nhất | `tai_xe_id='TX0023-B'` sai mẫu chuẩn `TX` + 4 chữ số, hậu tố `-B` thể hiện tài xế bị đăng ký hai lần | Data Science |
| 9 | CX1009 | Lỗi | Hợp lệ | `ket_thuc_luc='2026-12-22 09:05'` ở tương lai (sau `dat_luc` và `ghi_nhan_luc='2026-11-22 09:06'` đúng 1 tháng) | Data Science |
| 10 | CX1010 | Lỗi | Hợp lệ | `gia_cuoc_vnd=-45000` là giá trị âm không hợp lệ cho chuyến `hoan_thanh` | Tài chính |

**Cặp chấm chéo là:** Tự đối chiếu với `bo-thuc-hanh/bo-sung/scripts/profile.py` (làm bài cá nhân)
**Một dòng hai cặp ghi khác nhau, và nhóm chốt thế nào:** Dòng 7 (`CX1007`, `gia_cuoc_vnd=47`) ban đầu có thể phân loại là Lỗi Hợp lệ, nhưng chốt là **Nghi vấn · Chính xác** vì giá trị vẫn là số nguyên dương và cần đối chiếu với đối tác/nghiệp vụ để xác nhận có phải nhầm đơn vị nghìn đồng hay không.
