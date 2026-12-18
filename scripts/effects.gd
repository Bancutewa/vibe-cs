class_name TacticalEffects
extends Node3D

var game
var tracers: Array[Dictionary] = []
var impacts: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var shells: Array[Dictionary] = []
var quality: int = 2
var cursor: int = 0
var smoke_material: StandardMaterial3D

func setup(owner_game) -> void:
	game = owner_game
	var tracer_mat = Geo.material(Color(1,0.68,0.24))
	tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tracer_mat.emission_enabled = true
	tracer_mat.emission = Color(1,0.5,0.12)
	for i in range(128):
		var n = Geo.box(self,Vector3.ZERO,Vector3(0.014,0.014,1),tracer_mat)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.hide()
		tracers.append({"node":n,"life":0.0})
	var impact_mat = Geo.material(Color(0.055,0.05,0.043))
	for i in range(100):
		var n = Geo.sphere(self,Vector3.ZERO,0.055,impact_mat)
		n.hide()
		impacts.append({"node":n,"life":0.0})
	var brass = Geo.material(Color(0.69,0.48,0.13),0.8,0.3)
	for i in range(40):
		var n = Geo.cylinder(self,Vector3.ZERO,0.013,0.055,brass,6)
		n.hide()
		shells.append({"node":n,"life":0.0,"velocity":Vector3.ZERO})
	for i in range(24):
		var emitter = GPUParticles3D.new()
		emitter.emitting = false
		emitter.one_shot = true
		emitter.explosiveness = 0.7
		emitter.amount = 72
		emitter.lifetime = 2
		emitter.visibility_aabb = AABB(Vector3(-10,-3,-10),Vector3(20,18,20))
		var quad = QuadMesh.new()
		quad.size = Vector2(0.4,0.4)
		emitter.draw_pass_1 = quad
		add_child(emitter)
		particles.append({"node":emitter,"life":0.0,"kind":""})

func tracer(a: Vector3,b: Vector3) -> void:
	var item = tracers[cursor%tracers.size()]
	cursor += 1
	item.life = 0.065
	var n: Node3D = item.node
	n.show()
	n.global_position = (a+b)*0.5
	if a.distance_to(b)>0.01: n.look_at(b,Vector3.UP)
	n.scale = Vector3(1,1,maxf(0.01,a.distance_to(b)))

func impact(p: Vector3) -> void:
	var item = impacts[cursor%impacts.size()]
	item.node.global_position = p
	item.node.show()
	item.life = 16.0
	if quality>0 and cursor%3==0: burst(p,"spark",0.45)

func shell(p: Vector3,direction: Vector3) -> void:
	var item = shells[cursor%shells.size()]
	item.node.global_position = p
	item.node.show()
	item.life = 2.0
	item.velocity = direction*2+Vector3(0,1.7,0)

func burst(p: Vector3,kind: String,duration: float = 2.0) -> void:
	var item: Dictionary = {}
	for candidate in particles:
		if candidate.life <= 0:
			item = candidate
			break
	if item.is_empty(): item = particles[cursor%particles.size()]
	var n: GPUParticles3D = item.node
	n.emitting = false
	n.global_position = p
	n.lifetime = duration
	n.amount = (24 if quality==0 else (64 if quality==1 else (110 if quality==2 else 180)))
	n.explosiveness = 0.85
	var pm = ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 180
	pm.initial_velocity_min = 1
	pm.initial_velocity_max = 6
	pm.gravity = Vector3(0,-5,0)
	pm.scale_min = 0.15
	pm.scale_max = 0.5
	pm.color = Color(1,0.55,0.12,1)
	var mat = StandardMaterial3D.new()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	if kind == "smoke":
		n.explosiveness = 0.15
		pm.initial_velocity_min = 0.3
		pm.initial_velocity_max = 1.3
		pm.gravity = Vector3(0,0.06,0)
		pm.scale_min = 4
		pm.scale_max = 7
		pm.color = Color(0.63,0.64,0.61,0.65)
	elif kind == "fire":
		pm.gravity = Vector3(0,0.6,0)
		pm.initial_velocity_max = 1.4
		pm.scale_min = 0.9
		pm.scale_max = 2.2
		pm.color = Color(1,0.23,0.025,0.85)
		n.explosiveness = 0.1
	elif kind == "explosion":
		pm.initial_velocity_max = 12
		pm.scale_min = 1
		pm.scale_max = 3
	else:
		pm.scale_min = 0.06
		pm.scale_max = 0.2
	var fade = Gradient.new()
	fade.set_color(0,Color.WHITE)
	fade.set_color(1,Color(1,1,1,0))
	var gradient_texture = GradientTexture1D.new()
	gradient_texture.gradient = fade
	pm.color_ramp = gradient_texture
	# A soft radial texture avoids opaque square particle silhouettes.
	var gradient2 = Gradient.new()
	gradient2.set_color(0,Color.WHITE)
	gradient2.set_color(1,Color(1,1,1,0))
	var soft = GradientTexture2D.new()
	soft.gradient = gradient2
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5,0.5)
	soft.fill_to = Vector2(1,0.5)
	mat.albedo_texture = soft
	n.material_override = mat
	n.process_material = pm
	item.life = duration
	item.kind = kind
	n.restart()
	n.emitting = true

func particle_budget() -> int:
	var count = 0
	for item in particles:
		if item.life>0: count += item.node.amount
	return count

func smoke_blocks(a: Vector3,b: Vector3) -> bool:
	var ab = b-a
	for item in particles:
		if item.life>0 and item.kind == "smoke":
			var p: Vector3 = item.node.global_position
			var t = clampf((p-a).dot(ab)/maxf(0.001,ab.length_squared()),0,1)
			if (a+ab*t).distance_to(p)<4.5: return true
	return false

func _process(delta: float) -> void:
	for list in [tracers,impacts]:
		for item in list:
			if item.life>0:
				item.life -= delta
				if item.life<=0: item.node.hide()
	for item in particles:
		if item.life>0: item.life -= delta
	for item in shells:
		if item.life<=0: continue
		item.life -= delta
		item.velocity.y -= delta*9.8
		item.node.position += item.velocity*delta
		item.node.rotate_x(delta*12)
		if item.node.position.y<0.08:
			item.node.position.y = 0.08
			item.velocity *= Vector3(0.7,-0.3,0.7)
		if item.life<=0: item.node.hide()
