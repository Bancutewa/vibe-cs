extends Node3D

var map: TacticalMap
var player: TacticalPlayer
var effects: TacticalEffects
var audio: TacticalAudio
var benchmark: BenchmarkLab
var ui: TacticalUI
var spectator: Camera3D
var bots: Array[TacticalBot] = []
var state = "loading"
var mode = "Deathmatch"
var difficulty = "Normal"
var elapsed = 0.0
var match_time = 600.0
var scores = [0,0]
var money = 5000
var round_number = 1
var round_break = 0.0
var round_message = ""
var bomb_planted = false
var bomb_position = Vector3.ZERO
var bomb_time = 40.0
var interaction = 0.0
var plant_progress: Dictionary = {}
var bomb_mesh: Node3D
var grenades: Array[Dictionary] = []
var fires: Array[Dictionary] = []
var kill_feed: Array[Dictionary] = []
var infinite_ammo = true
var seed_rng = RandomNumberGenerator.new()
var automation_benchmark = false
var test_mode = false
var screenshots = false
var automation_time = 0.0
var capture_stage = 0
var settings: Dictionary = {"preset":2,"sensitivity":2.0,"fov":90.0,"volume":0.65,"vsync":true,"fullscreen":false,"render_scale":1.0,"msaa":2,"shadows":2,"textures":1,"shift_sprint":false,"resolution":0}

func _ready() -> void:
	seed_rng.seed = 42073
	load_settings()
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_size([Vector2i(1440,810),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)][clampi(settings.resolution,0,3)])
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	map = TacticalMap.new()
	add_child(map)
	map.build()
	audio = TacticalAudio.new()
	add_child(audio)
	effects = TacticalEffects.new()
	add_child(effects)
	effects.setup(self)
	player = TacticalPlayer.new()
	add_child(player)
	player.setup(self)
	player.global_position = Vector3(-33,0.3,33)
	spectator = Camera3D.new()
	add_child(spectator)
	spectator.far = 260
	spectator.position = Vector3(38,18,38)
	spectator.look_at(Vector3(0,1,0))
	spectator.current = true
	benchmark = BenchmarkLab.new()
	add_child(benchmark)
	benchmark.setup(self)
	ui = TacticalUI.new()
	add_child(ui)
	ui.setup(self)
	bomb_mesh = Node3D.new()
	add_child(bomb_mesh)
	Geo.box(bomb_mesh,Vector3(0,0.12,0),Vector3(0.38,0.22,0.25),Geo.material(Color(0.12,0.16,0.13)))
	Geo.box(bomb_mesh,Vector3(0,0.235,0),Vector3(0.2,0.01,0.1),Geo.material(Color(0.3,0.8,0.3)))
	bomb_mesh.hide()
	apply_graphics(false)
	show_main_menu()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var args = OS.get_cmdline_user_args()
	for arg in args:
		if arg=="--self-test": test_mode = true
		if arg=="--screenshots": screenshots = true
	if test_mode:
		call_deferred("run_self_tests")
	elif args.has("--benchmark-suite") or args.has("--benchmark-static"):
		automation_benchmark = true
		await get_tree().process_frame
		benchmark.start(0,args.has("--benchmark-suite"),args.has("--quick-benchmark"))
	elif args.has("--auto-play"):
		start_match("Deathmatch",10,"Normal",0)
	print("TACTICAL_STRIKE_READY renderer=",RenderingServer.get_current_rendering_method()," gpu=",RenderingServer.get_video_adapter_name())

func playing() -> bool:
	return state=="match"

func simulating() -> bool:
	return (state=="match" and round_break<=0) or state=="benchmark"

func actors() -> Array:
	var list: Array = []
	if state=="match": list.append(player)
	list.append_array(bots)
	return list

func clear_bots() -> void:
	for bot in bots:
		remove_child(bot)
		bot.queue_free()
	bots.clear()

