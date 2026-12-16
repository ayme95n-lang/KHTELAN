extends Node2D

var prop_type: String = "closet"
var is_decoy: bool = false

func _draw():
	match prop_type:
		"closet":
			draw_rect(Rect2(-40, -28, 80, 56), Color(0.45, 0.25, 0.12))
			draw_rect(Rect2(-38, -26, 76, 52), Color(0.55, 0.32, 0.16), false, 2.0)
			draw_line(Vector2(0, -28), Vector2(0, 28), Color(0.25, 0.12, 0.05), 3.0)
			draw_circle(Vector2(-8, 0), 3.5, Color(0.9, 0.75, 0.2))
			draw_circle(Vector2(8, 0), 3.5, Color(0.9, 0.75, 0.2))
		"bed":
			draw_rect(Rect2(-46, -32, 92, 64), Color(0.35, 0.2, 0.1))
			draw_rect(Rect2(-42, -28, 84, 56), Color(0.22, 0.45, 0.75))
			draw_rect(Rect2(-42, -28, 84, 18), Color(0.85, 0.88, 0.92))
			draw_rect(Rect2(-36, -24, 30, 12), Color(1, 1, 1))
			draw_rect(Rect2(6, -24, 30, 12), Color(1, 1, 1))
		"crate":
			draw_rect(Rect2(-34, -34, 68, 68), Color(0.62, 0.42, 0.2))
			draw_rect(Rect2(-34, -34, 68, 68), Color(0.35, 0.2, 0.08), false, 4.0)
			draw_line(Vector2(-32, -32), Vector2(32, 32), Color(0.38, 0.22, 0.09), 4.0)
			draw_line(Vector2(32, -32), Vector2(-32, 32), Color(0.38, 0.22, 0.09), 4.0)
		"barrel":
			draw_circle(Vector2.ZERO, 30.0, Color(0.48, 0.28, 0.14))
			draw_arc(Vector2.ZERO, 30.0, 0, TAU, 32, Color(0.2, 0.2, 0.22), 4.0)
			draw_arc(Vector2.ZERO, 20.0, 0, TAU, 24, Color(0.25, 0.25, 0.28), 2.5)
		"sofa":
			draw_rect(Rect2(-50, -24, 100, 48), Color(0.65, 0.18, 0.22))
			draw_rect(Rect2(-50, -24, 100, 14), Color(0.48, 0.12, 0.15))
			draw_rect(Rect2(-50, -24, 14, 48), Color(0.48, 0.12, 0.15))
			draw_rect(Rect2(36, -24, 14, 48), Color(0.48, 0.12, 0.15))
		"table":
			draw_rect(Rect2(-48, -30, 96, 60), Color(0.58, 0.36, 0.18))
			draw_rect(Rect2(-48, -30, 96, 60), Color(0.32, 0.18, 0.08), false, 3.0)
			draw_rect(Rect2(-30, -14, 60, 28), Color(0.92, 0.9, 0.85, 0.7))
		"plant":
			draw_circle(Vector2.ZERO, 26.0, Color(0.55, 0.25, 0.12))
			draw_circle(Vector2(-8, -6), 16.0, Color(0.15, 0.58, 0.22))
			draw_circle(Vector2(10, -4), 15.0, Color(0.2, 0.68, 0.28))
			draw_circle(Vector2(0, 8), 16.0, Color(0.12, 0.5, 0.18))
		"armor":
			draw_circle(Vector2.ZERO, 26.0, Color(0.45, 0.48, 0.55))
			draw_arc(Vector2.ZERO, 26.0, 0, TAU, 24, Color(0.75, 0.78, 0.85), 3.0)
			draw_rect(Rect2(-12, -16, 24, 32), Color(0.6, 0.64, 0.72))
