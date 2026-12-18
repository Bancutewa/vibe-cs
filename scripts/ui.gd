class_name TacticalUI
extends CanvasLayer

const INK = Color(0.035,0.052,0.064,0.96)
const PANEL = Color(0.065,0.085,0.095,0.92)
const WHITE = Color(0.9,0.91,0.86)
const MUTED = Color(0.51,0.59,0.61)
const ORANGE = Color(0.95,0.47,0.19)
const CYAN = Color(0.35,0.73,0.78)
var game
var root: Control
var canvas: Control
var menu: PanelContainer
var content: VBoxContainer
var font: SystemFont
var hit_timer = 0.0
var hit_head = false
var flash_time = 0.0
var notification_time = 0.0
var panel_kind = "main"
var mode_choice: OptionButton
var team_choice: OptionButton
var count_choice: OptionButton
var difficulty_choice: OptionButton
var scenario_choice: OptionButton
var preset_choice: OptionButton
var result_text: Label

func setup(owner_game) -> void:
	game = owner_game
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift","Segoe UI","Arial"])
	var theme = Theme.new()
	theme.default_font = font
	theme.default_font_size = 16
	theme.set_color("font_color","Label",WHITE)
	theme.set_color("font_color","Button",WHITE)
	theme.set_color("font_hover_color","Button",Color.WHITE)
	for kind in ["normal","hover","pressed","focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = PANEL if kind=="normal" else Color(0.2,0.26,0.27)
		style.border_color = Color(0.2,0.29,0.31) if kind=="normal" else ORANGE
		style.set_border_width_all(1)
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		theme.set_stylebox(kind,"Button",style)
		theme.set_stylebox(kind,"OptionButton",style)
	root.theme = theme
	canvas = Control.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(canvas)
	canvas.draw.connect(draw_hud)
	menu = PanelContainer.new()
	root.add_child(menu)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = INK
	panel_style.border_color = Color(0.22,0.29,0.29)
	panel_style.border_width_left = 3
	panel_style.content_margin_left = 30
	panel_style.content_margin_right = 30
	panel_style.content_margin_top = 25
	panel_style.content_margin_bottom = 25
	menu.add_theme_stylebox_override("panel",panel_style)

func _process(delta: float) -> void:
	hit_timer = maxf(0,hit_timer-delta)
	flash_time = maxf(0,flash_time-delta)
	notification_time = maxf(0,notification_time-delta)
	if is_instance_valid(canvas): canvas.queue_redraw()

func clear_panel(title: String,subtitle: String,width: float = 480) -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	menu.show()
	menu.position = Vector2(55,55)
	menu.size = Vector2(width,0)
	menu.custom_minimum_size = Vector2(width,0)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation",9)
	menu.add_child(content)
	label("TS / OFFLINE OPERATIONS",13,ORANGE)
	label(title,36,WHITE)
	label(subtitle,13,MUTED)
	var line = HSeparator.new()
	content.add_child(line)

func label(value: String,size: int = 16,color: Color = WHITE,parent: Node = null) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	(parent if parent!=null else content).add_child(l)
	return l

func button(value: String,action: Callable,parent: Node = null) -> Button:
	var b = Button.new()
	b.text = value
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 43
	(parent if parent!=null else content).add_child(b)
	b.pressed.connect(func(): game.audio.click(); action.call())
	return b

func choice(caption: String,values: Array,parent: Node = null) -> OptionButton:
	var box = VBoxContainer.new()
	(parent if parent!=null else content).add_child(box)
	label(caption,12,MUTED,box)
	var option = OptionButton.new()
	option.custom_minimum_size.y = 36
	for value in values: option.add_item(str(value))
	box.add_child(option)
	return option

func show_main() -> void:
	panel_kind = "main"
	clear_panel("TACTICAL STRIKE","SIROCCO TERMINAL  /  ORIGINAL OFFLINE FPS",490)
	mode_choice = choice("OPERATION",["Deathmatch","Bomb Defusal","Practice"])
	var map_select = choice("MAP",["01 / SIROCCO TERMINAL"])
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	content.add_child(row)
	team_choice = choice("YOUR TEAM",["Vanguard / Attack","Sentinel / Defend"],row)
	count_choice = choice("AI BOTS",["5","10","20","0 / Practice"],row)
	count_choice.select(1)
	difficulty_choice = choice("BOT DIFFICULTY",["Easy","Normal","Hard"])
	difficulty_choice.select(1)
	button("DEPLOY   →",func(): game.start_match(mode_choice.get_item_text(mode_choice.selected),[5,10,20,0][count_choice.selected],difficulty_choice.get_item_text(difficulty_choice.selected),team_choice.selected))
	button("PERFORMANCE LAB   /   A—G",show_benchmark)
	button("SETTINGS",show_settings)
	button("EXIT TO DESKTOP",func(): game.get_tree().quit())
	label("WASD move · Mouse aim · R reload · G grenade\n1 / 2 / 3 weapons · E objective · ESC pause",12,MUTED)
	map_select.tooltip_text = "One original, complete tactical map is included."

func hide_panels() -> void:
	menu.hide()
	panel_kind = "none"

func show_pause() -> void:
	panel_kind = "pause"
	clear_panel("OPERATION PAUSED",game.round_message if game.match_time<=0 else "SIMULATION SUSPENDED / LOCAL SESSION")
	button("RESUME   →",game.resume_match)
	button("SETTINGS",show_settings)
	button("RESTART MATCH",func(): game.start_match(game.mode,game.bots.size(),game.difficulty,game.player.team))
	button("MAIN MENU",game.show_main_menu)
	button("EXIT TO DESKTOP",func(): game.get_tree().quit())

func show_buy() -> void:
	if game.state!="match": return
	game.state = "paused"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel_kind = "buy"
	clear_panel("LOADOUT / SUPPLY","CREDITS $%s  /  SELECT A WEAPON"%game.money)
	for id in WeaponCatalog.DATA:
		var weapon_id: String = id
		var price: int = WeaponCatalog.DATA[id].price
		var b = button("%-18s $%s"%[id,price],func():
			if game.money>=price or game.mode=="Practice":
				if game.mode!="Practice": game.money -= price
				if weapon_id!="AWP" and weapon_id!="Desert Eagle": game.player.weapons.primary = weapon_id
				game.player.weapons.equip(weapon_id)
				game.player.weapons.magazines[weapon_id] = WeaponCatalog.DATA[weapon_id].magazine
				game.resume_match())
		b.disabled = game.money<price and game.mode!="Practice"
	button("RESTOCK GRENADES   $300",func():
		if game.money>=300 or game.mode=="Practice":
			if game.mode!="Practice": game.money -= 300
			for id in game.player.weapons.grenades: game.player.weapons.grenades[id] = 2
			game.resume_match()).disabled = game.money<300 and game.mode!="Practice"
	if game.mode=="Practice":
		button("SPAWN TARGET BOT",func(): game.spawn_bot(1-game.player.team); game.resume_match())
		button("INFINITE AMMO: "+("ON" if game.infinite_ammo else "OFF"),func(): game.infinite_ammo = not game.infinite_ammo; game.resume_match())
	button("RETURN TO GAME",game.resume_match)

func slider_row(caption: String,key: String,minimum: float,maximum: float,step: float) -> void:
	var row = HBoxContainer.new()
	content.add_child(row)
	var text = label(caption,14,WHITE,row)
	text.custom_minimum_size.x = 165
	var slider = HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = game.settings[key]
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.x = 150
	row.add_child(slider)
	var value = label(str(slider.value),14,ORANGE,row)
	value.custom_minimum_size.x = 45
	slider.value_changed.connect(func(v): game.settings[key] = v; value.text = "%.2f"%v; game.apply_graphics())

func show_settings() -> void:
	panel_kind = "settings"
	clear_panel("SETTINGS","CHANGES APPLY IMMEDIATELY / SAVED LOCALLY",570)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	content.add_child(row)
	var preset = choice("GRAPHICS PRESET",["Low","Medium","High","Ultra"],row)
	preset.select(game.settings.preset)
	preset.item_selected.connect(func(i): game.set_preset(i); show_settings())
	var resolution = choice("WINDOW RESOLUTION",["1440 × 810","1280 × 720","1920 × 1080","2560 × 1440"],row)
	resolution.select(game.settings.resolution)
	resolution.item_selected.connect(func(i):
		game.settings.resolution = i
		DisplayServer.window_set_size([Vector2i(1440,810),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)][i])
		game.save_settings())
	var display_row = HBoxContainer.new()
	content.add_child(display_row)
	for key in ["fullscreen","vsync","shift_sprint"]:
		var setting_key: String = key
		var check = CheckButton.new()
		check.text = {"fullscreen":"Fullscreen","vsync":"V-Sync","shift_sprint":"Shift = sprint"}[key]
		check.button_pressed = game.settings[key]
		display_row.add_child(check)
		check.toggled.connect(func(v):
			game.settings[setting_key] = v
			if setting_key=="fullscreen": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED)
			game.apply_graphics())
	slider_row("FIELD OF VIEW","fov",65,115,1)
	slider_row("MOUSE SENSITIVITY","sensitivity",0.2,6.0,0.1)
	slider_row("RENDER SCALE","render_scale",0.5,1.25,0.05)
	slider_row("MASTER VOLUME","volume",0,1,0.05)
	var detail = HBoxContainer.new()
	content.add_child(detail)
	var shadows = choice("SHADOW QUALITY",["Off","1024","2048","4096"],detail)
	shadows.select(game.settings.shadows)
	shadows.item_selected.connect(func(i): game.settings.shadows = i; game.apply_graphics())
	var aa = choice("ANTI-ALIASING",["Off","MSAA 2×","MSAA 4×","MSAA 8×"],detail)
	aa.select(game.settings.msaa)
	aa.item_selected.connect(func(i): game.settings.msaa = i; game.apply_graphics())
	var texture = choice("TEXTURE FILTERING",["Linear","Mipmapped"])
	texture.select(game.settings.textures)
	texture.item_selected.connect(func(i): game.settings.textures = i; game.apply_graphics())
	label("Renderer: "+RenderingServer.get_current_rendering_method()+"\nSSAO / SSR / glow require Forward+; use Launch-ForwardPlus.cmd.",12,MUTED)
	button("BACK",func():
		if game.state=="paused": show_pause()
		else: show_main())

