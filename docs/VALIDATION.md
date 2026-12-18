# Xác minh bản alpha

## Đã thực hiện

- Godot 4.5.1 chính thức được xác minh SHA-256; engine `DEFCCC78669E644861B4247626B01AE362CD9F23975EDF19C8BFD2EB1F6A1783`, export templates `1998AF37F1387684E2C211CDB483DAF492FC64DC6B12096BDDCDCA25B6910C86`.
- Import/compile toàn bộ script và xuất Windows x64 bằng export template release.
- Mở native executable, vào Deathmatch bằng nút Deploy, quan sát bot di chuyển, thao tác chuột bắn làm giảm magazine. Ảnh chụp từ viewport thật được lưu trong `docs/screenshots`.
- 29 integration checks thành công: health/armor, headshot, weapon definitions, thống kê, NavMesh/LOS, spawn 10/20 bot, score, respawn, magazine/reload, round reset, grenade effects, hitscan lên hitbox thật, AI di chuyển/bắn tiêu đạn thật, Escape/R logical key events, bot đặt/gỡ bom và graphics presets.
- Benchmark chuẩn native A đã chạy trên RTX 3060 với Vulkan/Forward+, 10 giây warmup + hơn 60 giây capture, xuất JSON và CSV. Các bài tiếp theo của suite đang được xác minh trong phiên triển khai; kết quả sau cùng sẽ được bổ sung trước khi bàn giao.

Các test không thay thế kiểm thử người chơi lâu dài. Mức độ hoàn thiện hình ảnh và các giới hạn khác được ghi riêng trong `KNOWN_ISSUES.md`.

## Cách tái chạy

`tools/test.ps1` kiểm tra cả exit code và file self-test vừa sinh để không nhầm report cũ thành thành công. `tests/verify-reports.mjs` tính lại average FPS, 1%/0.1% low từ raw frame samples, kiểm tra bot count, thời lượng, file CSV, GPU N/A và CPU range.

Không sử dụng screenshot FPS tức thời làm điểm benchmark. Không tạo số GPU utilization hoặc dữ liệu mẫu giả.
