extends Node2D

@export var prop_type: String = "wardrobe"
@export var is_valid_hiding: bool = true
@export var prop_size: Vector2 = Vector2(90, 90)

var sway_time: float = 0.0

func _ready():
	sway_time = randf() * 6.28

func _process(delta):
	if prop_type == "plant":
		sway_time += delta * 2.2
		queue_redraw()

func _draw():
	var w = prop_size.x
	var h = prop_size.y
	var hw = w * 0.5
	var hh = h * 0.5
	var rect = Rect2(-hw, -hh, w, h)
	
	# ظل ناعم أسفل كل قطعة أثاث لإعطاء عمق
	draw_rect(Rect2(-hw + 6, -hh + 8, w, h), Color(0, 0, 0, 0.35))

	match prop_type:
		"wardrobe":
			draw_rect(rect, Color(0.42, 0.25, 0.13))
			draw_rect(Rect2(-hw + 4, -hh + 4, w - 8, 12), Color(0.55, 0.35, 0.18))
			draw_rect(rect, Color(0.22, 0.12, 0.05), false, 3.0)
			draw_line(Vector2(0, -hh + 14), Vector2(0, hh - 4), Color(0.22, 0.12, 0.05), 2.5)
			draw_circle(Vector2(-7, 2), 3.5, Color(0.95, 0.80, 0.25))
			draw_circle(Vector2(7, 2), 3.5, Color(0.95, 0.80, 0.25))
		"bed":
			draw_rect(rect, Color(0.32, 0.18, 0.09))
			draw_rect(Rect2(-hw + 5, -hh + 5, w - 10, h - 10), Color(0.78, 0.22, 0.25))
			draw_rect(Rect2(-hw + 5, -hh + 5, w - 10, 24), Color(0.92, 0.90, 0.88))
			draw_rect(Rect2(-hw + 10, -hh + 8, w * 0.35, 16), Color(1, 1, 1))
			draw_rect(Rect2(4, -hh + 8, w * 0.35, 16), Color(1, 1, 1))
			draw_rect(rect, Color(0.2, 0.1, 0.04), false, 3.0)
		"sofa":
			draw_rect(rect, Color(0.22, 0.42, 0.58))
			draw_rect(Rect2(-hw, -hh, w, 18), Color(0.16, 0.32, 0.46))
			draw_rect(Rect2(-hw, -hh, 14, h), Color(0.16, 0.32, 0.46))
			draw_rect(Rect2(hw - 14, -hh, 14, h), Color(0.16, 0.32, 0.46))
			draw_line(Vector2(0, -hh + 18), Vector2(0, hh), Color(0.14, 0.28, 0.40), 2.0)
			draw_rect(rect, Color(0.1, 0.2, 0.3), false, 2.5)
		"crate":
			draw_rect(rect, Color(0.62, 0.44, 0.22))
			draw_rect(Rect2(-hw + 6, -hh + 6, w - 12, h - 12), Color(0.52, 0.36, 0.16))
			draw_line(Vector2(-hw + 6, -hh + 6), Vector2(hw - 6, hh - 6), Color(0.36, 0.24, 0.10), 4.0)
			draw_line(Vector2(hw - 6, -hh + 6), Vector2(-hw + 6, hh - 6), Color(0.36, 0.24, 0.10), 4.0)
			draw_rect(rect, Color(0.28, 0.18, 0.08), false, 3.0)
		"barrel":
			var r = min(hw, hh)
			draw_circle(Vector2(4, 6), r, Color(0, 0, 0, 0.35))
			draw_circle(Vector2.ZERO, r, Color(0.48, 0.30, 0.15))
			draw_circle(Vector2.ZERO, r * 0.78, Color(0.58, 0.38, 0.20))
			draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(0.22, 0.22, 0.25), 4.0)
			draw_arc(Vector2.ZERO, r * 0.55, 0, TAU, 24, Color(0.28, 0.28, 0.32), 2.0)
		"table":
			draw_rect(rect, Color(0.54, 0.36, 0.20))
			draw_rect(Rect2(-hw + 8, -hh + 8, w - 16, h - 16), Color(0.62, 0.42, 0.24))
			draw_rect(rect, Color(0.28, 0.16, 0.08), false, 3.0)
		"plant":
			var r = min(hw, hh)
			var sway = Vector2(sin(sway_time) * 3.0, cos(sway_time * 0.8) * 2.0)
			draw_circle(Vector2.ZERO, r * 0.65, Color(0.65, 0.32, 0.18))
			draw_circle(sway + Vector2(-8, -6), r * 0.58, Color(0.15, 0.55, 0.24))
			draw_circle(sway + Vector2(9, -4), r * 0.52, Color(0.20, 0.68, 0.30))
			draw_circle(sway + Vector2(0, 8), r * 0.55, Color(0.12, 0.48, 0.20))
			draw_circle(sway, r * 0.35, Color(0.30, 0.80, 0.40))
		"armor":
			draw_rect(Rect2(-hw + 10, -hh + 10, w - 20, h - 20), Color(0.65, 0.68, 0.74))
			draw_circle(Vector2(0, -hh + 14), 14, Color(0.78, 0.80, 0.85))
			draw_line(Vector2(hw - 8, -hh), Vector2(hw - 8, hh), Color(0.88, 0.90, 0.95), 4.0)
			draw_circle(Vector2(hw - 8, -hh), 6, Color(0.95, 0.78, 0.20))
