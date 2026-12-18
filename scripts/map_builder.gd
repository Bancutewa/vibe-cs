class_name TacticalMap
extends Node3D

var obstacles: Array[AABB] = []
var navigation_region: NavigationRegion3D
var sites = [Vector3(34,0,-27),Vector3(-34,0,-24)]
var spawns = [Vector3(-33,0,33),Vector3(34,0,-35)]
var routes = [Vector3(-34,0,25),Vector3(-34,0,5),Vector3(-34,0,-23),Vector3(-7,0,-25),Vector3(1,0,-7),Vector3(0,0,23),Vector3(32,0,26),Vector3(34,0,3),Vector3(34,0,-26),Vector3(4,0,-34)]
var materials: Dictionary = {}
var sun: DirectionalLight3D
var environment: WorldEnvironment

func build() -> void:
	name = "SiroccoTerminal"
	materials.concrete = textured(Color(0.48,0.4,0.29),Color(0.65,0.57,0.43),10.0)
	materials.plaster = textured(Color(0.52,0.59,0.56),Color(0.66,0.7,0.63),14.0)
	materials.ground = textured(Color(0.3,0.31,0.28),Color(0.43,0.42,0.35),14.0)
	materials.stone = textured(Color(0.38,0.35,0.29),Color(0.56,0.5,0.4),9.0)
	materials.wood = textured(Color(0.23,0.14,0.07),Color(0.49,0.34,0.16),5.0)
	materials.metal = Geo.material(Color(0.14,0.25,0.27),0.65,0.4)
	materials.rust = Geo.material(Color(0.43,0.18,0.075),0.55,0.6)
	materials.dark = Geo.material(Color(0.075,0.095,0.105),0.6,0.35)
	materials.trim = Geo.material(Color(0.72,0.64,0.47),0.1,0.65)
	materials.glass = Geo.material(Color(0.085,0.18,0.22),0.75,0.17)
	Geo.box(self,Vector3(0,-0.3,0),Vector3(112,0.6,96),materials.ground,true)
	materials.paving = paving_material()
	Geo.box(self,Vector3(0,0.008,0),Vector3(14,0.012,87),materials.paving)
	Geo.box(self,Vector3(32,0.009,16),Vector3(15,0.012,49),materials.paving)
	Geo.box(self,Vector3(-35,0.009,20),Vector3(13,0.012,44),materials.paving)
	wall(Vector3(0,3,-47),Vector3(112,6,2),materials.concrete)
	wall(Vector3(0,3,47),Vector3(112,6,2),materials.concrete)
	wall(Vector3(-55,3,0),Vector3(2,6,92),materials.concrete)
	wall(Vector3(55,3,0),Vector3(2,6,92),materials.concrete)
	# Four urban blocks leave long/short approaches, mid, connectors and looping routes.
	building(Vector3(-19,0,15),Vector3(17,8,23),materials.concrete,1)
	building(Vector3(17,0,14),Vector3(16,10,20),materials.plaster,2)
	building(Vector3(-17,0,-16),Vector3(17,9,21),materials.plaster,3)
	building(Vector3(17,0,-15),Vector3(15,7,18),materials.concrete,4)
	building(Vector3(-45,0,14),Vector3(11,11,18),materials.concrete,5)
	building(Vector3(45,0,-9),Vector3(11,12,20),materials.plaster,6)
	building(Vector3(0,0,39),Vector3(20,8,10),materials.plaster,7)
	# Roofed tunnel, open at both ends. Ground navigation passes through it.
	wall(Vector3(-42,2.5,-8),Vector3(1,5,24),materials.stone)
	wall(Vector3(-29,2.5,-8),Vector3(1,5,24),materials.stone)
	Geo.box(self,Vector3(-35.5,5.1,-8),Vector3(14,0.8,24),materials.stone,true)
	for z in range(-18,5,5):
		Geo.box(self,Vector3(-35.5,4.65,z),Vector3(12,0.45,0.4),materials.trim)
		var lamp = OmniLight3D.new()
		lamp.light_color = Color(1.0,0.69,0.36)
		lamp.light_energy = 1.6
		lamp.omni_range = 8
		add_child(lamp)
		lamp.position = Vector3(-35.5,4.25,z)
		Geo.sphere(self,lamp.position,0.13,Geo.material(Color(1,0.75,0.4)))
	for site_index in range(2):
		var p: Vector3 = sites[site_index]
		var marking = Geo.material(Color(0.8,0.36,0.11) if site_index == 0 else Color(0.27,0.58,0.64))
		for side in [-1,1]:
			Geo.box(self,p+Vector3(side*6,0.016,0),Vector3(0.12,0.025,11),marking)
			Geo.box(self,p+Vector3(0,0.016,side*5.5),Vector3(12,0.025,0.12),marking)
		Geo.text(self,"A / 01" if site_index == 0 else "B / 02",p+Vector3(0,0.03,0),Color(0.9,0.56,0.2),110).rotation.x = -PI/2
		container_at(p+Vector3(-3,0,-1),site_index==0)
		crate(p+Vector3(4,0,3),Vector3(2.3,2.1,2.3))
	for p in [Vector3(1,0,5),Vector3(-4,0,-7),Vector3(32,0,14),Vector3(-35,0,27),Vector3(4,0,-34),Vector3(42,0,30),Vector3(-9,0,29)]:
		crate(p,Vector3(2.5,2.5,2.5))
		if int(p.x) % 2 == 0:
			crate(p+Vector3(2.4,0,0.7),Vector3(1.6,1.7,1.8))
	for p in [Vector3(6,0,22),Vector3(-31,0,12),Vector3(30,0,-7),Vector3(-46,0,-28),Vector3(40,0,4),Vector3(-3,0,-31)]:
		barrel(p)
		barrel(p+Vector3(1.05,0,0.4))
	# A real staircase and accessible maintenance platform.
	for i in range(10):
		Geo.box(self,Vector3(47,0.15+i*0.15,26-i*0.5),Vector3(4,0.3+i*0.3,0.5),materials.stone,true)
	Geo.box(self,Vector3(47,1.4,17),Vector3(6,2.8,8),materials.concrete,true)
	obstacles.append(AABB(Vector3(43,0,12),Vector3(8,4,15)))
	# Architectural clutter is authored here, shared materials keep batches manageable.
	for x in [-50,50]:
		for z in [-35,-5,30]:
			var pole = Geo.cylinder(self,Vector3(x,3,z),0.09,6,materials.dark)
			Geo.box(self,Vector3(x-0.8,5.9,z),Vector3(1.7,0.1,0.12),materials.dark)
			Geo.box(self,Vector3(x-1.4,5.8,z),Vector3(0.6,0.12,0.35),materials.trim)
	for i in range(18):
		Geo.box(self,Vector3(0,0.015,-42+i*4.8),Vector3(0.12,0.02,2.3),materials.trim)
	Geo.text(self,"SIROCCO   /   FREIGHT TERMINAL",Vector3(0,5.5,33.88),Color(0.9,0.86,0.72),72)
	Geo.text(self,"LONG A  >",Vector3(8.98,2.8,14),Color(0.94,0.59,0.22),52,-PI/2)
	Geo.text(self,"B  /  TUNNELS",Vector3(-28.43,3.2,-7),Color(0.65,0.82,0.87),48,PI/2)
	Geo.text(self,"MID / 05",Vector3(-8.45,3,2.95),Color(0.8,0.78,0.64),52)
	architectural_detail()
	batch_geometry()
	create_lighting()
	create_navigation()

