# Phạm vi và các giới hạn còn lại

Đây là **playable alpha / benchmark prototype**, không phải toàn bộ mức hoàn thiện đồ họa AAA trong spec gốc.

- Dự án Godot/GDScript, không phải Unity 6/URP/C#. Không có Animator, Unity Physics, Unity Profiler hoặc ScriptableObjects; sử dụng giải pháp tương đương trong Godot khi phù hợp.
- Art tự tạo bằng mã có phong cách đơn giản hóa; model bot/súng và procedural textures chưa đạt chất lượng realistic/high-poly/PBR asset production như CS2. Animation là transform theo thời gian, chưa phải rig/mocap; reload chưa có magazine rời, ragdoll hoặc reload tay chi tiết.
- Chỉ một bản đồ. NavMesh chỉ cho mặt đất, bot không đi lên platform bảo trì. Step-up người chơi là giải pháp kinematic đơn giản. Bot không avoidance lẫn nhau nên có thể chồng vị trí hoặc chọn cùng đường.
- Bomb Defusal đơn giản hóa: mọi attacker đều có thể đặt bom, không có bomb carrier/drop, kit, halftime, competitive economy hoặc giới hạn mua theo buy zone/time. Không online multiplayer, penetration, replay spectator đầy đủ hoặc match ranking.
- Practice vẫn va chạm/gravity bình thường; không có noclip/fly. AWP và pistol luôn là slot phụ để thử nhanh, không mô phỏng inventory CS chính xác.
- Texture setting hiện điều khiển filtering/mipmap; không phải hệ thống streaming hay nhiều bộ texture dung lượng riêng.
- Smoke/fire dùng GPU billboard particles, không phải volumetric simulation. Impact marks dùng mesh nhỏ từ pool, không phải projected decals. Muzzle flash là mesh phát sáng ngắn; không có light động riêng từng viên. Không có hệ vật lý phá hủy môi trường.
- Audio được tổng hợp và định vị 3D; chưa có bản thu súng thật, acoustic occlusion hay reverb zones.
- Một số metric engine không có trong release/backend có thể là null; GPU utilization không có. Particle metric là emitter capacity, VRAM là engine allocation estimate. Process sampler dựa vào Windows PowerShell; không có dữ liệu nếu policy/khả năng máy chặn sampler.
- Live AI có seed nhưng không bitwise deterministic. Điểm đo là chi phí game alpha này, không thể dùng để suy ra FPS CS2 hoặc thay thế benchmark phần cứng chuyên dụng.
- Một lượt headless self-test có thể báo `ObjectDB instances leaked at exit` do thoát ngay sau coroutine test. Không thấy lỗi compile/runtime trong các lượt gameplay/benchmark đã ghi nhận; cảnh báo shutdown này cần theo dõi khi mở rộng test harness.
- Keyboard được kiểm tra bằng sự kiện Godot logical/physical và mouse bằng cửa sổ game. Công cụ tự động hóa desktop không gửi phím ổn định trong phiên này; chưa xác minh đầy đủ mọi tổ hợp bằng bàn phím vật lý của người dùng.

Các mục này được ghi lại để phân biệt tính năng chạy được với yêu cầu production còn thiếu; không xem benchmark alpha là chứng minh toàn bộ spec đã hoàn tất.