func show_benchmark() -> void:
	panel_kind = "benchmark"
	clear_panel("PERFORMANCE LAB","FIXED SEED 42073 / 10 s WARMUP + 60 s CAPTURE",590)
	label(RenderingServer.get_video_adapter_name(),15,WHITE)
	label(OS.get_processor_name(),12,MUTED)
	scenario_choice = choice("TEST SCENARIO",BenchmarkLab.SCENARIOS)
	preset_choice = choice("GRAPHICS PRESET",["Low","Medium","High","Ultra"])
	preset_choice.select(game.settings.preset)
	preset_choice.item_selected.connect(func(i): game.set_preset(i))
	button("RUN SELECTED TEST   →",func(): game.benchmark.start(scenario_choice.selected))
	button("RUN COMPLETE SUITE   /   7 TESTS",func(): game.benchmark.start(0,true))
	if not game.benchmark.results.is_empty():
		var last: Dictionary = game.benchmark.results[-1]
		label("LAST RUN / "+str(last.scenario),13,MUTED)
		label("%.1f FPS   /   1%% LOW %.1f"%[last.summary.average_fps,last.summary.one_percent_low_fps],22,ORANGE)
		button("VIEW RESULTS & COMPARISON",func(): show_results(last))
	button("OPEN REPORTS FOLDER",func(): OS.shell_open(game.benchmark.report_directory))
	label("JSON + per-frame CSV are saved after every completed test.\nUnavailable metrics remain null. ESC cancels without a result.",12,MUTED)
	button("BACK TO MAIN MENU",game.show_main_menu)

