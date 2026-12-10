extends CharacterBody3D
class_name DemoPlayer

@export var walk_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.0025

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_pivot: Node3D
var camera: Camera3D
var can_move: bool = false
var riding_bike: bool = false

func _ready() -> void:
	camera_pivot = get_node_or_null("CameraPivot") as Node3D
	camera = get_node_or_null("CameraPivot/Camera3D") as Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 8.0 * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity

	var current_speed := walk_speed * (1.7 if riding_bike else 1.0)
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3.ZERO
	if camera_pivot:
		direction = camera_pivot.global_basis * Vector3(input_dir.x, 0.0, input_dir.y)
	else:
		direction = Vector3(input_dir.x, 0.0, input_dir.y)
	direction.y = 0.0
	direction = direction.normalized()

	if direction.length() > 0.01:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, current_speed * 8.0 * delta)

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and can_move:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and can_move:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag and can_move:
		# On phones, drag on the right half of the screen to rotate the camera.
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
			_rotate_camera(event.relative)

func _rotate_camera(relative: Vector2) -> void:
	if not camera_pivot:
		return
	camera_pivot.rotate_y(-relative.x * mouse_sensitivity)
	camera_pivot.rotation.x = clamp(
		camera_pivot.rotation.x - relative.y * mouse_sensitivity,
		deg_to_rad(-35.0),
		deg_to_rad(55.0)
	)
