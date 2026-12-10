extends Control
signal moved(direction: Vector2)

var finger_index: int = -1
var stick_value := Vector2.ZERO
var knob_position := Vector2.ZERO
var base_radius: float = 68.0
var knob_radius: float = 27.0

func _ready() -> void:
	custom_minimum_size = Vector2(170, 170)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger_index == -1:
			finger_index = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == finger_index:
			finger_index = -1
			stick_value = Vector2.ZERO
			knob_position = size * 0.5
			moved.emit(Vector2.ZERO)
			queue_redraw()
			accept_event()
	elif event is InputEventScreenDrag and event.index == finger_index:
		_update_stick(event.position)
		accept_event()

func _update_stick(point: Vector2) -> void:
	var center := size * 0.5
	var offset := point - center
	var limit := minf(base_radius, minf(size.x, size.y) * 0.5 - knob_radius)
	if offset.length() > limit:
		offset = offset.normalized() * limit
	knob_position = center + offset
	stick_value = offset / maxf(limit, 1.0)
	if stick_value.length() < 0.12:
		stick_value = Vector2.ZERO
	moved.emit(stick_value)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var limit := minf(base_radius, minf(size.x, size.y) * 0.5 - knob_radius)
	draw_circle(center, limit + 9.0, Color(0.03, 0.05, 0.08, 0.34))
	draw_arc(center, limit, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.48), 2.0, true)
	draw_circle(knob_position if finger_index != -1 else center, knob_radius, Color(0.82, 0.88, 0.98, 0.78))
	draw_arc(knob_position if finger_index != -1 else center, knob_radius, 0.0, TAU, 32, Color(1, 1, 1, 0.8), 2.0, true)