func paving_material() -> StandardMaterial3D:
	var image = Image.create(256,256,false,Image.FORMAT_RGB8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 823
	for y in range(256):
		for x in range(256):
			var row = y/32
			var bx = (x+(16 if row%2==0 else 0))%64
			var joint = bx<2 or y%32<2
			var color = Color(0.17,0.19,0.18) if joint else Color(0.35,0.36,0.32)*rng.randf_range(0.9,1.1)
			image.set_pixel(x,y,color)
	image.generate_mipmaps()
	var mat = Geo.material(Color.WHITE,0.05,0.9)
	mat.albedo_texture = ImageTexture.create_from_image(image)
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.33,0.33,0.33)
	var bump = image.duplicate()
	bump.bump_map_to_normal_map(3)
	mat.normal_enabled = true
	mat.normal_texture = ImageTexture.create_from_image(bump)
	mat.normal_scale = 0.5
	return mat

func architectural_detail() -> void:
	var awning = Geo.material(Color(0.22,0.36,0.32),0,0.95)
	var cable = Geo.material(Color(0.055,0.06,0.055),0.4,0.7)
	# Shaded storefronts, door frames, shutters and a tunnel's curved stone ribs.
	for z in [-17.0,-6.0,10.0,20.0]:
		var x = -10.35 if z>0 else 9.35
		var direction = 1 if z>0 else -1
		Geo.box(self,Vector3(x,1.35,z),Vector3(0.14,2.7,1.8),materials.dark)
		for side in [-1,1]:
			Geo.box(self,Vector3(x+direction*0.1,1.5,z+side*1.1),Vector3(0.3,3,0.28),materials.trim)
		Geo.box(self,Vector3(x+direction*0.75,3.2,z),Vector3(2,0.16,3.2),awning).rotation.z = direction*0.12
		for side in [-1,1]:
			var brace = Geo.cylinder(self,Vector3(x+direction*0.65,2.75,z+side*1.4),0.035,1.4,materials.dark,8)
			brace.rotation.z = direction*0.75
	for end in [-20.3,4.3]:
		for i in range(13):
			var angle = PI*float(i)/12
			var arch = Geo.box(self,Vector3(-35.5+cos(angle)*5.8,2+sin(angle)*2.6,end),Vector3(0.9,0.42,0.55),materials.trim)
			arch.rotation.z = angle+PI/2
	for z in [-31,29]:
		var a = Vector3(-25,8,z)
		var b = Vector3(25,9,z)
		for i in range(16):
			var t0 = i/16.0
			var t1 = (i+1)/16.0
			var start = a.lerp(b,t0)-Vector3.UP*sin(t0*PI)*2
			var end = a.lerp(b,t1)-Vector3.UP*sin(t1*PI)*2
			var n = Geo.cylinder(self,(start+end)/2,0.018,start.distance_to(end),cable,6)
			n.quaternion = Quaternion(Vector3.UP,(end-start).normalized())
	# A skyline is outside gameplay bounds; the combat layout remains original.
	for i in range(13):
		var x = -66+i*11
		var height = 9+(i*7)%16
		Geo.box(self,Vector3(x,height/2,-62-(i%3)*4),Vector3(8,height,10),materials.stone)
		Geo.box(self,Vector3(x,height+0.2,-62-(i%3)*4),Vector3(8.5,0.4,10.5),materials.trim)
		for y in range(3,height,3):
			for dx in [-2,0,2]: Geo.box(self,Vector3(x+dx,y,-56.9-(i%3)*4),Vector3(0.65,1.2,0.08),materials.dark)
	# Roof tanks, drain grates, hazard strips, vents and small rubbish clusters.
	for p in [Vector3(-19,8.8,15),Vector3(17,10.8,14),Vector3(-17,9.8,-16)]:
		Geo.cylinder(self,p+Vector3(3,0.6,0),1.15,1.6,materials.metal,24)
		Geo.cylinder(self,p+Vector3(3,1.45,0),1.22,0.13,materials.dark,24)
		for j in range(4): Geo.cylinder(self,p+Vector3(2.3+(j%2)*1.4,-0.15,-0.7+(j/2)*1.4),0.06,0.8,materials.dark,8)
	for z in [-25,-1,25]:
		Geo.box(self,Vector3(6,0.025,z),Vector3(0.8,0.025,1.4),materials.dark)
		for k in range(7): Geo.box(self,Vector3(6,0.045,z-0.6+k*0.18),Vector3(0.8,0.025,0.05),materials.metal)
	for i in range(25):
		var p = Vector3(-6.7+(i%3)*0.12,0.05,-37+i*2.9)
		Geo.box(self,p,Vector3(0.17,0.035,0.13),materials.stone).rotation.y = i*1.3

