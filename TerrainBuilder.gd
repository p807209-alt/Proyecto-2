extends Node

func _ready() -> void:
	var root := get_tree().current_scene
	if root == null:
		return

	# Cielo y luz cálida estilo isla
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color(0.14, 0.44, 0.86)
	mat.sky_horizon_color = Color(0.78, 0.88, 0.94)
	sky.material = mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = environment
	root.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 32, 0)
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	root.add_child(sun)

	# Suelo base (pasto) + franja de arena/costa
	var ground := StaticBody3D.new()
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(220, 220)
	ground_mesh.mesh = plane
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.24, 0.47, 0.22)
	ground_mesh.material_override = gmat
	ground.add_child(ground_mesh)

	var gcol := CollisionShape3D.new()
	var gshape := BoxShape3D.new()
	gshape.size = Vector3(220, 0.2, 220)
	gcol.shape = gshape
	gcol.position = Vector3(0, -0.1, 0)
	ground.add_child(gcol)
	root.add_child(ground)

	# Calles en cruz (estilo pueblo / rotación de zona)
	for road_data in [
		[Vector3(0, 0.03, 0), Vector3(14, 0.04, 180)],
		[Vector3(0, 0.03, 0), Vector3(180, 0.04, 14)],
		[Vector3(0, 0.04, 0), Vector3(28, 0.05, 28)]
	]:
		var r_mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = road_data[1]
		r_mesh.mesh = box
		r_mesh.position = road_data[0]
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(0.26, 0.27, 0.29) if road_data[1].y < 0.045 else Color(0.45, 0.40, 0.33)
		r_mesh.material_override = rmat
		root.add_child(r_mesh)

	# Casas simples (4 muros + techo, dejando huecos de entrada)
	var house_positions := [
		Vector3(-24, 0, -24),
		Vector3(26, 0, -22),
		Vector3(-28, 0, 25),
		Vector3(24, 0, 28),
		Vector3(0, 0, -48)
	]
	for hp in house_positions:
		_add_house(root, hp)

	# Bardas / cobertura baja tipo compound
	var rng := RandomNumberGenerator.new()
	rng.seed = 108
	for i in range(16):
		var wall := StaticBody3D.new()
		var wmesh := MeshInstance3D.new()
		var wbox := BoxMesh.new()
		wbox.size = Vector3(rng.randf_range(4.0, 8.0), 1.35, 0.5)
		wmesh.mesh = wbox
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(0.68, 0.63, 0.55)
		wmesh.material_override = wmat
		wall.add_child(wmesh)

		var wcol := CollisionShape3D.new()
		var wshape := BoxShape3D.new()
		wshape.size = wbox.size
		wcol.shape = wshape
		wall.add_child(wcol)

		var angle := rng.randf_range(0, TAU)
		var dist := rng.randf_range(16, 78)
		wall.position = Vector3(cos(angle) * dist, 0.675, sin(angle) * dist)
		wall.rotation.y = rng.randf_range(0, PI)
		root.add_child(wall)

	# Árboles low-poly fuera de las calles
	for i in range(36):
		var pos := Vector3(rng.randf_range(-95, 95), 0, rng.randf_range(-95, 95))
		if abs(pos.x) < 11 or abs(pos.z) < 11:
			continue
		_add_tree(root, pos, rng.randf_range(0.8, 1.4))

	# Cerro / referencia en el borde
	var hill := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 12
	cyl.bottom_radius = 28
	cyl.height = 14
	hill.mesh = cyl
	hill.position = Vector3(0, 7, -98)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.28, 0.45, 0.25)
	hill.material_override = hmat
	root.add_child(hill)

	# Personaje TPS
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 12)

	var p_mesh := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.45
	cap.height = 1.8
	p_mesh.mesh = cap
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.15, 0.65, 0.95)
	p_mesh.material_override = pmat
	player.add_child(p_mesh)

	var visor := MeshInstance3D.new()
	var vmesh := BoxMesh.new()
	vmesh.size = Vector3(0.5, 0.25, 0.35)
	visor.mesh = vmesh
	visor.position = Vector3(0, 0.55, -0.35)
	player.add_child(visor)

	var p_col := CollisionShape3D.new()
	var p_shape := CapsuleShape3D.new()
	p_shape.radius = 0.45
	p_shape.height = 1.8
	p_col.shape = p_shape
	player.add_child(p_col)

	var pivot := Node3D.new()
	pivot.name = "CamPivot"
	pivot.position = Vector3(0, 1.4, 0)
	player.add_child(pivot)

	var cam := Camera3D.new()
	cam.position = Vector3(0.8, 0.8, 5.5)
	cam.look_at_from_position(cam.position, Vector3(0, 1.2, 0), Vector3.UP)
	pivot.add_child(cam)

	player.set_script(preload("res://PlayerMove.gd"))
	root.add_child(player)

func _add_house(root: Node, origin: Vector3) -> void:
	var house := Node3D.new()
	house.position = origin
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.86, 0.82, 0.74)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.58, 0.24, 0.18)

	var parts := [
		[Vector3(0, 1.6, -4.5), Vector3(9.6, 3.2, 0.4), wall_mat],
		[Vector3(-4.6, 1.6, 0), Vector3(0.4, 3.2, 9.0), wall_mat],
		[Vector3(4.6, 1.6, 0), Vector3(0.4, 3.2, 9.0), wall_mat],
		[Vector3(-3.1, 1.6, 4.5), Vector3(3.2, 3.2, 0.4), wall_mat],
		[Vector3(3.1, 1.6, 4.5), Vector3(3.2, 3.2, 0.4), wall_mat],
		[Vector3(0, 3.45, 0), Vector3(10.6, 0.5, 10.2), roof_mat]
	]
	for p in parts:
		var body := StaticBody3D.new()
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = p[1]
		mesh.mesh = box
		mesh.material_override = p[2]
		body.add_child(mesh)

		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = p[1]
		col.shape = shape
		body.add_child(col)
		body.position = p[0]
		house.add_child(body)
	root.add_child(house)

func _add_tree(root: Node, pos: Vector3, scale_f: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f

	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.32
	cyl.height = 2.4
	trunk.mesh = cyl
	trunk.position = Vector3(0, 1.2, 0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.36, 0.23, 0.14)
	trunk.material_override = tmat
	tree.add_child(trunk)

	var crown := MeshInstance3D.new()
	var cone := ConeMesh.new()
	cone.bottom_radius = 1.9
	cone.height = 3.8
	crown.mesh = cone
	crown.position = Vector3(0, 3.8, 0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.16, 0.42, 0.19)
	crown.material_override = cmat
	tree.add_child(crown)
	root.add_child(tree)
