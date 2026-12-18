class_name WeaponSystem
extends Node3D

var game
var player
var current = "AK-47"
var primary = "AK-47"
var magazines: Dictionary = {}
var reserves: Dictionary = {}
var model: Node3D
var flash: MeshInstance3D
var cooldown = 0.0
var reload_left = 0.0
var reload_duration = 1.0
var recoil = 0.0
var inspect_left = 0.0
var switch_left = 0.0
var shot_count = 0
var rng = RandomNumberGenerator.new()
var grenade_index = 0
var grenades: Dictionary = {"Smoke":2,"Flashbang":2,"HE":2,"Molotov":2}
var aim = false

func setup(owner_player,owner_game) -> void:
	player = owner_player
	game = owner_game
	rng.seed = 481
	for id in WeaponCatalog.DATA:
		magazines[id] = WeaponCatalog.DATA[id].magazine
		reserves[id] = WeaponCatalog.DATA[id].magazine*4
	create_model()

func create_model() -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	model = Geo.rifle_model(self,current,true)
	model.scale = Vector3.ONE*0.68
	var mat = Geo.material(Color(1,0.7,0.15))
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash = Geo.sphere(model,Vector3(0,0.012,-0.88 if current == "M4A1-S" else (-0.24 if current == "Desert Eagle" else -0.7)),0.095,mat)
	flash.scale = Vector3(0.6,0.6,1.7)
	flash.hide()

func equip(id: String) -> void:
	if not WeaponCatalog.DATA.has(id): return
	current = id
	reload_left = 0
	switch_left = 0.35
	shot_count = 0
	create_model()

func reset() -> void:
	for id in WeaponCatalog.DATA:
		magazines[id] = WeaponCatalog.DATA[id].magazine
		reserves[id] = WeaponCatalog.DATA[id].magazine*4
	for id in grenades: grenades[id] = 2
	reload_left = 0
	cooldown = 0
	shot_count = 0

func reload() -> void:
	var data = WeaponCatalog.get_weapon(current)
	if reload_left>0 or magazines[current]>=data.magazine or reserves[current]<=0: return
	reload_duration = data.reload
	reload_left = reload_duration
	game.audio.play_at("reload",player.global_position)

func fire() -> bool:
	if cooldown>0 or reload_left>0 or switch_left>0 or player.health.hp<=0: return false
	if magazines[current]<=0:
		reload()
		return false
	var data = WeaponCatalog.get_weapon(current)
	cooldown = 60.0/data.rpm
	if not (game.mode=="Practice" and game.infinite_ammo): magazines[current] -= 1
	shot_count += 1
	var moving = Vector2(player.velocity.x,player.velocity.z).length()
	var spread = data.spread*(1.0+moving*0.5+minf(shot_count*0.1,1.5))
	if current == "AWP" and not aim: spread = 0.055
	if player.crouching: spread *= 0.65
	if not player.is_on_floor(): spread *= 3
	var origin: Vector3 = player.camera.global_position
	var direction: Vector3 = -player.camera.global_basis.z
	direction = (direction + player.camera.global_basis.x*rng.randf_range(-spread,spread)+player.camera.global_basis.y*rng.randf_range(-spread,spread)).normalized()
	var query = PhysicsRayQueryParameters3D.create(origin,origin+direction*220,3,player.exclusions())
	query.collide_with_areas = true
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	var endpoint = origin+direction*160
	if not hit.is_empty():
		endpoint = hit.position
		var collider: Node = hit.collider
		if collider.has_meta("actor"):
			var actor = collider.get_meta("actor")
			if actor.team != player.team:
				var outcome = actor.take_damage(data.damage,str(collider.get_meta("region","body")),player,data.head)
				game.ui.hit_timer = 0.13
				game.ui.hit_head = outcome.get("region","")=="head"
		else:
			game.effects.impact(endpoint+hit.normal*0.015)
	game.effects.tracer(player.camera.to_global(Vector3(0.18,-0.15,-0.75)),endpoint)
	game.effects.shell(player.camera.to_global(Vector3(0.2,-0.15,-0.1)),player.camera.global_basis.x)
	game.audio.play_at(current,origin)
	recoil = 1.0
	player.pitch = clampf(player.pitch-deg_to_rad(data.recoil*(0.45 if aim else 1.0)),-1.45,1.45)
	player.rotation.y += sin(shot_count*1.7)*deg_to_rad(data.recoil*0.25)
	flash.show()
	return true

func _process(delta: float) -> void:
	if not is_instance_valid(player): return
	cooldown = maxf(0,cooldown-delta)
	switch_left = maxf(0,switch_left-delta)
	inspect_left = maxf(0,inspect_left-delta)
	recoil = move_toward(recoil,0,delta*12)
	if recoil<0.65: flash.hide()
	if reload_left>0 and game.simulating():
		reload_left -= delta
		if reload_left<=0:
			var amount = mini(WeaponCatalog.DATA[current].magazine-magazines[current],reserves[current])
			magazines[current] += amount
			reserves[current] -= amount
	aim = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and game.playing() and player.health.hp>0
	var scope = aim and current == "AWP"
	visible = not scope and player.health.hp>0 and player.camera.current and game.state!="benchmark"
	player.camera.fov = lerpf(player.camera.fov,28.0 if scope else (game.settings.fov*0.82 if aim else game.settings.fov),minf(1,delta*13))
	var speed = Vector2(player.velocity.x,player.velocity.z).length()
	var bob = sin(game.elapsed*10)*minf(speed,5)*0.0016 if player.is_on_floor() else 0.0
	position = Vector3(0.23,-0.205+bob,-0.48+recoil*0.045)
	rotation = Vector3(recoil*0.09,0,-0.025)
	if aim and not scope: position = position.lerp(Vector3(0.035,-0.16,-0.5),0.7)
	if reload_left>0:
		var progress = 1-reload_left/reload_duration
		rotation.z = sin(progress*PI)*0.75
		rotation.x = -sin(progress*PI)*0.35
		position.y -= sin(progress*PI)*0.2
	if switch_left>0: position.y -= switch_left*0.9
	if inspect_left>0:
		rotation.y = sin(inspect_left/2.0*PI)*0.75
		rotation.z += sin(inspect_left/2.0*PI)*0.6
	if game.playing() and player.health.hp>0 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if WeaponCatalog.DATA[current].auto and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): fire()
	if cooldown==0: shot_count = maxi(0,shot_count-1)
