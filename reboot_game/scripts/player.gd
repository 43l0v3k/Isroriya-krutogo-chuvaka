extends CharacterBody3D
class_name DemoPlayer

@export var walk_speed: float = 4.8
@export var sprint_speed: float = 7.2
@export var jump_velocity: float = 4.6
@export_range(0.001, 0.01, 0.0005) var mouse_sensitivity: float = 0.004
@export var camera_smoothing: float = 14.0
@export var acceleration: float = 18.0
@export var deceleration: float = 22.0

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_pivot: Node3D
var camera: Camera3D
var can_move: bool = false
var riding_bike: bool = false
var target_yaw: float = 0.0
var target_pitch: float = -0.12
var character_visual: Node3D

func _ready() -> void:
	camera_pivot = get_node_or_null("CameraPivot") as Node3D
	camera = get_node_or_null("CameraPivot/Camera3D") as Camera3D
	character_visual = get_node_or_null("HumanoidVisual") as Node3D
	if camera_pivot:
		target_yaw = camera_pivot.rotation.y
		target_pitch = camera_pivot.rotation.x
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if camera_pivot:
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, target_yaw, 1.0 - exp(-camera_smoothing * delta))
		camera_pivot.rotation.x = lerp_angle(camera_pivot.rotation.x, target_pitch, 1.0 - exp(-camera_smoothing * delta))

	if character_visual:
		var horizontal_speed := Vector2(velocity.x, velocity.z).length()
		var bob := sin(Time.get_ticks_msec() * 0.012) * 0.035 if can_move and is_on_floor() and horizontal_speed > 0.5 else 0.0
		character_visual.position.y = lerp(character_visual.position.y, bob, 1.0 - exp(-12.0 * delta))
	if camera:
		var target_fov := 78.0 if can_move and Input.is_action_pressed("sprint") else 72.0
		camera.fov = lerp(camera.fov, target_fov, 1.0 - exp(-5.0 * delta))
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif can_move and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	if not can_move:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
		move_and_slide()
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis_yaw := target_yaw
	var forward := Vector3(-sin(basis_yaw), 0.0, -cos(basis_yaw))
	var right := Vector3(-forward.z, 0.0, forward.x)
	var direction := (right * input_dir.x - forward * input_dir.y).normalized()
	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if riding_bike:
		current_speed *= 1.55

	if direction.length() > 0.01:
		velocity.x = move_toward(velocity.x, direction.x * current_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * current_speed, acceleration * delta)
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-12.0 * delta))
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.38:
			_rotate_camera(event.relative)

func _rotate_camera(relative: Vector2) -> void:
	target_yaw -= relative.x * mouse_sensitivity
	target_pitch = clamp(target_pitch - relative.y * mouse_sensitivity, deg_to_rad(-28.0), deg_to_rad(48.0))

func adjust_camera_sensitivity(amount: float) -> void:
	mouse_sensitivity = clamp(mouse_sensitivity + amount, 0.0015, 0.009)
