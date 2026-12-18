class_name TacticalBot
extends CharacterBody3D

enum State { IDLE, PATROL, SEARCH, DETECT, CHASE, AIM, SHOOT, COVER, RETREAT, RELOAD, ATTACK, DEFEND }
var state = State.PATROL
var game
var team = 1
var display_name = "BOT"
var kills = 0
var deaths = 0
var health = VitalState.new()
var agent: NavigationAgent3D
var target
var last_seen = Vector3.ZERO
var memory = 0.0
var reaction = 0.0
var cooldown = 0.0
var reload_left = 0.0
var magazine = 30
var decision = 0.0
var respawn_left = 0.0
var model: Node3D
var limbs: Array[Node3D] = []
var hitboxes: Array[Area3D] = []
var rng = RandomNumberGenerator.new()
var weapon = "AK-47"
var destination = Vector3.ZERO
var animation_clock = 0.0
var damaged_recently = 0.0
var cover_left = 0.0
var previous_pos = Vector3.ZERO
var stuck_clock = 0.0

func setup(owner_game,bot_team: int,index: int,seed_value: int) -> void:
	game = owner_game
	team = bot_team
	display_name = ("VANGUARD" if team==0 else "SENTINEL")+"-%02d"%index
	rng.seed = seed_value+index*577+bot_team*103
	weapon = "AK-47" if index%3==0 else ("M4A1-S" if index%3==1 else "Desert Eagle")
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.4
	var shape = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	hitboxes.append(Geo.hitbox(self,Vector3(0,1.64,0),Vector3(0.4,0.36,0.38),"head"))
	hitboxes.append(Geo.hitbox(self,Vector3(0,1.13,0),Vector3(0.65,0.68,0.42),"body"))
	hitboxes.append(Geo.hitbox(self,Vector3(0,0.43,0),Vector3(0.55,0.72,0.37),"limb"))
	agent = NavigationAgent3D.new()
	agent.path_desired_distance = 0.8
	agent.target_desired_distance = 1.2
	agent.radius = 0.35
	agent.avoidance_enabled = false
	add_child(agent)
	create_model()
	decision = rng.randf_range(0.1,0.7)
	respawn()

func create_model() -> void:
	model = Node3D.new()
	add_child(model)
	var fabric = Geo.material(Color(0.51,0.35,0.2) if team==0 else Color(0.15,0.25,0.32),0,0.95)
	var armor = Geo.material(Color(0.15,0.16,0.14),0.1,0.75)
	var skin = Geo.material(Color(0.56,0.4,0.29))
	var boots = Geo.material(Color(0.065,0.075,0.07))
	Geo.box(model,Vector3(0,1.15,0),Vector3(0.51,0.65,0.32),fabric)
	Geo.box(model,Vector3(0,1.17,-0.19),Vector3(0.45,0.47,0.1),armor)
	for x in [-0.15,0,0.15]: Geo.box(model,Vector3(x,1.08,-0.26),Vector3(0.115,0.19,0.07),fabric)
	Geo.sphere(model,Vector3(0,1.64,0),0.19,skin)
	var helmet = Geo.sphere(model,Vector3(0,1.74,0.015),0.205,armor)
	helmet.scale.y = 0.65
	Geo.box(model,Vector3(0,1.65,-0.17),Vector3(0.33,0.075,0.07),Geo.material(Color(0.04,0.08,0.1),0.8,0.1))
	for side in [-1,1]:
		var leg = Node3D.new()
		model.add_child(leg)
		leg.position = Vector3(side*0.15,0.81,0)
		Geo.cylinder(leg,Vector3(0,-0.31,0),0.115,0.62,fabric)
		Geo.box(leg,Vector3(0,-0.69,-0.055),Vector3(0.23,0.18,0.37),boots)
		limbs.append(leg)
		var arm = Geo.cylinder(model,Vector3(side*0.31,1.17,-0.1),0.1,0.54,fabric)
		arm.rotation.x = -0.7
		Geo.sphere(model,Vector3(side*0.23,1.02,-0.32),0.09,boots)
	var rifle = Geo.rifle_model(model,weapon)
	rifle.position = Vector3(0.13,1.08,-0.34)
	rifle.scale = Vector3.ONE*0.8
	Geo.box(model,Vector3(0,1.22,0.28),Vector3(0.38,0.43,0.2),armor)