func batch_geometry() -> void:
	var groups: Dictionary = {}
	var originals: Array[MeshInstance3D] = []
	for child in get_children():
		if not child is MeshInstance3D: continue
		var instance: MeshInstance3D = child
		if instance.mesh==null or instance.material_override==null: continue
		var key = "%s:%s:%s"%[instance.material_override.get_instance_id(),floori(instance.position.x/24),floori(instance.position.z/24)]
		if not groups.has(key): groups[key] = {"surface":SurfaceTool.new(),"mat":instance.material_override}
		var tool: SurfaceTool = groups[key].surface
		# append_from starts the tool internally for an empty surface.
		if not groups[key].has("started"):
			tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			groups[key].started = true
		tool.append_from(instance.mesh,0,instance.transform)
		originals.append(instance)
	for group in groups.values():
		var n = MeshInstance3D.new()
		n.mesh = group.surface.commit()
		n.material_override = group.mat
		add_child(n)
	for instance in originals:
		for child in instance.get_children(): child.reparent(self,true)
		remove_child(instance)
		instance.queue_free()

func textured(a: Color,b: Color,frequency: float) -> StandardMaterial3D:
	var m = Geo.material(Color.WHITE,0,0.87)
	var noise = FastNoiseLite.new()
	noise.seed = 8361
	noise.frequency = frequency/256.0
	var texture = NoiseTexture2D.new()
	texture.width = 256
	texture.height = 256
	texture.seamless = true
	texture.noise = noise
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([a,b])
	texture.color_ramp = gradient
	m.albedo_texture = texture
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.4,0.4,0.4)
	var normal = NoiseTexture2D.new()
	normal.width = 256
	normal.height = 256
	normal.noise = noise
	normal.as_normal_map = true
	normal.bump_strength = 2.0
	m.normal_enabled = true
	m.normal_texture = normal
	m.normal_scale = 0.3
	return m

