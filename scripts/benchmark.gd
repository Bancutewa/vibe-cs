class_name BenchmarkLab
extends Node

const SCENARIOS = ["A · Static Environment","B · Environment Traversal","C · AI Simulation / 10","D · High AI Load / 20","E · Visual Effects","F · Combat Stress / 20","G · Maximum Graphics"]
var game
var active = false
var scenario = 0
var elapsed = 0.0
var warmup = 10.0
var duration = 60.0
var samples: Array[Dictionary] = []
var results: Array[Dictionary] = []
var suite: Array[int] = []
var effect_clock = 0.0
var metrics_clock = 0.0
var latest: Dictionary = {}
var history: Array[float] = []
var report_directory = ""
var run_id = ""
var quick = false
var cpu_sampler: Dictionary = {}
var saved_preset = 2
var saved_vsync = true
var initial_settings: Dictionary = {}
var last_path = ""
var settling_frames = 0
var sampler_updated_ms = 0
var last_sampler_stamp = ""
var previous_frame_usec = 0
var capture_started = false
var measured_elapsed = 0.0

func setup(owner_game) -> void:
	game = owner_game
	report_directory = OS.get_executable_path().get_base_dir().path_join("reports") if not OS.has_feature("editor") else ProjectSettings.globalize_path("res://reports")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report-dir="): report_directory = arg.trim_prefix("--report-dir=")
	DirAccess.make_dir_recursive_absolute(report_directory)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	load_history()
	start_memory_sampler()

func start_memory_sampler() -> void:
	if OS.get_name()!="Windows": return
	var path = OS.get_executable_path().get_base_dir().path_join("memory-sampler.ps1") if not OS.has_feature("editor") else ProjectSettings.globalize_path("res://tools/memory-sampler.ps1")
	if not FileAccess.file_exists(path): return
	OS.create_process("powershell.exe",PackedStringArray(["-NoProfile","-WindowStyle","Hidden","-ExecutionPolicy","Bypass","-File",path,"-ProcessId",str(OS.get_process_id()),"-OutputPath",report_directory.path_join("telemetry-%s.json"%OS.get_process_id())]),false)

func load_history() -> void:
	var history_path = report_directory.path_join("history.json")
	if FileAccess.file_exists(history_path):
		var parser = JSON.new()
		if parser.parse(FileAccess.get_file_as_string(history_path))==OK and parser.data is Array:
			for item in parser.data:
				if item is Dictionary and item.has("summary"): results.append(item)
			return
	var directory = DirAccess.open(report_directory)
	if directory==null: return
	for file in directory.get_files():
		if file.ends_with(".json") and file.begins_with("run-"):
			var data = JSON.parse_string(FileAccess.get_file_as_string(report_directory.path_join(file)))
			if data is Dictionary and data.has("summary"):
				data.erase("samples")
				results.append(data)
	if results.size()>30: results = results.slice(results.size()-30)

func start(index: int,all_scenarios: bool = false,smoke_test: bool = false) -> void:
	if active: return
	quick = smoke_test
	warmup = 1.0 if quick else 10.0
	duration = 3.0 if quick else 60.0
	saved_preset = game.settings.preset
	saved_vsync = game.settings.vsync
	initial_settings = game.settings.duplicate(true)
	game.settings.vsync = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	suite.clear()
	if all_scenarios:
		for i in range(7): suite.append(i)
	else: suite.append(index)
	active = true
	game.ui.hide_panels()
	game.state = "benchmark"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	begin_scenario(suite.pop_front())

func begin_scenario(index: int) -> void:
	scenario = index
	elapsed = 0
	effect_clock = 0
	metrics_clock = 0
	samples.clear()
	history.clear()
	settling_frames = 5
	previous_frame_usec = Time.get_ticks_usec()
	capture_started = false
	measured_elapsed = 0
	game.settings.preset = 3 if scenario==6 else saved_preset
	if scenario==6:
		game.settings.shadows = 3
		game.settings.msaa = 3
		game.settings.render_scale = 1.0
		game.settings.textures = 1
	game.apply_graphics(false)
	game.prepare_benchmark(scenario)
	run_id = "run-%s-%s-%s"%[int(Time.get_unix_time_from_system()),scenario,Time.get_ticks_msec()]
	print("BENCHMARK_START ",SCENARIOS[scenario]," warmup=",warmup," duration=",duration," validation_only=",quick)

func update_camera(t: float) -> void:
	var camera: Camera3D = game.spectator
	if scenario==0:
		camera.global_position = Vector3(6,13,32)
		camera.look_at(Vector3(-6,1,-5))
	elif scenario==4:
		camera.global_position = Vector3(1,9,27)
		camera.look_at(Vector3(0,1,6))
	else:
		var path = [Vector3(1,3,30),Vector3(1,3,15),Vector3(1,3,0),Vector3(0,3,-32),Vector3(32,4,-34),Vector3(35,4,-22),Vector3(34,4,3),Vector3(34,4,30),Vector3(3,5,30),Vector3(-34,4,30),Vector3(-35,3,5),Vector3(-35,3,-24),Vector3(-5,4,-34),Vector3(1,5,-2),Vector3(1,3,30)]
		var progress = fposmod(t/60.0,1.0)*(path.size()-1)
		var i = int(progress)
		camera.global_position = path[i].lerp(path[i+1],smoothstep(0,1,progress-i))
		var next: Vector3 = path[mini(i+2,path.size()-1)]
		if camera.global_position.distance_to(next)>0.1: camera.look_at(next+Vector3(0,0.6,0))

