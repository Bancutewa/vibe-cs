# Phương pháp benchmark

## Kịch bản

| ID | Tải đo |
|---|---|
| A | Camera tĩnh, bản đồ và render, không bot |
| B | Camera theo tuyến định sẵn 60 giây, không bot |
| C | Tuyến camera + 10 bot đang mô phỏng |
| D | Tuyến camera + 20 bot đang mô phỏng |
| E | Camera nhìn khu FX, khói/nổ/lửa tạo theo lịch |
| F | 20 bot giao chiến + khói/nổ/lửa |
| G | 20 bot + FX, Ultra, shadow 4096, MSAA 8×, scale 1.0 |

Các bài C/D/F/G dùng cùng loại live AI, không thay bằng animation giả. NavMesh được tạo từ footprint va chạm. Camera, seed `42073`, cấu hình bot và lịch tạo FX được cố định. Đây không phải mô phỏng bitwise deterministic: lịch chạy engine, sai số vật lý và kết quả AI có thể khác giữa các máy/lượt.

## Đo và xuất

- Khởi tạo → chờ 5 render frame ổn định → warmup 10 giây → lấy mẫu ít nhất 60 giây. Không đưa warmup vào điểm số.
- Frame time là chênh lệch đồng hồ monotonic `Time.get_ticks_usec()` giữa các callback render/process, bao gồm frame pacing và lịch hệ điều hành. Không dùng `delta` có thể bị engine clamp khi hitch, và không gọi đây là GPU timer. Thời gian capture tích lũy riêng, bảo đảm ít nhất 60 giây sau warmup.
- FPS trung bình = số frame / tổng số giây đã đo.
- Minimum FPS = 1000 / frame time lớn nhất (ms).
- 1% low = 1000 / trung bình frame time của `ceil(N × 0.01)` frame chậm nhất. 0.1% low tương tự với `0.001`. Không lấy trung bình FPS tức thời.
- Có mean frame, p99, max frame và raw samples để tính lại.
- CPU main process / physics / navigation lấy từ Performance monitor; CPU render và GPU render lấy từ RenderingServer khi backend hỗ trợ. Main process monitor không phải một phép đo độc lập của tổng CPU utilization.
- Windows sampler lấy working set và TotalProcessorTime của đúng PID mỗi giây. CPU % được chia cho số logical core; đây là mức dùng CPU toàn tiến trình, không phải % của core nóng nhất. Sampler là tiến trình riêng nên có chi phí nhỏ đối với hệ thống.
- RAM là process working set, không phải toàn bộ bộ nhớ hệ thống. Bộ nhớ video là ước lượng allocation của renderer nếu được engine cung cấp, không phải phép đo toàn bộ dedicated VRAM residency.
- GPU utilization không được triển khai và luôn `null`. Các timer hoặc monitor trả 0 vì không được hỗ trợ cũng ghi `null`, không suy ra từ FPS.
- Số particle là **configured capacity của các emitter đang sống**, không phải phép đếm chính xác hạt đang sống. Ghi tên rõ `active_particle_capacity`.
- Active GameObjects được ánh xạ sang `active_nodes` của Godot. Không gọi đó là Unity GameObjects.
- Draw calls và primitives/triangles là số engine báo cáo trong frame, có thể gồm các pass bóng. Không phải riêng số triangle duy nhất của asset.

Mỗi bài có `run-*.json` chứa metadata, settings, phương pháp, summary và raw samples; `run-*.csv` chứa một dòng mỗi frame. Giá trị không có là `null` trong JSON / ô trống trong CSV. File ghi lỗi sẽ báo lỗi và không hiển thị điểm thành công.

Độ phân giải lấy từ kích thước ảnh readback thực sau khi đã kết thúc capture; lần readback này không được đưa vào FPS. Đồng thời ghi kích thước window, FOV camera thực và physics tick rate. Godot 4.5 có [lỗi ViewportTexture size khi canvas stretch](https://github.com/godotengine/godot/issues/110922), nên không dùng riêng `get_visible_rect()` hoặc `ViewportTexture.get_size()` để khẳng định số pixel.

`official=true` chỉ khi chạy runtime Windows/export template, có renderer và đủ thời lượng chuẩn. Các lượt `--quick-benchmark` dùng 1 + 3 giây và có `validation_only=true`. Headless và engine/editor portable không phải lượt chính thức. Kết quả máy ảo, cửa sổ mất focus, thay đổi tải nền, nhiệt độ và power limit đều có thể ảnh hưởng kết quả; metadata không thể tự chứng minh các điều kiện đó giống nhau.

## Preset và so sánh

| Preset | Shadow | MSAA | Scale | FX emitter amount |
|---|---:|---:|---:|---:|
| Low | Off | Off | 0.70 | 24 |
| Medium | 1024 | 2× | 0.85 | 64 |
| High | 2048 | 4× | 1.00 | 110 |
| Ultra | 4096 | 8× | 1.00 | 180 |

Shadow, MSAA và scale có thể chỉnh riêng; metadata ghi giá trị thực. SSAO/SSR chỉ có Forward+; G bật cấu hình cao nhất đã triển khai. Cùng preset ở hai renderer khác nhau không phải cùng workload. Dashboard chỉ hiển thị chênh lệch với lượt cùng kịch bản, đồng thời ghi rõ cấu hình có khác nhau không; không xem các lượt khác cấu hình là A/B công bằng.

Để so sánh phần cứng: cố định renderer, độ phân giải cửa sổ, preset và các thiết lập riêng; đóng ứng dụng nặng; cắm nguồn; lặp 3 lượt, dùng median của FPS trung bình, báo cả 1% low. Game không tự động tắt chương trình hay thay đổi power plan của Windows.
