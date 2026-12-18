# Tactical Strike

Game FPS chiến thuật offline trên Windows, kèm phòng đo hiệu năng A–G. Mã nguồn triển khai bằng **Godot 4.5.1 / GDScript**, vì môi trường phát triển không có Unity 6 hoặc .NET SDK. Đây là bản alpha chơi được; không phải dự án Unity, không sử dụng tài sản Counter-Strike.

![Gameplay](docs/screenshots/02-gameplay.png)

## Chạy game

Bản đã build nằm trong `build/` ở máy phát triển:

```powershell
.\build\TacticalStrike.exe
```

Giữ `TacticalStrike.exe`, `TacticalStrike.pck` và `memory-sampler.ps1` cùng thư mục. Chơi game không cần cài Godot, Node, Unity hay .NET. PowerShell có sẵn trên Windows được dùng cho sampler RAM/CPU; nếu sampler không chạy thì các chỉ số đó để trống.

Mặc định dùng Vulkan / Forward+. Máy không hỗ trợ có thể dùng:

```powershell
.\build\TacticalStrike.exe --rendering-method gl_compatibility
```

Compatibility không có SSAO/SSR của Forward+; không so sánh điểm giữa hai renderer như cùng một cấu hình.

## Có gì trong bản này

- Một bản đồ gốc **Sirocco Terminal**, có hai spawn, Mid, Long/Short A, khu A/B, đường hầm B, connector, vật chắn, cầu thang và sàn bảo trì.
- Điều khiển FPS có tăng/giảm tốc, nhảy, đi chậm/chạy nhanh, ngồi, va chạm, FOV và độ nhạy.
- AK-47, M4A1-S, AWP, Desert Eagle: raycast thực, hitbox đầu/thân/chân, giáp, recoil, spread, đạn/dự trữ, nạp đạn, scope, đổi súng, inspect.
- Smoke, Flashbang, HE, Molotov: ném/bật nảy; khói cản tầm nhìn AI; flash theo góc nhìn/khoảng cách; HE có kiểm tra che chắn; lửa gây sát thương theo thời gian.
- Bot FSM, NavMesh nền đất, tầm nhìn có vật cản, trí nhớ ngắn, độ trễ phản ứng, độ tản đạn theo độ khó, tìm chỗ nấp, nạp đạn và thông tin đồng đội ở gần. Chọn 5/10/20 bot.
- Deathmatch, Bomb Defusal và Practice; radar đồng đội, kill feed, scoreboard, mua súng/tiếp tế, pause, cài đặt lưu lại.
- Vật liệu PBR tạo bằng mã, ánh sáng/bóng thực, SSAO/SSR ở Forward+, particle effects, vết đạn, vỏ đạn và âm thanh tổng hợp có định vị 3D.
- Benchmark A–G, 4 preset, frame-time graph, so sánh lượt chạy, xuất JSON + CSV từng frame. Chỉ số không đo được được ghi `null`.

## Điều khiển

| Phím | Thao tác |
|---|---|
| WASD / chuột | Di chuyển / nhìn |
| Chuột trái / phải | Bắn / ngắm; AWP có scope |
| Space / Ctrl | Nhảy / ngồi |
| Shift | Đi chậm; bật tùy chọn để chuyển sang chạy nhanh |
| R / F | Nạp đạn / inspect |
| 1 / 2 / 3 | Súng chính / Desert Eagle / AWP |
| G / X | Ném / chọn loại lựu đạn |
| E giữ | Đặt bom 3 giây ở A/B; gỡ bom 5 giây ở gần bom |
| B | Mua súng, tiếp tế; tùy chọn Practice |
| Tab / Esc | Scoreboard / pause |
| F6 / F12 | Thêm bot trong Practice / chụp ảnh |

Deathmatch hồi sinh sau 3 giây. Bomb Defusal không hồi sinh trong vòng; thời gian vòng 120 giây, bom 40 giây. Cả đội tấn công đều có thể đặt bom; đây là luật đơn giản hóa. Practice cho phép đạn vô hạn và mua súng miễn phí.

## Build lại từ mã nguồn

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\bootstrap.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
```

Bootstrap tải engine và templates **chính thức, ghim 4.5.1**, kiểm tra SHA-256, chỉ giải nén Windows x64 runtime từ template archive. Archive templates đa nền tảng khoảng 1.36 GB. Các file tải xuống không được commit. Có thể dùng Godot 4.5.1 đã cài để mở `project.godot` và chạy F6/F5; build script sử dụng engine portable trong `tools/godot`.

## Kiểm tra và benchmark

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\test.ps1
.\build\TacticalStrike.exe -- --benchmark-suite
.\build\TacticalStrike.exe -- --benchmark-static
# Kiểm tra luồng nhanh, không tạo điểm benchmark chính thức:
.\build\TacticalStrike.exe -- --benchmark-suite --quick-benchmark
node .\tests\verify-reports.mjs .\build\reports
```

Chạy bình thường: chọn **Performance Lab → Run selected / Run complete suite**. Mỗi bài chuẩn làm nóng 10 giây và đo ít nhất 60 giây. Suite 7 bài mất khoảng 8 phút 10 giây cộng thời gian khởi tạo. V-Sync được tắt trong lượt đo rồi khôi phục. Báo cáo nằm trong `build/reports`; ảnh F12 trong `build/screenshots`.

Xem [phương pháp benchmark](docs/BENCHMARK.md), [kiến trúc](docs/ARCHITECTURE.md), [phạm vi và giới hạn](docs/KNOWN_ISSUES.md), [kết quả xác minh](docs/VALIDATION.md).

## Tài sản và phụ thuộc

Toàn bộ bản đồ, mesh súng/bot, vật liệu, animation và âm thanh trong dự án được tạo bằng mã nguồn của dự án. Không tải hay đóng gói asset Counter-Strike. Font lấy từ font hệ thống Windows khi chạy, không phân phối font của Microsoft. Runtime Godot được phân phối theo MIT; xem `docs/GODOT_LICENSE.txt` và [Godot license](https://godotengine.org/license/).
