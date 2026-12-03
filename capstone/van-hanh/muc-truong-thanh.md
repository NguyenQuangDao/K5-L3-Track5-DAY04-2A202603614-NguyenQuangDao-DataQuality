# Mức trưởng thành governance của CaseCo · Cá nhân NguyenQuangDao

> Chép điểm nhóm đã chấm ở Ngày 2 rồi cập nhật dòng **Chất lượng dữ liệu** theo [handout 10](../../docs/handouts/10-lineage-va-quy-tac-sql.md). Điểm 1–5. Mọi điểm từ 2 trở lên phải có bằng chứng là **đường dẫn tới một file trong repo** ("cho tôi xem"). Ngày 4 kiểm bằng chứng của dòng Chất lượng dữ liệu trong repo này (mốc --ngay-5); các dòng khác ghi đường dẫn ở repo Ngày 2 hoặc Ngày 3.

| Chiều | Điểm (1–5) | Bằng chứng (đường dẫn file) | Bước tiếp theo |
|---|---|---|---|
| Vai trò | 2 | `capstone/skills/caseco-dq-rule/references/owners.md` | Hoàn thiện bảng RACI đầy đủ và đưa vào Charter ở Ngày 12 |
| Cơ quan và quyết định | 2 | `capstone/van-hanh/charter-v0.md` | Chốt lịch họp hội đồng quản trị dữ liệu định kỳ hằng quý |
| Chính sách và tiêu chuẩn | 2 | `capstone/chat-luong/hop-dong-chat-luong.md` | Mở rộng hợp đồng dữ liệu sang toàn bộ các bảng nguồn khác |
| Metadata và glossary | 2 | `capstone/chat-luong/lineage-cot.md` | Đồng bộ danh mục thuật ngữ Ngày 3 vào Charter và gắn tự động với pipeline |
| Chất lượng dữ liệu | 4 | `capstone/chat-luong/dq_rules.sql`, `capstone/chat-luong/sla.csv`, `ngay-04/nhat-ky-su-co.md`, `capstone/chat-luong/lineage-cot.md`, `capstone/chat-luong/hop-dong-chat-luong.md` | Tự động hóa chạy `dq_rules.sql` hằng ngày trong CI/orchestrator và theo dõi xu hướng giảm số sự cố theo tháng để đạt mức 5 |
| Bảo vệ dữ liệu cá nhân | 1 | Chưa có (sẽ triển khai ở Ngày 6) | Phân loại PII và thiết lập chính sách che dữ liệu ở Ngày 6 |

Chiều nhóm muốn nâng trước khi hết khóa, và vì sao: Ưu tiên nâng **Chất lượng dữ liệu** lên mức 5 (tự động hóa chạy quy tắc hằng ngày và đo xu hướng giảm sự cố) và **Bảo vệ dữ liệu cá nhân** lên mức 3, vì dữ liệu chuyến đi và thanh toán ảnh hưởng trực tiếp tới doanh thu, thưởng tài xế và tuân thủ pháp lý bảo vệ dữ liệu cá nhân.
