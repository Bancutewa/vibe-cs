# Xác minh bản alpha 0.1.0

- Godot 4.5.1 chính thức được kiểm tra SHA-256; engine và templates khớp hash ghim trong tools/bootstrap.ps1.
- Import, compile, export Windows x64 release thành công. 29/29 integration checks qua ở mã cuối, gồm hitscan vào body hitbox thật, AI bắn tiêu đạn, NavMesh, logical Escape/R, bot đặt/gỡ bom và graphics presets. Xem tests/self-test-result.json.
- Đã mở native executable, Deploy Deathmatch, quan sát bot đi lại và bắn bằng chuột làm giảm magazine. Screenshots lấy từ viewport thật. Công cụ desktop gửi phím không ổn định; không tuyên bố đã manual-test mọi phím vật lý.
- Bản đóng gói chạy cả A–G ở chế độ xác minh 1 giây warmup + 3 giây capture; tất cả kết thúc bình thường, có JSON/CSV và validation_only=true.
- Bản đóng gói chạy lại A chuẩn: 10 giây warmup + 60.000 giây capture; official=true, 37661 frame. Cả FPS trung bình và các low đã được tính lại độc lập từ raw samples, CSV có đúng số dòng.
- Một suite A–G đủ 10 + 60 giây cũng đã chạy hết ở build sơ bộ. Các report đó được lưu riêng dưới legacy-before-metadata-fix, vì trường resolution khi đó ghi kích thước canvas và chưa dùng đồng hồ monotonic. Không dùng điểm của các lượt này làm ví dụ hay điểm của bản cuối. Chưa chạy lại toàn bộ bảy bài 60 giây trên build cuối.
- Đã sửa việc JSON telemetry rỗng phát log lỗi, lưu raw history trong RAM, cảnh báo audio playback headless và Godot importer hiểu CSV benchmark thành translation asset.

## Lượt A chuẩn của bản bàn giao

| Mục | Giá trị |
|---|---|
| GPU | NVIDIA GeForce RTX 3060 |
| CPU | 12th Gen Intel(R) Core(TM) i5-12400F |
| Renderer | forward_plus |
| Ảnh render / window | 1440 × 810 / 1440 × 810 |
| FOV / preset / render scale | 90° / High / 1 |
| Average / 1% low / 0.1% low | 627.68 / 306.19 / 247.31 FPS |
| Mean / P99 frame time | 1.593 / 2.888 ms |
| GPU render time | 1.145 ms |
| Process RAM mean | 644.2 MB |
| GPU utilization | Không có; null |

Đây là phép đo workload alpha này trong phiên phát triển, không phải FPS CS2, không phải median ba lượt và không phải kết quả đã kiểm soát hoàn toàn tải nền. Không so sánh với các lượt khác renderer/resolution hoặc build sơ bộ.

## Tái chạy

Chạy tools/test.ps1; trong game chọn Performance Lab hoặc dùng -- --benchmark-suite. Dùng node tests/verify-reports.mjs build/reports --require-suite để kiểm tra dữ liệu. Pixel metadata lấy từ readback sau capture để tránh lỗi Godot 4.5 #110922. Xem BENCHMARK.md và KNOWN_ISSUES.md.