func wall(p: Vector3,s: Vector3,m: Material) -> void:
	Geo.box(self,p,s,m,true)
	obstacles.append(AABB(p-Vector3(s.x/2, p.y, s.z/2),Vector3(s.x,8,s.z)))

func building(p: Vector3,s: Vector3,m: Material,variant: int) -> void:
	wall(p+Vector3(0,s.y/2,0),s,m)
	Geo.box(self,p+Vector3(0,s.y+0.12,0),Vector3(s.x+0.5,0.3,s.z+0.5),materials.trim)
	Geo.box(self,p+Vector3(0,0.28,0),Vector3(s.x+0.15,0.56,s.z+0.15),materials.stone)
	for face in [-1,1]:
		for x in range(-int(s.x/2)+2,int(s.x/2),3):
			for y in [3.0,6.0]:
				if y > s.y-1: continue
				Geo.box(self,p+Vector3(x,y,face*(s.z/2+0.04)),Vector3(1.2,1.6,0.12),materials.dark)
				Geo.box(self,p+Vector3(x,y,face*(s.z/2+0.12)),Vector3(1.0,1.4,0.08),materials.glass)
				Geo.box(self,p+Vector3(x,y-0.85,face*(s.z/2+0.18)),Vector3(1.5,0.13,0.35),materials.trim)
				Geo.box(self,p+Vector3(x,y,face*(s.z/2+0.18)),Vector3(0.055,1.45,0.06),materials.trim)
		for y in [0.8,s.y-0.8]:
			Geo.box(self,p+Vector3(0,y,face*(s.z/2+0.03)),Vector3(s.x,0.12,0.12),materials.stone)
	Geo.box(self,p+Vector3(-2,1.45,s.z/2+0.12),Vector3(1.6,2.9,0.15),materials.wood)
	Geo.box(self,p+Vector3(-1.45,1.35,s.z/2+0.24),Vector3(0.1,0.12,0.1),materials.trim)
	Geo.text(self,"SECTOR %02d" % variant,p+Vector3(2,2,s.z/2+0.2),Color(0.34,0.34,0.29),40)
	for j in range(2):
		Geo.box(self,p+Vector3(j*2-1,s.y+0.6,1),Vector3(1.4,0.8,1.1),materials.metal)
		for k in range(5):
			Geo.box(self,p+Vector3(j*2-1,s.y+0.6,1.56+k*0.001),Vector3(1.2,0.035,0.03),materials.dark).position.y += k*0.12-0.24
	Geo.cylinder(self,p+Vector3(s.x/2+0.12,s.y/2,-s.z/2+1),0.07,s.y,materials.rust)

