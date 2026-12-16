extends Control

var max_radius: float = 65.0
var stick_pos: Vector2 = Vector2.ZERO
var output_vector: Vector2 = Vector2.ZERO
var touch_index: int = -1

func _draw():
	var center = size * 0.5
	draw_circle(center, max_radius, Color(1.0, 1.0, 1.0, 0.15))
	draw_arc(center, max_radius, 0, TAU, 48, Color(1.0, 1.0, 1.0, 0.45), 3.0)
	draw_circle(center + stick_pos, 28.0, Color(0.25, 0.75, 1.0, 0.75))
	draw_arc(center + stick_pos, 28.0, 0, TAU, 32, Color(1.0, 1.0, 1.0, 0.85), 2.0)

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			var local_pos = event.position - global_position
			if local_pos.distance_to(size * 0.5) <= max_radius * 1.6 and touch_index == -1:
				touch_index = event.index
				_update_stick(local_pos)
		elif event.index == touch_index:
			_reset_stick()
	elif event is InputEventScreenDrag and event.index == touch_index:
		var local_pos = event.position - global_position
		_update_stick(local_pos)

func _update_stick(local_pos: Vector2):
	var center = size * 0.5
	var delta = local_pos - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	stick_pos = delta
	output_vector = delta / max_radius
	queue_redraw()

func _reset_stick():
	touch_index = -1
	stick_pos = Vector2.ZERO
	output_vector = Vector2.ZERO
	queue_redraw()
