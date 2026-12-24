extends Node

func _ready() -> void:
	var root := get_tree().current_scene
	if root == null:
		return

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color(0.18, 0.45, 0.85)
	mat.sky_horizon_color = Color(0.72, 0.86, 0.98)
	sky.material = mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = environment
	root.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 35, 0)
	sun.shadow_enabled = true
	root.add_child(sun)

	var ground := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	mesh_inst.mesh = plane

	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.22, 0.42, 0.20)
	mesh_inst.material_override = ground_mat
	ground.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(120, 0.2, 120)
	col.shape = shape
	col.position = Vector3(0, -0.1, 0)
	ground.add_child(col)
	root.add_child(ground)

	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(18):
		var box_body := StaticBody3D.new()
		var box_mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(rng.randf_range(2.5, 6.0), rng.randf_range(1.5, 4.0), rng.randf_range(2.5, 6.0))
		box_mesh.mesh = box
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.55, 0.50, 0.42)
		box_mesh.material_override = bmat
		box_body.add_child(box_mesh)

		var bcol := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = box.size
		bcol.shape = bshape
		box_body.add_child(bcol)

		box_body.position = Vector3(rng.randf_range(-45, 45), box.size.y * 0.5, rng.randf_range(-45, 45))
		root.add_child(box_body)

	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 0)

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
