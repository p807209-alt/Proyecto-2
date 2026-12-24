extends CharacterBody3D

const SPEED := 7.0
var yaw: float = 0.0
var pitch: float = -0.15
var drag_id: int = -1
var last_pos: Vector2 = Vector2.ZERO

@onready var pivot: Node3D = $CamPivot

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and drag_id == -1:
			drag_id = event.index
			last_pos = event.position
		elif not event.pressed and event.index == drag_id:
			drag_id = -1
	elif event is InputEventScreenDrag and event.index == drag_id:
		var delta_pos: Vector2 = event.position - last_pos
		last_pos = event.position
		yaw -= delta_pos.x * 0.005
		pitch = clamp(pitch - delta_pos.y * 0.004, -0.8, 0.45)
		rotation.y = yaw
		pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and drag_id == -1:
		input_dir.y = -1.0

	var dir: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if dir != Vector3.ZERO:
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * delta * 8.0)

	move_and_slide()