func spawn_point(team: int) -> Vector3:
	var base: Vector3 = map.spawns[team]
	var p = base+Vector3(seed_rng.randf_range(-6,6),0,seed_rng.randf_range(-4,4))
	var nav = map.navigable(p)
	return nav if nav.length()>1 else p

func spawn_bot(team: int,custom_position: Variant = null) -> TacticalBot:
	if bots.size()>=40: return null
	var bot = TacticalBot.new()
	add_child(bot)
	bot.setup(self,team,bots.size()+1,42073)
	bots.append(bot)
	if custom_position is Vector3:
		bot.global_position = map.navigable(custom_position)+Vector3(0,0.2,0)
	return bot

func start_match(selected_mode: String,count: int,selected_difficulty: String,team: int) -> void:
	clear_bots()
	reset_effects()
	mode = selected_mode
	difficulty = selected_difficulty
	scores = [0,0]
	match_time = 120.0 if mode=="Bomb Defusal" else 600.0
	round_number = 1
	round_break = 0
	bomb_planted = false
	bomb_mesh.hide()
	interaction = 0
	player.team = team
	player.kills = 0
	player.deaths = 0
	state = "match"
	money = 16000 if mode=="Practice" else 5000
	seed_rng.seed = 42073
	player.respawn()
	player.camera.current = true
	for i in range(count): spawn_bot((i+1+team)%2)
	ui.hide_panels()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	round_message = "SIROCCO TERMINAL / "+mode.to_upper()
	ui.notification_time = 3

func prepare_benchmark(index: int) -> void:
	clear_bots()
	reset_effects()
	seed_rng.seed = 42073
	mode = "Deathmatch"
	difficulty = "Normal"
	spectator.current = true
	player.weapons.hide()
	spectator.fov = settings.fov
	for box in player.hitboxes: box.collision_layer = 0
	var count = 10 if index==2 else (20 if index==3 or index==5 or index==6 else 0)
	for i in range(count):
		var pos = Vector3(-3 if i%2==0 else 3,0,-25+(i/2)*5)
		var bot = spawn_bot(i%2,pos)
		bot.rotation.y = -PI/2 if i%2==0 else PI/2
	state = "benchmark"

func reset_effects() -> void:
	for item in grenades:
		if is_instance_valid(item.node): item.node.queue_free()
	grenades.clear()
	fires.clear()
	for collection in [effects.particles,effects.tracers,effects.impacts,effects.shells]:
		for item in collection:
			item.life = 0
			if item.node is GPUParticles3D: item.node.emitting = false
			else: item.node.hide()

func show_main_menu() -> void:
	state = "menu"
	clear_bots()
	reset_effects()
	spectator.current = true
	spectator.position = Vector3(38,18,38)
	spectator.look_at(Vector3(0,1,-3))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(ui): ui.show_main()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.physical_keycode if event.physical_keycode!=0 else event.keycode
		if OS.get_cmdline_user_args().has("--trace-input"): print("KEY_EVENT physical=",event.physical_keycode," logical=",event.keycode)
		if key==KEY_ESCAPE:
			if benchmark.active: benchmark.cancel()
			elif state=="match":
				state = "paused"
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				ui.show_pause()
			elif state=="paused": resume_match()
			elif state!="menu": show_main_menu()
		if key==KEY_F12: save_screenshot("capture")