func exclusions() -> Array[RID]:
	var list: Array[RID] = [get_rid()]
	for box in hitboxes: list.append(box.get_rid())
	return list

func respawn() -> void:
	health.reset()
	magazine = WeaponCatalog.DATA[weapon].magazine
	reload_left = 0
	global_position = game.spawn_point(team)+Vector3(0,0.3,0)
	previous_pos = global_position
	model.rotation = Vector3.ZERO
	model.position = Vector3.ZERO
	model.show()
	for box in hitboxes: box.collision_layer = 2
	target = null
	state = State.PATROL
	decision = rng.randf_range(0.2,0.6)
	destination = game.map.routes[rng.randi_range(0,game.map.routes.size()-1)]
	agent.target_position = destination
	velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or not game.simulating(): return
	if health.hp<=0:
		respawn_left -= delta
		model.rotation.z = lerpf(model.rotation.z,1.5,delta*5)
		model.position.y = lerpf(model.position.y,-0.35,delta*5)
		if respawn_left<=0 and game.mode!="Bomb Defusal": respawn()
		return
	cooldown -= delta
	memory -= delta
	reaction -= delta
	damaged_recently -= delta
	cover_left -= delta
	if reload_left>0:
		state = State.RELOAD
		reload_left -= delta
		if reload_left<=0: magazine = WeaponCatalog.DATA[weapon].magazine
	decision -= delta
	if decision<=0:
		think()
		decision = 0.22 if game.difficulty=="Hard" else 0.36
	var direction = Vector3.ZERO
	if not agent.is_navigation_finished():
		var point = agent.get_next_path_position()
		direction = point-global_position
		direction.y = 0
		direction = direction.normalized()
	if state==State.SHOOT or state==State.AIM or state==State.RELOAD: direction *= 0.12
	var speed = 3.8 if state!=State.RETREAT else 4.6
	velocity.x = move_toward(velocity.x,direction.x*speed,delta*18)
	velocity.z = move_toward(velocity.z,direction.z*speed,delta*18)
	if not is_on_floor(): velocity.y -= delta*20
	move_and_slide()
	animation_clock += delta*9
	for i in range(limbs.size()): limbs[i].rotation.x = sin(animation_clock+i*PI)*direction.length()*0.58
	var facing = global_position+direction
	if is_instance_valid(target) and memory>0: facing = target.global_position
	facing.y = global_position.y
	if global_position.distance_to(facing)>0.1:
		var desired = atan2(-(facing.x-global_position.x),-(facing.z-global_position.z))
		rotation.y = lerp_angle(rotation.y,desired,minf(delta*8,1))
	if is_instance_valid(target) and target.health.hp>0 and reaction<=0 and reload_left<=0 and memory>0:
		if state==State.SHOOT or state==State.AIM: shoot()
	stuck_clock += delta
	if stuck_clock>2.0:
		if previous_pos.distance_to(global_position)<0.6 and direction.length()>0.5:
			state = State.SEARCH
			agent.target_position = game.map.navigable(game.map.routes[rng.randi_range(0,game.map.routes.size()-1)])
		previous_pos = global_position
		stuck_clock = 0
	if global_position.y < -10: take_damage(999,"body",null)

