-- Quy tắc chất lượng chạy được · CaseCo · Cá nhân NguyenQuangDao
-- Mốc: trước buổi Ngày 5. Chạy thử: python3 -m labkit --chay-luat
--
-- Quy ước (handout 10):
--   * Mỗi quy tắc mở đầu bằng MỘT dòng tiêu đề:  -- DQ-R01 | Chiều | bang.cot
--     Chiều là một trong: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ (và "Hợp lý" nếu cần).
--     Mã và chiều phải trùng thẻ trong quy-tac-cde.md.
--   * Sau tiêu đề là đúng MỘT câu SELECT (hoặc WITH ... SELECT) trả về MỘT số: số dòng vi phạm.
--   * Bảng có sẵn: chuyen_di, thanh_toan (tên cột như file CSV, ô trống là NULL).
--     gia_cuoc_vnd và so_tien là số nguyên; thời điểm là chữ 'YYYY-MM-DD HH:MM'.
--   * :ngay_trich là thời điểm trích dữ liệu ('2026-11-30 06:00'), dùng cho chiều Kịp thời.
--   * Chỉ đọc. Câu INSERT, UPDATE, DELETE, CREATE bị chặn.
--   * Quy tắc phải bắt LOẠI lỗi, không bắt từng mã chuyến.

-- DQ-R01 | Đầy đủ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(trang_thai), ' ', '_') = 'hoan_thanh'
  AND gia_cuoc_vnd IS NULL;

-- DQ-R02 | Hợp lệ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*)
FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL
  AND gia_cuoc_vnd < 0;

-- DQ-R03 | Chính xác | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(trang_thai), ' ', '_') = 'hoan_thanh'
  AND gia_cuoc_vnd IS NOT NULL
  AND (
    (gia_cuoc_vnd > 0 AND gia_cuoc_vnd < 5000)
    OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = ''))
  );

-- DQ-R04 | Hợp lệ | chuyen_di.trang_thai
SELECT COUNT(*)
FROM chuyen_di
WHERE trang_thai IS NULL
   OR trang_thai NOT IN ('hoan_thanh', 'huy');

-- DQ-R05 | Nhất quán | chuyen_di.trang_thai
SELECT COUNT(*)
FROM chuyen_di AS c
WHERE EXISTS (
    SELECT 1
    FROM thanh_toan AS t
    WHERE t.chuyen_id = c.chuyen_id
      AND t.trang_thai = 'thanh_cong'
)
  AND (c.trang_thai IS NULL OR c.trang_thai <> 'hoan_thanh');

-- DQ-R06 | Đầy đủ | chuyen_di.tai_xe_id
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(trang_thai), ' ', '_') = 'hoan_thanh'
  AND (tai_xe_id IS NULL OR TRIM(tai_xe_id) = '');

-- DQ-R07 | Duy nhất | chuyen_di.tai_xe_id
SELECT COUNT(*)
FROM chuyen_di
WHERE tai_xe_id IS NOT NULL
  AND TRIM(tai_xe_id) <> ''
  AND NOT (tai_xe_id GLOB 'TX[0-9][0-9][0-9][0-9]');

-- DQ-R08 | Duy nhất | chuyen_di.chuyen_id
SELECT COALESCE(SUM(n - 1), 0)
FROM (
    SELECT COUNT(*) AS n
    FROM chuyen_di
    GROUP BY chuyen_id
    HAVING COUNT(*) > 1
);

-- DQ-R09 | Hợp lệ | chuyen_di.kenh
SELECT COUNT(*)
FROM chuyen_di
WHERE kenh IS NULL
   OR kenh NOT IN ('ung_dung', 'doi_tac', 'doanh_nghiep');

-- DQ-R10 | Kịp thời | chuyen_di.ghi_nhan_luc
SELECT COUNT(*)
FROM chuyen_di
WHERE ghi_nhan_luc IS NOT NULL
  AND COALESCE(ket_thuc_luc, dat_luc) IS NOT NULL
  AND (julianday(ghi_nhan_luc) - julianday(COALESCE(ket_thuc_luc, dat_luc))) * 24.0 > 2.0;

-- DQ-R11 | Hợp lệ | chuyen_di.ket_thuc_luc
SELECT COUNT(*)
FROM chuyen_di
WHERE ket_thuc_luc IS NOT NULL
  AND datetime(ket_thuc_luc) > datetime(:ngay_trich);

-- DQ-R12 | Hợp lệ | thanh_toan.don_vi
SELECT COUNT(*)
FROM thanh_toan
WHERE don_vi IS NULL
   OR don_vi <> 'VND';

-- DQ-R13 | Nhất quán | thanh_toan.so_tien
WITH cd_dedup AS (
    SELECT chuyen_id, MIN(gia_cuoc_vnd) AS gia_cuoc_vnd
    FROM chuyen_di
    WHERE gia_cuoc_vnd IS NOT NULL
    GROUP BY chuyen_id
)
SELECT COUNT(*)
FROM thanh_toan AS t
JOIN cd_dedup AS c
  ON c.chuyen_id = t.chuyen_id
WHERE t.trang_thai = 'thanh_cong'
  AND t.don_vi = 'VND'
  AND t.so_tien IS NOT NULL
  AND c.gia_cuoc_vnd >= 5000
  AND ABS(t.so_tien - c.gia_cuoc_vnd) > 1000;

-- DQ-R14 | Kịp thời | thanh_toan.thoi_diem
SELECT COUNT(*)
FROM thanh_toan
WHERE thoi_diem IS NOT NULL
  AND datetime(thoi_diem) > datetime(:ngay_trich);

-- DQ-R15 | Nhất quán | chuyen_di.ket_thuc_luc
SELECT COUNT(*)
FROM chuyen_di
WHERE dat_luc IS NOT NULL
  AND ket_thuc_luc IS NOT NULL
  AND datetime(ket_thuc_luc) < datetime(dat_luc);