func show_results(report: Dictionary) -> void:
	panel_kind = "results"
	clear_panel("BENCHMARK REPORT",str(report.scenario).to_upper(),650)
	var s: Dictionary = report.summary
	label("%.1f FPS"%s.average_fps,52,ORANGE)
	label("1%% LOW  %.1f    /    0.1%% LOW  %.1f    /    MIN  %.1f"%[s.one_percent_low_fps,s.point_one_percent_low_fps,s.minimum_fps],17,WHITE)
	label("FRAME  %.2f ms   ·   P99  %.2f ms   ·   %.1f SECONDS"%[s.mean_frame_ms,s.p99_frame_ms,s.measured_seconds],14,MUTED)
	label("SMOKE TEST / NOT AN OFFICIAL SCORE" if report.validation_only else "STANDALONE CAPTURE / V-SYNC OFF",13,CYAN)
	var hardware: Dictionary = report.hardware
	label(str(hardware.gpu)+"\n"+str(hardware.cpu)+"\n"+str(hardware.renderer)+" / "+str(report.resolution.width)+" × "+str(report.resolution.height),13,MUTED)
	label("DRAWS  %s    TRIANGLES  %s    BOTS  %s"%[int(s.get("mean_draw_calls",0)),int(s.get("mean_triangles",0)),int(s.get("mean_active_bots",0))],14,WHITE)
	var compare = "No earlier compatible run for comparison."
	for i in range(game.benchmark.results.size()-2,-1,-1):
		var previous: Dictionary = game.benchmark.results[i]
		if previous.scenario_index==report.scenario_index and previous.validation_only==report.validation_only:
			var compatible = previous.graphics==report.graphics and previous.resolution==report.resolution and previous.hardware.renderer==report.hardware.renderer
			compare = "Previous %.1f FPS / change %+.1f%% / %s"%[previous.summary.average_fps,(s.average_fps/previous.summary.average_fps-1)*100,"same settings" if compatible else "settings differ"]
			break
	label(compare,13,CYAN)
	label("Saved JSON summary + full per-frame CSV.\nGPU utilization: N/A. RAM / CPU: Windows process sampler.",12,MUTED)
	button("OPEN EXPORTED REPORTS",func(): OS.shell_open(game.benchmark.report_directory))
	button("BACK TO PERFORMANCE LAB",show_benchmark)
	button("MAIN MENU",game.show_main_menu)