func think() -> void:
	if reload_left>0: return
	if magazine<=0:
		reload_left = WeaponCatalog.DATA[weapon].reload
		game.audio.play_at("reload",global_position,-8)
		state = State.RELOAD
		return
	var origin = global_position+Vector3(0,1.6,0)
	var closest = 48.0
	var visible_target = null
	for actor in game.actors():
		if actor==self or actor.team==team or actor.health.hp<=0: continue
		var point = actor.global_position+Vector3(0,1.2,0)
		var distance = origin.distance_to(point)
		if distance>=closest: continue
		var view = -global_basis.z
		var seen = view.dot((point-origin).normalized())>0.05 or distance<8 or damaged_recently>0
		if seen and game.map.clear_line(origin,point) and not game.effects.smoke_blocks(origin,point):
			closest = distance
			visible_target = actor
	if is_instance_valid(visible_target):
		if target!=visible_target:
			state = State.DETECT
			reaction = 0.65 if game.difficulty=="Easy" else (0.18 if game.difficulty=="Hard" else 0.38)
		target = visible_target
		last_seen = target.global_position
		memory = 3.5
		if health.hp<28 and cover_left<=0:
			state = State.RETREAT
			destination = game.map.navigable(global_position+(global_position-last_seen).normalized()*8)
			cover_left = 2
		elif damaged_recently>0 and cover_left<=0 and rng.randf()<0.3:
			state = State.COVER
			destination = choose_cover(last_seen)
			cover_left = 1.2
		elif cover_left>0 and (state==State.COVER or state==State.RETREAT): pass
		else:
			state = State.AIM if reaction>0 else State.SHOOT
			destination = last_seen if closest>27 else global_position
		# Teammates share only a recently observed location, never a wall-hidden target.
		for ally in game.bots:
			if ally!=self and ally.team==team and ally.global_position.distance_to(global_position)<12 and ally.memory<=0:
				ally.last_seen = last_seen
				ally.memory = 1.5
	elif memory>0:
		state = State.CHASE
		destination = last_seen
	else:
		target = null
		if game.mode=="Bomb Defusal":
			state = State.ATTACK if team==0 else State.DEFEND
			destination = game.bomb_position if game.bomb_planted else game.map.sites[int(get_instance_id())%2]
		else:
			state = State.PATROL
			if agent.is_navigation_finished() or global_position.distance_to(destination)<3:
				destination = game.map.routes[rng.randi_range(0,game.map.routes.size()-1)]
	agent.target_position = game.map.navigable(destination)

func choose_cover(threat: Vector3) -> Vector3:
	var best = global_position
	var distance = 18.0
	for bounds in game.map.obstacles:
		if bounds.get_center().distance_to(global_position)>18: continue
		var center = bounds.get_center()
		center.y = 0
		var away = (center-threat).normalized()
		var candidate = game.map.navigable(center+away*(maxf(bounds.size.x,bounds.size.z)/2+1.6))
		var d = candidate.distance_to(global_position)
		if d<distance and not game.map.clear_line(threat+Vector3.UP*1.5,candidate+Vector3.UP*1.2):
			best = candidate
			distance = d
	return best

func shoot() -> void:
	if cooldown>0 or magazine<=0: return
	var from = global_position+Vector3(0,1.42,0)
	var aim = target.global_position+Vector3(0,1.12,0)
	if not game.map.clear_line(from,aim) or game.effects.smoke_blocks(from,aim):
		state = State.SEARCH
		return
	var spread = 0.06 if game.difficulty=="Easy" else (0.012 if game.difficulty=="Hard" else 0.032)
	aim += Vector3(rng.randfn(0,spread),rng.randfn(0,spread),rng.randfn(0,spread))*from.distance_to(aim)
	var direction = (aim-from).normalized()
	var query = PhysicsRayQueryParameters3D.create(from,from+direction*120,3,exclusions())
	query.collide_with_areas = true
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	var endpoint = from+direction*100
	if not hit.is_empty():
		endpoint = hit.position
		if hit.collider.has_meta("actor"):
			var actor = hit.collider.get_meta("actor")
			if actor.team!=team: actor.take_damage(WeaponCatalog.DATA[weapon].damage,str(hit.collider.get_meta("region","body")),self)
		else: game.effects.impact(endpoint+hit.normal*0.01)
	game.effects.tracer(from-global_basis.z*0.45,endpoint)
	game.audio.play_at(weapon,from,-5)
	cooldown = maxf(0.15,60.0/WeaponCatalog.DATA[weapon].rpm)*rng.randf_range(1,1.65)
	magazine -= 1

func take_damage(amount: float,region: String,attacker,head_multiplier: float = 3.5) -> Dictionary:
	var outcome = health.apply_damage(amount,region,head_multiplier)
	if outcome.damage>0:
		damaged_recently = 1.2
		if is_instance_valid(attacker):
			# Incoming damage gives a search location, not permission to shoot through cover.
			last_seen = attacker.global_position
			memory = 2.0
		if outcome.killed:
			deaths += 1
			respawn_left = 3
			for box in hitboxes: box.set_deferred("collision_layer",0)
			game.on_kill(attacker,self,region)
	return outcome
