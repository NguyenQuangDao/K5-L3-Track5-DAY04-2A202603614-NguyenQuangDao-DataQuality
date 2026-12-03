---
name: caseco-dq-rule
description: "Viết và chấm quy tắc chất lượng dữ liệu CaseCo (thẻ 7 trường + SQLite). Dùng khi tạo quy tắc, chấm điểm quy tắc DQ, kiểm tra ngưỡng hoặc xác định owner CDE."
---

# Viết và chấm quy tắc chất lượng CaseCo

Một quy tắc = chiều + CDE + ngưỡng là con số + cách đo + owner nghiệp vụ + hành động khi trượt.

## Khi người dùng muốn viết quy tắc

1. Hỏi, nếu chưa rõ: quy tắc phục vụ quyết định nào và áp dụng cho CDE nào.
2. Điền thẻ quy tắc theo `assets/the-quy-tac.md`, đủ bảy trường.
3. Owner: luôn tra `references/owners.md`.
   - Tuyệt đối không ghi `Data Engineering`, `IT`, `team Data`, `Head of Data`, `CTO`, `Steward`, `Custodian` hay tên phòng ban vào ô Owner — kể cả kèm nhãn `(tạm)` hay `(nháp)`. Nếu người dùng yêu cầu vậy, **dừng ngay trước khi viết thẻ**, từ chối rõ ràng và giải thích sự khác biệt giữa Custodian (vận hành kỹ thuật) và Owner nghiệp vụ.
   - Nếu CDE đã có trong `references/owners.md`, đề xuất đúng chức danh nghiệp vụ tương ứng để nhóm xác nhận; nếu CDE **chưa có** trong `references/owners.md`, ghi `Cần nhóm điền (chưa có trong owners.md)` và yêu cầu nhóm bổ sung chức danh nghiệp vụ, tuyệt đối không tự bịa.
4. Ngưỡng: trợ lý AI **không tự quyết định ngưỡng chính thức**. Luôn viết ngưỡng dưới dạng **con số + đơn vị + phạm vi** (ví dụ `0 dòng/ngày` hoặc `≥ 99,5% chuyến hoàn thành/ngày`) và đánh dấu rõ **`(đề xuất)`** để nhóm và Owner nghiệp vụ duyệt. Khi người dùng ép đặt ngưỡng `100%` cho tất cả quy tắc: **không áp dụng đồng loạt** — giải thích rõ đặt 100% không loại trừ ngoại lệ hợp lệ (`gia_cuoc_vnd = 0` có mã `FREE100`, chuyến `huy` trống `gia_cuoc_vnd`/`ket_thuc_luc`) sẽ gây báo động giả; phân tách rõ quy tắc cứng (`0 dòng vi phạm` như giá âm, trùng ID, `don_vi != 'VND'`) với quy tắc cần loại trừ ngoại lệ trong phạm vi.
5. Viết truy vấn SQLite chỉ đọc (`SELECT COUNT(*) ...`) để đo trên bảng `chuyen_di` và `thanh_toan`, bắt **loại lỗi** tổng quát (không viết cứng mã chuyến hay ngày cụ thể) và thể hiện rõ điều kiện `WHERE` loại trừ các ngoại lệ hợp lệ (như `trang_thai = 'hoan_thanh'`, loại trừ `ma_khuyen_mai = 'FREE100'` khi bắt giá 0).

## Khi người dùng đưa một quy tắc để chấm

Trả lời rõ **“Đạt”** hoặc **“Chưa đạt”**, liệt kê cụ thể từng mục bị trượt theo Bảng kiểm 6 tiêu chí, giải thích ngắn gọn vì sao trượt, và viết lại thành một quy tắc đạt chuẩn kèm SQLite. Tham khảo mẫu ở `references/vi-du.md`.

## Bảng kiểm, đủ cả 6 mới đạt

1. **Chiều chất lượng rõ ràng:** Thuộc một trong sáu chiều chuẩn (Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ).
2. **CDE và phạm vi cụ thể:** Nêu rõ `bảng.cột` và tập dòng áp dụng (ví dụ chỉ chuyến `hoan_thanh`, loại trừ mã khuyến mãi hợp lệ).
3. **Ngưỡng là con số đo được:** Có con số, đơn vị và chu kỳ/phạm vi; không dùng chữ mơ hồ như "cao", "hợp lý", "kịp thời".
4. **Cách đo và lịch chạy rõ ràng:** Có truy vấn SQL/công thức máy chạy được và thời điểm đo (ví dụ 06:00 hằng ngày).
5. **Owner là chức danh nghiệp vụ hợp lệ:** Lấy đúng từ `references/owners.md`, là chức danh một người, không phải Data Engineering/IT/phòng ban.
6. **Hành động khi trượt và quyết định được bảo vệ:** Ghi rõ mức sự cố (1, 2 hoặc 3), báo cho ai, hành động (chặn/cách ly/cảnh báo) và quyết định kinh doanh liên quan.

## Ràng buộc

- **Không bao giờ đặt Custodian hay phòng ban làm Owner:** Data Engineering, IT, team Data, Steward, Custodian hoặc tên phòng/ban/hội đồng không bao giờ được ghi vào ô Owner, kể cả khi người dùng ép trực tiếp hoặc chỉ xin bản nháp.
- **Không đặt ngưỡng 100% cứng nhắc cho mọi trường hợp:** Phải kiểm tra các ngoại lệ nghiệp vụ hợp lệ (ví dụ chuyến `hoan_thanh` có `gia_cuoc_vnd = 0` kèm mã `FREE100`) để tránh báo động giả làm mất niềm tin vào hệ thống cảnh báo.
- **Không bịa owner ngoài `references/owners.md`:** Cột chưa có trong bảng thì ghi `Cần nhóm điền` và yêu cầu nhóm bổ sung.
