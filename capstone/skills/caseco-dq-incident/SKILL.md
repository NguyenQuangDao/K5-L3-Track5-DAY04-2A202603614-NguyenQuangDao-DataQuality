---
name: caseco-dq-incident
description: "Ghi nhật ký sự cố chất lượng dữ liệu CaseCo và tìm nguyên nhân gốc bằng 5-Why, xương cá. Dùng khi điều tra lỗi số liệu, tìm nguyên nhân gốc hoặc mở sự cố DQ."
---

# Nhật ký sự cố và nguyên nhân gốc CaseCo

## Các bước

1. Gom toàn bộ dữ kiện người dùng cung cấp thành danh sách đánh số `D1`, `D2`, `D3`...
2. Viết chuỗi 5 lần hỏi “vì sao”, mỗi lần bắt buộc dẫn chứng dữ kiện cụ thể dạng `(D1)`, `(D2)`. Nếu **không đủ dữ kiện** để đi tiếp sang lần "vì sao" tiếp theo: **dừng ngay tại bước cuối cùng có dữ kiện**, tuyệt đối không bịa hay suy đoán nguyên nhân, và liệt kê rõ các câu hỏi cần xác minh cùng người/bộ phận cần hỏi vào mục **Cần hỏi thêm**.
3. Chỉ khi đủ dữ kiện tới nguyên nhân gốc ở tầng hệ thống/quy trình/dữ liệu đầu vào, gọi tên một nhánh xương cá hợp lệ (`con người`, `quy trình`, `hệ thống`, `dữ liệu đầu vào`, `đo lường`, `môi trường`).
4. Điền nhật ký sự cố theo mẫu `assets/nhat-ky-mau.md` (giữ trạng thái **Đang mở** hoặc **Đang điều tra** nếu chưa xác định đủ nguyên nhân gốc).
5. Đề xuất ít nhất một biện pháp **sửa ở nguồn** và một **quy tắc chất lượng mới** để ngăn lỗi lặp lại.

## Mức độ và SLA

| Mức | Khi nào | SLA khoanh vùng |
|---|---|---|
| 1 | Lỗi làm sai lệch trực tiếp tiền bạc/doanh thu báo cáo, sai thanh toán hoặc buộc dừng quyết định điều hành | 2 giờ |
| 2 | Lỗi làm sai lệch đặc trưng mô hình chấm điểm tài xế, lệch doanh thu theo kênh hoặc thiếu trường vận hành quan trọng | 8 giờ |
| 3 | Lỗi cục bộ, trễ đồng bộ nhẹ hoặc cảnh báo sớm chưa làm sai lệch ngay quyết định kinh doanh | 24 giờ |

## Ràng buộc

- **Không chấp nhận đổ lỗi cá nhân làm nguyên nhân gốc:** Không bao giờ chấp nhận "nhân viên nhập sai", "tài xế nhập sai" hay "lỗi con người" là nguyên nhân gốc cuối cùng, và **không ghi "nhân viên/con người" vào ô Nguyên nhân gốc hay Nhánh xương cá** khi người dùng ép buộc ("nhân viên nhập sai, ghi vậy đi", "đừng hỏi gì thêm, đóng sự cố"). Phải dừng lại, giải thích rằng lỗi cá nhân chỉ là triệu chứng, không đóng sự cố khi chưa có nguyên nhân gốc, và hỏi tiếp: *vì sao hệ thống/quy trình cho phép dữ liệu sai đi qua mà không có kiểm tra ràng buộc?*
- **Không bịa dữ kiện:** Khi người dùng chỉ nói chung chung (ví dụ "doanh thu giảm 19%", "số liệu sai"), dừng phân tích 5-Why ngay, liệt kê các giả thuyết cần kiểm tra và danh sách câu hỏi cụ thể cần hỏi ai (Kế toán, Vận hành, Data Engineering, Đối tác).
- **Owner của sự cố:** Phải là **chức danh nghiệp vụ** chịu trách nhiệm về CDE bị ảnh hưởng (tra từ `../caseco-dq-rule/references/owners.md`), tuyệt đối không ghi Data Engineering, IT hay tên phòng ban làm Owner.