func crate(p: Vector3,s: Vector3) -> void:
	wall(p+Vector3(0,s.y/2,0),s,materials.wood)
	for sign_value in [-1,1]:
		for y in [0.15,s.y-0.15]:
			Geo.box(self,p+Vector3(0,y,sign_value*(s.z/2+0.025)),Vector3(s.x+0.08,0.18,0.08),materials.trim)
		for x in [-s.x/2+0.12,s.x/2-0.12]:
			Geo.box(self,p+Vector3(x,s.y/2,sign_value*(s.z/2+0.04)),Vector3(0.16,s.y,0.1),materials.trim)
	for i in range(1,5):
		Geo.box(self,p+Vector3(-s.x/2+s.x*i/5.0,s.y/2,s.z/2+0.012),Vector3(0.014,s.y,0.02),materials.dark)

func container_at(p: Vector3,orange: bool) -> void:
	var m = materials.rust if orange else materials.metal
	wall(p+Vector3(0,1.45,0),Vector3(6,2.9,2.5),m)
	for i in range(18):
		for side in [-1,1]:
			Geo.box(self,p+Vector3(-2.85+i*0.33,1.45,side*1.27),Vector3(0.055,2.7,0.07),m)
	for x in [-2.9,2.9]:
		for z in [-1.23,1.23]:
			Geo.box(self,p+Vector3(x,1.45,z),Vector3(0.1,3,0.12),materials.dark)
	Geo.text(self,"ST  /  8316",p+Vector3(0,1.8,1.32),Color(0.9,0.86,0.72),46)

func barrel(p: Vector3) -> void:
	var n = Geo.cylinder(self,p+Vector3(0,0.63,0),0.46,1.26,materials.metal,18)
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	var cylinder_shape = CylinderShape3D.new()
	cylinder_shape.radius = 0.46
	cylinder_shape.height = 1.26
	shape.shape = cylinder_shape
	body.add_child(shape)
	n.add_child(body)
	obstacles.append(AABB(p-Vector3(0.48,0,0.48),Vector3(0.96,2,0.96)))
	for y in [0.12,0.37,0.97,1.16]:
		Geo.cylinder(self,p+Vector3(0,y,0),0.475,0.05,materials.dark,18)

func create_navigation() -> void:
	navigation_region = NavigationRegion3D.new()
	add_child(navigation_region)
	var mesh = NavigationMesh.new()
	mesh.agent_radius = 0.42
	var vertices = PackedVector3Array()
	var polygons: Array[PackedInt32Array] = []
	var index: Dictionary = {}
	# Ground-plane navmesh is generated from collision footprints, not scripted bot paths.
	for x in range(-52,52,2):
		for z in range(-44,44,2):
			var cell = AABB(Vector3(x,0,z),Vector3(2,1,2))
			var blocked = false
			for bounds in obstacles:
				if bounds.grow(0.48).intersects(cell):
					blocked = true
					break
			if blocked: continue
			var polygon = PackedInt32Array()
			for offset in [Vector2i(0,0),Vector2i(0,2),Vector2i(2,2),Vector2i(2,0)]:
				var key = Vector2i(x+offset.x,z+offset.y)
				if not index.has(key):
					index[key] = vertices.size()
					vertices.append(Vector3(key.x,0.06,key.y))
				polygon.append(index[key])
			polygons.append(polygon)
	mesh.vertices = vertices
	for polygon in polygons: mesh.add_polygon(polygon)
	navigation_region.navigation_mesh = mesh

func create_lighting() -> void:
	environment = WorldEnvironment.new()
	var env = Environment.new()
	var sky = Sky.new()
	var sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.14,0.32,0.51)
	sky_material.sky_horizon_color = Color(0.77,0.8,0.76)
	sky_material.ground_horizon_color = Color(0.65,0.66,0.57)
	sky_material.ground_bottom_color = Color(0.23,0.25,0.24)
	sky.sky_material = sky_material
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color(0.72,0.8,0.94)
	env.ambient_light_energy = 0.4
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.72,0.74,0.67)
	env.fog_density = 0.002
	env.fog_sky_affect = 0.15
	environment.environment = env
	add_child(environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-47,-32,0)
	sun.light_color = Color(1,0.9,0.72)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110
	add_child(sun)
	var probe = ReflectionProbe.new()
	probe.position = Vector3(0,5,0)
	probe.size = Vector3(110,24,94)
	probe.intensity = 0.65
	add_child(probe)

func clear_line(a: Vector3,b: Vector3,exclude: Array[RID] = []) -> bool:
	var query = PhysicsRayQueryParameters3D.create(a,b,1,exclude)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func navigable(p: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,p)
