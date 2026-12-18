class_name TacticalPlayer
extends CharacterBody3D

var game
var camera: Camera3D
var weapons: WeaponSystem
var health = VitalState.new()
var team = 0
var display_name = "YOU"
var kills = 0
var deaths = 0
var pitch = 0.0
var crouching = false
var capsule: CapsuleShape3D
var shape_node: CollisionShape3D
var hitboxes: Array[Area3D] = []
var step_clock = 0.0
var death_timer = 0.0
var damage_flash = 0.0

func setup(owner_game) -> void:
	game = owner_game
	name = "Player"
	collision_layer = 4
	collision_mask = 1|4
	floor_snap_length = 0.3
	wall_min_slide_angle = 0.2
	capsule = CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	shape_node = CollisionShape3D.new()
	shape_node.shape = capsule
	shape_node.position.y = 0.9
	add_child(shape_node)
	camera = Camera3D.new()
	camera.position.y = 1.64
	camera.near = 0.04
	camera.far = 250
	add_child(camera)
	hitboxes.append(Geo.hitbox(self,Vector3(0,1.66,0),Vector3(0.39,0.32,0.36),"head"))
	hitboxes.append(Geo.hitbox(self,Vector3(0,1.1,0),Vector3(0.6,0.76,0.39),"body"))
	hitboxes.append(Geo.hitbox(self,Vector3(0,0.4,0),Vector3(0.52,0.66,0.36),"limb"))
	weapons = WeaponSystem.new()
	camera.add_child(weapons)
	weapons.setup(self,game)

func exclusions() -> Array[RID]:
	var result: Array[RID] = [get_rid()]
	for box in hitboxes: result.append(box.get_rid())
	return result

func _input(event: InputEvent) -> void:
	if not is_instance_valid(game) or not game.playing() or health.hp<=0: return
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		rotation.y -= event.relative.x*game.settings.sensitivity*0.001
		pitch = clampf(pitch-event.relative.y*game.settings.sensitivity*0.001,-1.47,1.47)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else: weapons.fire()
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode if event.physical_keycode!=0 else event.keycode:
			KEY_R: weapons.reload()
			KEY_1: weapons.equip(weapons.primary)
			KEY_2: weapons.equip("Desert Eagle")
			KEY_3: weapons.equip("AWP")
			KEY_F: weapons.inspect_left = 2.0
			KEY_X: weapons.grenade_index = (weapons.grenade_index+1)%4
			KEY_G: throw_grenade()
			KEY_B: game.ui.show_buy()
			KEY_F6:
				if game.mode=="Practice": game.spawn_bot(1-team)

func throw_grenade() -> void:
	var kind = WeaponCatalog.GRENADES[weapons.grenade_index]
	if weapons.grenades[kind]<=0 and game.mode!="Practice": return
	weapons.grenades[kind] -= 1
	game.throw_grenade(camera.global_position-camera.global_basis.z*0.5,-camera.global_basis.z*15+Vector3(0,4,0),kind,self)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game): return
	damage_flash = maxf(0,damage_flash-delta)
	if not game.simulating(): return
	if health.hp<=0:
		death_timer -= delta
		camera.rotation.z = lerpf(camera.rotation.z,0.3,delta*3)
		camera.position.y = lerpf(camera.position.y,0.6,delta*3)
		if death_timer<=0 and game.mode!="Bomb Defusal" and game.playing(): respawn()
		return
	if not game.playing(): return
	var captured = Input.mouse_mode==Input.MOUSE_MODE_CAPTURED
	var input = Vector2.ZERO
	if captured:
		input = Vector2(float(game.key_down(KEY_D))-float(game.key_down(KEY_A)),float(game.key_down(KEY_S))-float(game.key_down(KEY_W))).limit_length()
	var wants_crouch = game.key_down(KEY_CTRL) and captured
	if crouching and not wants_crouch:
		var query = PhysicsRayQueryParameters3D.create(global_position+Vector3(0,0.85,0),global_position+Vector3(0,1.9,0),1)
		wants_crouch = not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	crouching = wants_crouch
	var desired_height = 1.15 if crouching else 1.8
	capsule.height = move_toward(capsule.height,desired_height,delta*5)
	shape_node.position.y = capsule.height/2
	camera.position.y = move_toward(camera.position.y,capsule.height-0.16,delta*4)
	hitboxes[0].position.y = capsule.height-0.14
	hitboxes[1].position.y = capsule.height*0.61
	var speed = 5.0
	if crouching: speed = 2.1
	elif game.key_down(KEY_SHIFT): speed = 7.1 if game.settings.shift_sprint else 2.5
	var direction = global_basis*Vector3(input.x,0,input.y)
	var acceleration = 32.0 if is_on_floor() else 9.0
	velocity.x = move_toward(velocity.x,direction.x*speed,acceleration*delta)
	velocity.z = move_toward(velocity.z,direction.z*speed,acceleration*delta)
	if not is_on_floor(): velocity.y -= 20*delta
	elif game.key_down(KEY_SPACE) and captured: velocity.y = 6.0
	# Step-up using a lower and upper probe, with a ceiling check for player clearance.
	if is_on_floor() and direction.length()>0.1:
		var front = global_position+direction.normalized()*0.52
		var low = PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*0.16,front+Vector3.UP*0.16,1)
		var high = PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*0.42,front+Vector3.UP*0.42,1)
		if not get_world_3d().direct_space_state.intersect_ray(low).is_empty() and get_world_3d().direct_space_state.intersect_ray(high).is_empty():
			global_position.y += delta*3.0
	move_and_slide()
	camera.rotation.x = pitch
	step_clock -= delta
	if is_on_floor() and input.length()>0.2 and step_clock<=0:
		game.audio.play_at("step_metal" if global_position.x>43 and global_position.z>12 else "step_stone",global_position,-15)
		step_clock = 0.38 if speed>4 else 0.6
	if global_position.y < -10: take_damage(999,"body",null)

func respawn() -> void:
	health.reset()
	velocity = Vector3.ZERO
	global_position = game.spawn_point(team)+Vector3(0,0.3,0)
	rotation.y = 0 if team==0 else PI
	pitch = 0
	camera.rotation = Vector3.ZERO
	camera.position.y = 1.64
	weapons.reset()
	for box in hitboxes: box.collision_layer = 2

func take_damage(amount: float,region: String,attacker,head_multiplier: float = 3.5) -> Dictionary:
	var outcome = health.apply_damage(amount,region,head_multiplier)
	if outcome.damage>0:
		damage_flash = 0.25
		if outcome.killed:
			deaths += 1
			death_timer = 3.0
			for box in hitboxes: box.set_deferred("collision_layer",0)
			game.on_kill(attacker,self,region)
	return outcome