func key_down(key: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_key_pressed(key)

func resume_match() -> void:
	state = "match"
	ui.hide_panels()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	elapsed += delta
	if screenshots:
		automation_time += delta
		if capture_stage==0 and automation_time>2:
			save_screenshot("01-main-menu")
			capture_stage = 1
		elif capture_stage==1 and automation_time>3:
			start_match("Deathmatch",10,"Normal",0)
			player.global_position = Vector3(0,0.3,29)
			capture_stage = 2
		elif capture_stage==2 and automation_time>7:
			save_screenshot("02-gameplay")
			capture_stage = 3
		elif capture_stage==3 and automation_time>8:
			state = "paused"
			ui.show_benchmark()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			capture_stage = 4
		elif capture_stage==4 and automation_time>10:
			await save_screenshot("03-benchmark-dashboard")
			capture_stage = 5
			get_tree().quit()
	if state=="match" and round_break>0:
		round_break -= delta
		if round_break<=0: new_round()
		return
	if not simulating(): return
	update_grenades(delta)
	for item in fires:
		item.life -= delta
		if item.life>0:
			for actor in actors():
				if actor.health.hp>0 and actor.global_position.distance_to(item.position)<3.5: actor.take_damage(delta*20,"body",item.attacker,1)
	fires = fires.filter(func(item): return item.life>0)
	if state=="match":
		if mode=="Bomb Defusal": update_bomb(delta)
		elif mode=="Deathmatch":
			match_time = maxf(0,match_time-delta)
			if match_time<=0:
				state = "paused"
				round_message = "MATCH COMPLETE / %s - %s"%[scores[0],scores[1]]
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				ui.show_pause()
	for entry in kill_feed: entry.life -= delta
	kill_feed = kill_feed.filter(func(entry): return entry.life>0)

func on_kill(attacker,victim,region: String) -> void:
	if is_instance_valid(attacker) and attacker!=victim:
		attacker.kills += 1
		scores[attacker.team] += 1 if mode!="Bomb Defusal" else 0
		if attacker==player: money = mini(16000,money+300)
	var name_value = attacker.display_name if is_instance_valid(attacker) else "ENVIRONMENT"
	kill_feed.push_front({"text":name_value+"  "+("◆ " if region=="head" else "› ")+victim.display_name,"life":6.0,"team":attacker.team if is_instance_valid(attacker) else -1})
	if kill_feed.size()>6: kill_feed.pop_back()

func update_bomb(delta: float) -> void:
	if round_break>0:
		round_break -= delta
		if round_break<=0: new_round()
		return
	match_time = maxf(0,match_time-delta)
	if bomb_planted:
		bomb_time -= delta
		if bomb_time<=0:
			effects.burst(bomb_position+Vector3.UP,"explosion",2)
			audio.play_at("explosion",bomb_position)
			win_round(0,"BOMB DETONATED")
			return
	var living = [0,0]
	for actor in actors():
		if actor.health.hp<=0: continue
		living[actor.team] += 1
		var holding = actor!=player or (key_down(KEY_E) and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)
		var can_plant = false
		for site in map.sites:
			if actor.global_position.distance_to(site)<6: can_plant = true
		var valid = holding and ((not bomb_planted and actor.team==0 and can_plant) or (bomb_planted and actor.team==1 and actor.global_position.distance_to(bomb_position)<3))
		var key = actor.get_instance_id()
		plant_progress[key] = float(plant_progress.get(key,0))+delta if valid else 0.0
		if actor==player: interaction = plant_progress[key]/(5.0 if bomb_planted else 3.0)
		if not bomb_planted and plant_progress[key]>=3:
			bomb_planted = true
			bomb_position = actor.global_position
			bomb_position.y = 0.1
			bomb_time = 40
			bomb_mesh.global_position = bomb_position
			bomb_mesh.show()
			plant_progress.clear()
			round_message = "BOMB PLANTED / 40 SECONDS"
			ui.notification_time = 3
			audio.play_at("plant",bomb_position)
			break
		elif bomb_planted and actor.team==1 and plant_progress[key]>=5:
			win_round(1,"BOMB DEFUSED")
			return
	if living[1]==0: win_round(0,"DEFENDERS ELIMINATED")
	elif living[0]==0 and not bomb_planted: win_round(1,"ATTACKERS ELIMINATED")
	elif match_time<=0 and not bomb_planted: win_round(1,"TIME EXPIRED")

func win_round(team: int,message: String) -> void:
	if round_break>0: return
	scores[team] += 1
	round_message = ("VANGUARD" if team==0 else "SENTINEL")+" WINS / "+message
	ui.notification_time = 5
	round_break = 5
	for actor in actors():
		if actor==player: money = mini(16000,money+3250)

func new_round() -> void:
	round_break = 0
	round_number += 1
	match_time = 120
	bomb_planted = false
	bomb_mesh.hide()
	plant_progress.clear()
	interaction = 0
	player.respawn()
	for bot in bots: bot.respawn()
	round_message = "ROUND %02d / DEPLOY"%round_number
	ui.notification_time = 2.5

func throw_grenade(p: Vector3,v: Vector3,kind: String,attacker) -> void:
	var n = Node3D.new()
	add_child(n)
	n.global_position = p
	var colors = {"Smoke":Color(0.4,0.47,0.39),"Flashbang":Color(0.65,0.66,0.63),"HE":Color(0.32,0.4,0.17),"Molotov":Color(0.38,0.2,0.07)}
	Geo.cylinder(n,Vector3.ZERO,0.075,0.2,Geo.material(colors[kind],0.4,0.5))
	grenades.append({"node":n,"velocity":v,"life":1.7,"kind":kind,"attacker":attacker})

func update_grenades(delta: float) -> void:
	for item in grenades:
		item.life -= delta
		var old: Vector3 = item.node.global_position
		item.velocity.y -= 12*delta
		var next: Vector3 = old+item.velocity*delta
		var query = PhysicsRayQueryParameters3D.create(old,next,1)
		var hit = get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			next = hit.position+hit.normal*0.09
			item.velocity = item.velocity.bounce(hit.normal)*0.5
		item.node.global_position = next
		item.node.rotate_z(delta*5)
		if item.life<=0:
			detonate_grenade(item)
			item.node.queue_free()
	grenades = grenades.filter(func(item): return item.life>0)

func detonate_grenade(item: Dictionary) -> void:
	var p: Vector3 = item.node.global_position
	match item.kind:
		"Smoke": effects.burst(p,"smoke",16)
		"Flashbang":
			for actor in actors():
				if map.clear_line(p,actor.global_position+Vector3.UP):
					if actor==player:
						var to_flash = (p-player.camera.global_position).normalized()
						var facing = maxf(0.15,(-player.camera.global_basis.z).dot(to_flash))
						ui.flash_time = maxf(0,3-p.distance_to(player.global_position)/10)*facing
					else: actor.reaction = 2.5
		"HE":
			effects.burst(p,"explosion",1.5)
			audio.play_at("explosion",p)
			for actor in actors():
				var distance = p.distance_to(actor.global_position)
				if distance<9 and map.clear_line(p+Vector3.UP*0.3,actor.global_position+Vector3.UP): actor.take_damage(100*(1-distance/9),"body",item.attacker,1)
		"Molotov":
			effects.burst(p,"fire",7)
			fires.append({"position":p,"life":7.0,"attacker":item.attacker})

func apply_graphics(save: bool = true) -> void:
	effects.quality = settings.preset
	audio.volume = settings.volume
	map.sun.shadow_enabled = settings.shadows>0
	RenderingServer.directional_shadow_atlas_set_size([512,1024,2048,4096][settings.shadows],true)
	get_viewport().msaa_3d = settings.msaa
	get_viewport().scaling_3d_scale = settings.render_scale
	var env = map.environment.environment
	var forward = RenderingServer.get_current_rendering_method()=="forward_plus"
	env.ssao_enabled = forward and settings.preset>=2
	env.ssr_enabled = forward and settings.preset>=3
	env.glow_enabled = forward and settings.preset>=2
	for id in map.materials:
		var mat: StandardMaterial3D = map.materials[id]
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if settings.textures>0 else BaseMaterial3D.TEXTURE_FILTER_LINEAR
	if not benchmark.active:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED)
	if save: save_settings()