func draw_text(value: String,p: Vector2,size: int = 16,color: Color = WHITE) -> void:
	canvas.draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func draw_hud() -> void:
	if not is_instance_valid(game.player): return
	var w = canvas.size.x
	var h = canvas.size.y
	var center = Vector2(w/2,h/2)
	if menu.visible:
		canvas.draw_rect(Rect2(0,0,w,h),Color(0.015,0.025,0.03,0.25))
		draw_text("01 / SIROCCO TERMINAL",Vector2(w-350,h-80),24)
		draw_text("TACTICAL STRIKE   /   WINDOWS OFFLINE",Vector2(w-350,h-50),12,MUTED)
	if game.state=="match" or game.state=="paused":
		var p: TacticalPlayer = game.player
		var weapons: WeaponSystem = p.weapons
		canvas.draw_rect(Rect2(w/2-140,20,280,62),INK)
		draw_text("%02d"%game.scores[0],Vector2(w/2-110,62),30,ORANGE)
		var seconds = game.bomb_time if game.bomb_planted else game.match_time
		draw_text("%02d:%02d"%[int(seconds)/60,int(seconds)%60],Vector2(w/2-33,57),24)
		draw_text("%02d"%game.scores[1],Vector2(w/2+78,62),30,CYAN)
		draw_text(game.mode.to_upper(),Vector2(w/2-58,100),11,MUTED)
		if game.bomb_planted: draw_text("BOMB ACTIVE / HOLD E TO DEFUSE",Vector2(w/2-145,125),16,ORANGE)
		canvas.draw_rect(Rect2(30,h-99,285,66),INK)
		draw_text("+ %03d"%maxi(0,int(p.health.hp)),Vector2(48,h-56),32)
		draw_text("ARMOR %03d"%int(p.health.armor),Vector2(185,h-61),15,CYAN)
		draw_text("$%s"%game.money,Vector2(185,h-42),13,MUTED)
		canvas.draw_rect(Rect2(w-330,h-99,300,66),INK)
		draw_text(weapons.current,Vector2(w-310,h-72),14,MUTED)
		draw_text("%02d / %03d"%[weapons.magazines[weapons.current],weapons.reserves[weapons.current]],Vector2(w-310,h-40),30)
		var kind = WeaponCatalog.GRENADES[weapons.grenade_index]
		draw_text("G  %s ×%s    X cycle"%[kind,weapons.grenades[kind]],Vector2(w-330,h-112),13)
		draw_text("B  LOADOUT    F  INSPECT    TAB  SCOREBOARD",Vector2(30,h-15),12,MUTED)
		if game.mode=="Practice": draw_text("PRACTICE  /  F6 spawn bot  /  B ammo options",Vector2(w/2-190,h-30),13,CYAN)
		if weapons.aim and weapons.current=="AWP" and p.health.hp>0:
			canvas.draw_rect(Rect2(0,0,w,center.y-225),Color.BLACK)
			canvas.draw_rect(Rect2(0,center.y+225,w,h),Color.BLACK)
			canvas.draw_rect(Rect2(0,center.y-225,center.x-225,450),Color.BLACK)
			canvas.draw_rect(Rect2(center.x+225,center.y-225,w,450),Color.BLACK)
			canvas.draw_arc(center,225,0,TAU,120,Color.BLACK,36,true)
			canvas.draw_line(center-Vector2(225,0),center+Vector2(225,0),Color.BLACK,1.5)
			canvas.draw_line(center-Vector2(0,225),center+Vector2(0,225),Color.BLACK,1.5)
		elif p.health.hp>0 and game.state=="match":
			var gap = 5+Vector2(p.velocity.x,p.velocity.z).length()*0.7+weapons.recoil*8
			for v in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]: canvas.draw_line(center+v*gap,center+v*(gap+7),WHITE,1.7)
		if hit_timer>0:
			for v in [Vector2(-1,-1),Vector2(1,1),Vector2(-1,1),Vector2(1,-1)]: canvas.draw_line(center+v*8,center+v*15,ORANGE if hit_head else WHITE,2)
		if weapons.reload_left>0: draw_text("RELOADING  %.1f"%weapons.reload_left,center+Vector2(-65,72),16)
		if p.health.hp<=0:
			draw_text("ELIMINATED",center+Vector2(-110,-60),36,ORANGE)
			draw_text("SPECTATING ROUND" if game.mode=="Bomb Defusal" else "RESPAWN IN %.1f"%maxf(0,p.death_timer),center+Vector2(-95,-30),16)
		if notification_time>0: draw_text(game.round_message,Vector2(w/2-220,170),21)
		if game.interaction>0:
			canvas.draw_rect(Rect2(w/2-120,h/2+90,240,6),INK)
			canvas.draw_rect(Rect2(w/2-120,h/2+90,240*minf(game.interaction,1),6),ORANGE)
		for i in range(game.kill_feed.size()): draw_text(game.kill_feed[i].text,Vector2(w-420,155+i*27),14,ORANGE if game.kill_feed[i].team==0 else CYAN)
		draw_radar(Vector2(118,120),p)
		if p.damage_flash>0: canvas.draw_rect(Rect2(0,0,w,h),Color(0.65,0.03,0.01,p.damage_flash*0.6))
		if game.key_down(KEY_TAB) and not menu.visible: draw_scoreboard(w,h)
	if game.benchmark.active:
		var lab: BenchmarkLab = game.benchmark
		var phase = "WARMING UP" if lab.elapsed<lab.warmup else "RECORDING"
		canvas.draw_rect(Rect2(25,25,570,153),INK)
		draw_text("PERFORMANCE LAB  /  "+phase,Vector2(45,56),20,ORANGE)
		draw_text(BenchmarkLab.SCENARIOS[lab.scenario],Vector2(45,85),19)
		draw_text("%.1f / %.0f s    PRESET %s    ESC cancel"%[lab.elapsed,lab.warmup+lab.duration,["LOW","MEDIUM","HIGH","ULTRA"][game.settings.preset]],Vector2(45,113),14,MUTED)
		canvas.draw_rect(Rect2(45,137,530,5),Color(0.2,0.25,0.26))
		canvas.draw_rect(Rect2(45,137,530*clampf(lab.elapsed/(lab.warmup+lab.duration),0,1),5),ORANGE)
		if lab.quick: draw_text("VALIDATION ONLY / 1 + 3 s",Vector2(45,166),12,CYAN)
		if not lab.history.is_empty():
			canvas.draw_rect(Rect2(w-380,130,350,150),INK)
			draw_text("FRAME TIME / 0—50 ms",Vector2(w-365,151),12,MUTED)
			for i in range(1,lab.history.size()):
				var a = Vector2(w-365+(i-1)*1.75,265-minf(50,lab.history[i-1])*1.8)
				var b = Vector2(w-365+i*1.75,265-minf(50,lab.history[i])*1.8)
				canvas.draw_line(a,b,CYAN,1)
	if game.state=="match" or game.benchmark.active:
		canvas.draw_rect(Rect2(w-215,22,190,75),INK)
		draw_text("%3d FPS"%Engine.get_frames_per_second(),Vector2(w-197,52),23,ORANGE)
		draw_text("DRAW %s / AI %s"%[int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),game.bots.size()],Vector2(w-197,79),12,MUTED)
	if flash_time>0: canvas.draw_rect(Rect2(0,0,w,h),Color(1,1,1,minf(1,flash_time)))