func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	if not active: return
	var now_usec = Time.get_ticks_usec()
	var frame_seconds = maxf(0.000001,(now_usec-previous_frame_usec)/1000000.0)
	previous_frame_usec = now_usec
	if settling_frames>0:
		settling_frames -= 1
		return
	elapsed += frame_seconds
	update_camera(maxf(0,elapsed-warmup))
	effect_clock -= frame_seconds
	if scenario>=4 and effect_clock<=0:
		effect_clock = 1.2 if scenario!=6 else 0.6
		var cycle = int(elapsed/1.2)
		var p = Vector3(sin(cycle*2.1)*6,0.3,8+cos(cycle*1.8)*6)
		game.effects.burst(p,"smoke",9)
		game.effects.burst(p+Vector3(2,0,0),"explosion",1.6)
		game.effects.burst(p-Vector3(2,0,0),"fire",5)
		game.audio.play_at("explosion",p,-13)
	metrics_clock -= frame_seconds
	if metrics_clock<=0:
		metrics_clock = 0.5
		var text = FileAccess.get_file_as_string(report_directory.path_join("telemetry-%s.json"%OS.get_process_id())) if FileAccess.file_exists(report_directory.path_join("telemetry-%s.json"%OS.get_process_id())) else ""
		if not text.strip_edges().is_empty():
			var parser = JSON.new()
			if parser.parse(text)==OK and parser.data is Dictionary:
				var stamp = str(parser.data.get("timestamp_utc",""))
				if not stamp.is_empty() and stamp!=last_sampler_stamp:
					last_sampler_stamp = stamp
					sampler_updated_ms = Time.get_ticks_msec()
					cpu_sampler = parser.data
		if Time.get_ticks_msec()-sampler_updated_ms>3500: cpu_sampler = {}
	if elapsed<warmup: return
	if not capture_started:
		capture_started = true
		return
	measured_elapsed += frame_seconds
	var viewport = get_viewport()
	var cpu_ms = RenderingServer.viewport_get_measured_render_time_cpu(viewport.get_viewport_rid())
	var gpu_ms = RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
	var sample = {
		"time_s":measured_elapsed,"frame_ms":frame_seconds*1000.0,
		"main_process_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000,
		"physics_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,
		"navigation_ms":Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)*1000,
		"render_cpu_ms":cpu_ms if cpu_ms>0 else null,"gpu_ms":gpu_ms if gpu_ms>0 else null,
		"process_ram_mb":cpu_sampler.get("working_set_mb",null),
		"cpu_utilization_percent":cpu_sampler.get("cpu_percent",null),"gpu_utilization_percent":null,
		"engine_static_mb":float(OS.get_static_memory_usage())/1048576.0 if OS.get_static_memory_usage()>0 else null,
		"renderer_video_memory_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0 if Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)>0 else null,
		"draw_calls":int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"triangles":int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"active_nodes":get_tree().get_node_count(),"active_particle_capacity":game.effects.particle_budget(),"active_bots":game.bots.size()
	}
	samples.append(sample)
	latest = sample
	history.append(frame_seconds*1000)
	if history.size()>180: history.pop_front()
	if measured_elapsed>=duration: finish_scenario()

static func statistics(values: Array[float]) -> Dictionary:
	if values.is_empty(): return {}
	var sorted = values.duplicate()
	sorted.sort()
	var total = 0.0
	for value in sorted: total += value
	var slow_one = maxi(1,int(ceil(sorted.size()*0.01)))
	var slow_tenth = maxi(1,int(ceil(sorted.size()*0.001)))
	var one_sum = 0.0
	var tenth_sum = 0.0
	for i in range(slow_one): one_sum += sorted[sorted.size()-1-i]
	for i in range(slow_tenth): tenth_sum += sorted[sorted.size()-1-i]
	return {"average_fps":1000.0*sorted.size()/total,"minimum_fps":1000.0/sorted[-1],"one_percent_low_fps":1000.0/(one_sum/slow_one),"point_one_percent_low_fps":1000.0/(tenth_sum/slow_tenth),"mean_frame_ms":total/sorted.size(),"p99_frame_ms":sorted[mini(sorted.size()-1,int(ceil(sorted.size()*0.99))-1)],"maximum_frame_ms":sorted[-1],"frames":sorted.size(),"measured_seconds":total/1000.0}