func set_preset(index: int) -> void:
	settings.preset = index
	settings.shadows = index
	settings.msaa = [0,1,2,3][index]
	settings.render_scale = [0.7,0.85,1.0,1.0][index]
	settings.textures = 0 if index==0 else 1
	apply_graphics()

func save_settings() -> void:
	var config = ConfigFile.new()
	for key in settings: config.set_value("settings",key,settings[key])
	config.save("user://settings.cfg")

func load_settings() -> void:
	var config = ConfigFile.new()
	if config.load("user://settings.cfg")!=OK: return
	for key in settings: settings[key] = config.get_value("settings",key,settings[key])

func save_screenshot(label: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var dir = OS.get_executable_path().get_base_dir().path_join("screenshots") if not OS.has_feature("editor") else ProjectSettings.globalize_path("res://docs/screenshots")
	DirAccess.make_dir_recursive_absolute(dir)
	var path = dir.path_join(label+".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("SCREENSHOT ",path)

func finish_automation() -> void:
	await save_screenshot("benchmark-results")
	await get_tree().create_timer(1).timeout
	get_tree().quit()

func run_self_tests() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var checks: Array[Dictionary] = []
	var vital = VitalState.new()
	var body = vital.apply_damage(30,"body")
	checks.append({"name":"armor reduces damage","pass":is_equal_approx(body.damage,19.8)})
	vital.reset()
	checks.append({"name":"headshot lethal","pass":vital.apply_damage(112,"head").killed})
	checks.append({"name":"four firearm definitions","pass":WeaponCatalog.DATA.size()==4})
	var times: Array[float] = [10,10,10,10,10]
	checks.append({"name":"benchmark mean and lows","pass":is_equal_approx(BenchmarkLab.statistics(times).average_fps,100) and is_equal_approx(BenchmarkLab.statistics(times).one_percent_low_fps,100)})
	checks.append({"name":"navmesh has polygons","pass":map.navigation_region.navigation_mesh.get_polygon_count()>100})
	checks.append({"name":"wall blocks line of sight","pass":not map.clear_line(Vector3(-30,1,15),Vector3(0,1,15))})
	start_match("Deathmatch",10,"Normal",0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().physics_frame
	checks.append({"name":"deathmatch bots spawned","pass":bots.size()==10})
	checks.append({"name":"spawn has health","pass":player.health.hp==100})
	var bot = bots[0]
	var kill_before = player.kills
	bot.take_damage(999,"head",player)
	checks.append({"name":"kill scoring","pass":player.kills==kill_before+1 and bot.health.hp==0})
	bot.respawn()
	checks.append({"name":"bot respawn","pass":bot.health.hp==100 and bot.magazine>0})
	player.weapons.equip("Desert Eagle")
	player.weapons.switch_left = 0
	var ammo_before = player.weapons.magazines["Desert Eagle"]
	player.weapons.fire()
	checks.append({"name":"weapon consumes magazine","pass":player.weapons.magazines["Desert Eagle"]==ammo_before-1})
	player.weapons.reload()
	checks.append({"name":"reload starts","pass":player.weapons.reload_left>0})
	player.weapons.reload_left = 0.001
	await get_tree().process_frame
	await get_tree().process_frame
	checks.append({"name":"reload transfers reserve ammo","pass":player.weapons.magazines["Desert Eagle"]==7})
	start_match("Bomb Defusal",5,"Normal",0)
	win_round(1,"TEST")
	checks.append({"name":"round winner increments score","pass":scores[1]==1 and round_break>0})
	new_round()
	checks.append({"name":"next round resets objective","pass":round_number==2 and not bomb_planted})
	start_match("Practice",0,"Easy",0)
	checks.append({"name":"practice empty server","pass":bots.is_empty()})
	for i in range(20): spawn_bot(i%2)
	checks.append({"name":"twenty bots supported","pass":bots.size()==20})
	for name_value in WeaponCatalog.GRENADES:
		var n = Node3D.new()
		add_child(n)
		n.position = Vector3(0,0.2,0)
		detonate_grenade({"node":n,"kind":name_value,"attacker":player})
		n.queue_free()
	checks.append({"name":"all grenade effects executed","pass":fires.size()==1 and effects.particle_budget()>0})
	start_match("Practice",0,"Hard",0)
	player.global_position = Vector3(0,0.2,27)
	var target_bot = spawn_bot(1,Vector3(0,0,19))
	target_bot.rotation.y = PI
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.camera.look_at(target_bot.global_position+Vector3(0,1.1,0))
	player.weapons.equip("AK-47")
	player.weapons.switch_left = 0
	player.weapons.cooldown = 0
	var hp_before = target_bot.health.hp
	player.weapons.fire()
	checks.append({"name":"hitscan damages real body hitbox","pass":target_bot.health.hp<hp_before})
	var start_bot = target_bot.global_position
	var start_ammo = target_bot.magazine
	await get_tree().create_timer(3.0).timeout
	checks.append({"name":"AI moves or engages a visible target","pass":target_bot.global_position.distance_to(start_bot)>0.5 or target_bot.magazine<start_ammo})
	checks.append({"name":"AI live fire consumes ammo","pass":target_bot.magazine<start_ammo})
	var escape = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	Input.parse_input_event(escape)
	await get_tree().process_frame
	checks.append({"name":"logical Escape key pauses game","pass":state=="paused"})
	resume_match()
	player.respawn()
	var reload_event = InputEventKey.new()
	reload_event.keycode = KEY_R
	reload_event.pressed = true
	player.weapons.reload_left = 0
	player.weapons.magazines[player.weapons.current] = 10
	Input.parse_input_event(reload_event)
	await get_tree().process_frame
	checks.append({"name":"logical R key starts reload","pass":player.weapons.reload_left>0})
	start_match("Bomb Defusal",0,"Normal",1)
	var planter = spawn_bot(0,map.sites[0]+Vector3(2,0,0))
	planter.global_position = map.sites[0]+Vector3(2,0,0)
	update_bomb(3.1)
	checks.append({"name":"bot plants bomb at a real bombsite","pass":bomb_planted and bomb_mesh.visible})
	var defuser = spawn_bot(1,bomb_position+Vector3(1,0,0))
	defuser.global_position = bomb_position+Vector3(1,0,0)
	update_bomb(5.1)
	checks.append({"name":"bot defuses bomb and wins round","pass":scores[1]==1 and round_break>0})
	set_preset(0)
	checks.append({"name":"Low preset changes renderer workload","pass":not map.sun.shadow_enabled and get_viewport().msaa_3d==0 and is_equal_approx(get_viewport().scaling_3d_scale,0.7)})
	set_preset(2)
	checks.append({"name":"High preset restores shadows","pass":map.sun.shadow_enabled and get_viewport().msaa_3d==2})
	checks.append({"name":"seven benchmark scenarios defined","pass":BenchmarkLab.SCENARIOS.size()==7})
	var path = NavigationServer3D.map_get_path(map.get_world_3d().navigation_map,map.navigable(map.spawns[0]),map.navigable(map.sites[0]),true)
	checks.append({"name":"NavMesh connects spawn to A site","pass":path.size()>2})
	var failed = 0
	for check in checks:
		print("TEST ","PASS" if check.pass else "FAIL"," / ",check.name)
		if not check.pass: failed += 1
	var result = {"passed":checks.size()-failed,"failed":failed,"checks":checks}
	var f = FileAccess.open(benchmark.report_directory.path_join("self-test.json"),FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(result,"\t"))
	print("SELF_TEST_COMPLETE ",JSON.stringify(result))
	get_tree().call_deferred("quit",0 if failed==0 else 1)