func draw_radar(center: Vector2,p: TacticalPlayer) -> void:
	canvas.draw_circle(center,88,INK)
	canvas.draw_arc(center,88,0,TAU,64,Color(0.4,0.5,0.51),1,true)
	for bounds in game.map.obstacles:
		var a = Vector2(bounds.position.x,bounds.position.z)*1.3+center
		var size2 = Vector2(bounds.size.x,bounds.size.z)*1.3
		canvas.draw_rect(Rect2(a,size2),Color(0.24,0.29,0.28))
	for i in range(2): draw_text("A" if i==0 else "B",center+Vector2(game.map.sites[i].x,game.map.sites[i].z)*1.3,14,ORANGE)
	for bot in game.bots:
		if bot.team==p.team and bot.health.hp>0: canvas.draw_circle(center+Vector2(bot.position.x,bot.position.z)*1.3,2.7,CYAN)
	var point = center+Vector2(p.position.x,p.position.z)*1.3
	canvas.draw_circle(point,4,WHITE)
	var facing = Vector2(-sin(p.rotation.y),-cos(p.rotation.y))
	canvas.draw_line(point,point+facing*11,ORANGE,2)

func draw_scoreboard(w: float,h: float) -> void:
	canvas.draw_rect(Rect2(w/2-350,150,700,minf(h-250,510)),INK)
	draw_text("SIROCCO / "+game.mode.to_upper(),Vector2(w/2-320,190),23,ORANGE)
	draw_text("OPERATOR                                  K          D          HP",Vector2(w/2-320,225),15,MUTED)
	var list = game.actors()
	list.sort_custom(func(a,b): return a.kills>b.kills)
	for i in range(mini(list.size(),21)):
		var actor = list[i]
		var y = 252+i*18
		draw_text(actor.display_name,Vector2(w/2-320,y),14,ORANGE if actor.team==0 else CYAN)
		draw_text("%3d        %3d        %3d"%[actor.kills,actor.deaths,actor.health.hp],Vector2(w/2+90,y),14)
