class_name Geo
extends RefCounted

static func material(color: Color, metal: float = 0.0, rough: float = 0.7) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	return m

static func box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, collide: bool = false) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = mat
	parent.add_child(node)
	node.position = pos
	if collide:
		var body = StaticBody3D.new()
		body.collision_layer = 1
		var shape = CollisionShape3D.new()
		var bounds = BoxShape3D.new()
		bounds.size = size
		shape.shape = bounds
		body.add_child(shape)
		node.add_child(body)
	return node

static func cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material, sides: int = 12) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

static func sphere(parent: Node3D, pos: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	var mesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

static func bevelled(parent: Node3D,pos: Vector3,size: Vector3,mat: Material,bevel: float = 0.012) -> MeshInstance3D:
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x = size.x/2
	var y = size.y/2
	var z = size.z/2
	var b = minf(bevel,minf(x,y)*0.4)
	var profile = [Vector2(-x+b,-y),Vector2(x-b,-y),Vector2(x,-y+b),Vector2(x,y-b),Vector2(x-b,y),Vector2(-x+b,y),Vector2(-x,y-b),Vector2(-x,-y+b)]
	for i in range(8):
		var a: Vector2 = profile[i]
		var c: Vector2 = profile[(i+1)%8]
		for vertex in [Vector3(a.x,a.y,-z),Vector3(c.x,c.y,-z),Vector3(c.x,c.y,z),Vector3(a.x,a.y,-z),Vector3(c.x,c.y,z),Vector3(a.x,a.y,z),Vector3.ZERO+Vector3(0,0,-z),Vector3(c.x,c.y,-z),Vector3(a.x,a.y,-z),Vector3(0,0,z),Vector3(a.x,a.y,z),Vector3(c.x,c.y,z)]: tool.add_vertex(vertex)
	tool.generate_normals()
	var n = MeshInstance3D.new()
	n.mesh = tool.commit()
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

static func text(parent: Node3D, value: String, pos: Vector3, color: Color, size: int = 64, angle: float = 0.0) -> Label3D:
	var l = Label3D.new()
	l.text = value
	l.font_size = size
	l.pixel_size = 0.012
	l.modulate = color
	l.outline_size = 3
	l.no_depth_test = false
	parent.add_child(l)
	l.position = pos
	l.rotation.y = angle
	return l

static func hitbox(parent: Node3D, pos: Vector3, size: Vector3, region: String) -> Area3D:
	var a = Area3D.new()
	a.collision_layer = 2
	a.collision_mask = 0
	a.monitoring = false
	a.set_meta("actor", parent)
	a.set_meta("region", region)
	var shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	a.add_child(shape)
	parent.add_child(a)
	a.position = pos
	return a

static func rifle_model(parent: Node3D, id: String, first_person: bool = false) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)
	var gun = WeaponCatalog.get_weapon(id)
	var steel = material(Color(0.075,0.085,0.095),0.82,0.28)
	var trim = material(Color(0.22,0.24,0.25),0.8,0.3)
	var accent = material(gun.color,0.15,0.45)
	var pistol = id == "Desert Eagle"
	var length = 0.26 if pistol else 0.63
	bevelled(root,Vector3(0,0,-0.07),Vector3(0.085,0.105,length),trim if pistol else steel)
	bevelled(root,Vector3(0,-0.11,0.08),Vector3(0.069,0.18,0.09),accent).rotation.x = -0.22
	box(root,Vector3(0,-0.074,0.018),Vector3(0.07,0.025,0.13),steel)
	if not pistol:
		bevelled(root,Vector3(0,0.005,0.34),Vector3(0.085,0.13,0.24),accent)
		box(root,Vector3(0,-0.035,0.47),Vector3(0.1,0.16,0.03),steel)
		bevelled(root,Vector3(0,-0.135,-0.07),Vector3(0.068,0.21,0.12),trim).rotation.x = 0.19 if id == "AK-47" else 0.03
		bevelled(root,Vector3(0,-0.005,-0.33),Vector3(0.09,0.085,0.24),accent)
		for j in range(3):
			for side in [-1,1]: box(root,Vector3(side*0.035,-0.13,-0.1+j*0.032),Vector3(0.007,0.16,0.006),steel)
		var barrel = cylinder(root,Vector3(0,0.012,-0.53),0.019,0.3,steel)
		barrel.rotation.x = PI/2
		if id == "M4A1-S":
			cylinder(root,Vector3(0,0.012,-0.74),0.031,0.18,steel).rotation.x = PI/2
		if id == "AWP":
			box(root,Vector3(0,0.1,-0.01),Vector3(0.06,0.08,0.15),steel)
			cylinder(root,Vector3(0,0.16,-0.04),0.042,0.32,steel).rotation.x = PI/2
			var glass = material(Color(0.08,0.35,0.4),0.7,0.09)
			cylinder(root,Vector3(0,0.16,0.125),0.038,0.006,glass).rotation.x = PI/2
		else:
			box(root,Vector3(0,0.085,-0.02),Vector3(0.045,0.055,0.055),steel)
			box(root,Vector3(0,0.085,-0.44),Vector3(0.023,0.08,0.035),steel)
		for i in range(7):
			box(root,Vector3(0,0.055,-0.31 + i*0.026),Vector3(0.096,0.016,0.009),trim)
		for side in [-1,1]:
			for i in range(3):
				cylinder(root,Vector3(side*0.045,0.01,-0.1+i*0.065),0.008,0.006,trim,8).rotation.z = PI/2
	if first_person:
		var glove = material(Color(0.07,0.085,0.08),0,0.9)
		var sleeve = material(Color(0.22,0.26,0.2),0,0.96)
		var hand = cylinder(root,Vector3(0.045,-0.21,0.19),0.052,0.32,sleeve)
		hand.rotation.x = -0.7
		sphere(root,Vector3(0.01,-0.095,0.12),0.065,glove)
		if not pistol:
			cylinder(root,Vector3(-0.12,-0.18,-0.12),0.055,0.36,sleeve).rotation.z = -0.55
			sphere(root,Vector3(-0.055,-0.075,-0.26),0.06,glove)
	return root
