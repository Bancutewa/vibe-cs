# Kiến trúc và quyết định triển khai

Engine: Godot 4.5.1, native Windows x64 export template, Vulkan Forward+ mặc định. GL Compatibility là phương án chạy thay thế. Không có Unity/.NET trên môi trường phát triển nên dùng phương án thay thế được spec cho phép.

| File | Trách nhiệm |
|---|---|
| `main.gd` | Vòng đời game, spawn, điểm, Deathmatch/Bomb/Practice, grenade gameplay, config |
| `player.gd` | CharacterBody3D, acceleration, gravity, crouch, step-up, input, camera |
| `weapon_data.gd` | Dữ liệu riêng 4 súng, damage/rpm/mag/recoil/reload/giá |
| `weapon_system.gd` | Magazine/reserve, raycast, recoil/spread, scope, animation viewmodel |
| `health.gd` | HP/armor, damage multiplier, không phụ thuộc người chơi hoặc UI |
| `bot.gd` | CharacterBody3D + NavigationAgent3D, FSM, LOS, trí nhớ, cover, live fire |
| `map_builder.gd` | Bản đồ gốc, PBR/lighting, collision, ground NavMesh và static batching |
| `geometry.gd` | Mesh factory, súng nhiều bộ phận, bevelled receiver, hitbox Areas |
| `effects.gd` | Pool tracer, impact marks, shell và GPU particle emitter |
| `audio.gd` | PCM WAV tổng hợp deterministic và pool 32 spatial audio players |
| `ui.gd` | Menu/HUD/radar/scoreboard/settings/benchmark graph và kết quả |
| `benchmark.gd` | Kịch bản, warmup, capture, thống kê, JSON/CSV, lịch sử |

## Va chạm và sát thương

Layer 1: môi trường, layer 2: hitbox Area3D đầu/thân/chân, layer 4: capsule vật lý của actor. Hitscan dùng mask 1|2, bỏ qua hitbox chính người bắn. Capsule vật lý không nuốt ray trước khi ray tới head/body hitbox. Grenade raycast quãng đường đi trong từng physics step để bật nảy; HE và AI dùng world LOS. Armor hấp thụ tối đa 34% damage với lượng armor còn lại; thân/chân/đầu có hệ số riêng.

## Điều hướng và AI

NavMesh thật được tạo bằng lưới quad 2 m trên mặt đất, bỏ ô giao footprint vật chắn đã mở rộng. NavigationAgent3D tìm đường trên mesh này; không điều khiển bot bằng tuyến camera hoặc tọa độ quay vòng giả. Navmesh sync được chờ trước các tác vụ tự động. Đường đi vào platform cao chưa được bake.

FSM có patrol/search/detect/chase/aim/shoot/cover/retreat/reload/attack/defend. Bot chỉ có target sau khi thấy qua FOV/LOS hoặc phản ứng với damage; thông tin chia sẻ là vị trí quan sát gần nhất. Trước mỗi lần bắn vẫn kiểm tra tường và smoke. Cover chọn điểm nav gần vật chắn cắt LOS với threat; hệ thống không có cover animation chuyên nghiệp hay coordination cấp squad.

## Tối ưu

- Gộp geometry tĩnh theo material và ô không gian 24 m; giữ collision bodies độc lập. Tránh hợp toàn bản đồ thành một mesh làm mất frustum culling.
- Shared materials, mipmapped procedural textures, không có dependency asset tải qua mạng lúc chạy.
- Pool 128 tracers, 100 impact marks, 40 shells, 24 GPU emitters và 32 audio sources. Tránh Instantiate/Destroy mỗi viên đạn.
- Quyết định AI lệch pha theo bot, cập nhật 0.22–0.36 giây, movement/physics 60 Hz.
- Benchmark lấy mẫu counter có chi phí thấp; process memory/CPU lấy riêng mỗi giây. Raw frame samples được giữ trong RAM đến khi xong bài để tránh ghi disk mỗi frame.
- Lịch sử lưu riêng bản summary nhỏ; không giữ raw sample của những lượt cũ trong RAM khi benchmark lượt mới.

Các phần còn cấp phát: tạo bot khi thay trận, tạo grenade khi ném, cấu hình particle resource lúc burst, snapshot dictionary mỗi frame trong benchmark. Đây là alpha; chưa đạt zero-allocation workload, chưa có LOD/occlusion bake hoặc profile dài hạn toàn game.