func finish_scenario() -> void:
	# Godot 4.5 ViewportTexture.get_size() can square canvas stretch scaling
	# (godotengine/godot#110922). Read back once AFTER capture to get real pixels.
	var captured_pixels = Vector2i.ZERO
	if DisplayServer.get_name()!="headless":
		var image = get_viewport().get_texture().get_image()
		if image!=null: captured_pixels = image.get_size()
	var frames: Array[float] = []
	for sample in samples: frames.append(sample.frame_ms)
	var summary = statistics(frames)
	for key in ["main_process_ms","physics_ms","navigation_ms","render_cpu_ms","gpu_ms","process_ram_mb","cpu_utilization_percent","engine_static_mb","renderer_video_memory_mb","draw_calls","triangles","active_nodes","active_particle_capacity","active_bots"]:
		var total = 0.0
		var count = 0
		var peak = 0.0
		for sample in samples:
			if sample[key]!=null:
				total += sample[key]
				peak = maxf(peak,sample[key])
				count += 1
		summary["mean_"+key] = total/count if count>0 else null
		summary["peak_"+key] = peak if count>0 else null
	var report = {
		"schema_version":1,"project_version":ProjectSettings.get_setting("application/config/version","dev"),"run_id":run_id,"timestamp_utc":Time.get_datetime_string_from_system(true),
		"scenario":SCENARIOS[scenario],"scenario_index":scenario,"validation_only":quick,
		"official":not quick and DisplayServer.get_name()!="headless" and not OS.has_feature("editor"),
		"warmup_seconds":warmup,"requested_seconds":duration,"seed":42073,
		"hardware":{"os":OS.get_name()+" "+OS.get_version(),"cpu":OS.get_processor_name(),"logical_cores":OS.get_processor_count(),"gpu":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"engine":Engine.get_version_info().string,"display_server":DisplayServer.get_name()},
		"graphics":game.settings.duplicate(true),"resolution": {"width":captured_pixels.x,"height":captured_pixels.y},
		"window_pixels":{"width":DisplayServer.window_get_size().x,"height":DisplayServer.window_get_size().y},
		"camera_fov_degrees":game.spectator.fov,"physics_ticks_per_second":Engine.physics_ticks_per_second,
		"metric_notes":{"frame_ms":"Wall time between rendered process callbacks; includes pacing and OS scheduling.","main_process_ms":"Godot main process monitor, not total CPU frame time.","gpu_ms":"Viewport measured GPU render time when supported; null if unavailable.","process_ram_mb":"Windows process working set sampled externally every second.","cpu_utilization_percent":"Whole game process CPU normalized by logical core count, sampled every second.","renderer_video_memory_mb":"Engine-reported renderer allocation estimate, not total dedicated VRAM residency.","active_particle_capacity":"Configured capacity of currently live emitters; not measured individual live particles.","reproducibility":"Fixed seed, ground navmesh, physics tick, camera route and timed FX; live AI is not bitwise deterministic.","gpu_utilization_percent":"Unavailable; never estimated from frame rate."},
		"summary":summary,"samples":samples.duplicate(true)
	}
	var json_path = report_directory.path_join(run_id+".json")
	var f = FileAccess.open(json_path,FileAccess.WRITE)
	if f==null:
		push_error("Cannot write benchmark report: "+json_path)
		cancel()
		return
	f.store_string(JSON.stringify(report,"\t"))
	f.close()
	write_csv(report,report_directory.path_join(run_id+".csv"))
	last_path = json_path
	var compact = report.duplicate(false)
	compact.erase("samples")
	results.append(compact)
	if results.size()>30: results.pop_front()
	var history_file = FileAccess.open(report_directory.path_join("history.json"),FileAccess.WRITE)
	if history_file:
		history_file.store_string(JSON.stringify(results,"\t"))
		history_file.close()
	print("BENCHMARK_COMPLETE ",json_path," summary=",JSON.stringify(summary))
	if not suite.is_empty():
		begin_scenario(suite.pop_front())
	else:
		active = false
		restore_settings()
		game.state = "results"
		game.clear_bots()
		game.ui.show_results(report)
		if game.automation_benchmark:
			game.call_deferred("finish_automation")

func write_csv(report: Dictionary,path: String) -> void:
	var f = FileAccess.open(path,FileAccess.WRITE)
	if f==null: return
	var fields = ["time_s","frame_ms","main_process_ms","physics_ms","navigation_ms","render_cpu_ms","gpu_ms","process_ram_mb","cpu_utilization_percent","gpu_utilization_percent","engine_static_mb","renderer_video_memory_mb","draw_calls","triangles","active_nodes","active_particle_capacity","active_bots"]
	f.store_csv_line(PackedStringArray(fields))
	for sample in report.samples:
		var line = PackedStringArray()
		for key in fields: line.append("" if sample[key]==null else str(sample[key]))
		f.store_csv_line(line)
	f.close()

func restore_settings() -> void:
	game.settings = initial_settings.duplicate(true)
	game.apply_graphics(false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if saved_vsync else DisplayServer.VSYNC_DISABLED)

func cancel() -> void:
	active = false
	suite.clear()
	samples.clear()
	restore_settings()
	game.show_main_menu()
