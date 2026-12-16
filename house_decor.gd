extends Node2D

@export var is_castle: bool = false
var time_passed: float = 0.0

func _process(delta):
	time_passed += delta
	queue_redraw()

func _draw():
	var map_w = 2800.0
	var map_h = 1800.0
	var plank_color = Color(0.24, 0.16, 0.10, 0.38) if not is_castle else Color(0.18, 0.19, 0.22, 0.45)
	var board_step = 48.0 if not is_castle else 64.0
	
	# ألواح الباركيه أو البلاط الملكي
	for y in range(40, int(map_h - 40), int(board_step)):
		draw_line(Vector2(40, y), Vector2(map_w - 40, y), plank_color, 2.0)
		var offset = (y / int(board_step) % 2) * 80.0
		for x in range(40 + int(offset), int(map_w - 40), 160):
			draw_line(Vector2(x, y), Vector2(x, y + board_step), plank_color, 1.5)

	var pulse = 0.85 + sin(time_passed * 3.0) * 0.15

	if not is_castle:
		# ضوء القمر القادم من النوافذ
		var windows = [Vector2(450, 35), Vector2(1400, 35), Vector2(2350, 35), Vector2(450, 1765), Vector2(2350, 1765)]
		for w in windows:
			var is_top = w.y < 100
			var beam_dir = 1.0 if is_top else -1.0
			var pts = PackedVector2Array([
				Vector2(w.x - 55, w.y),
				Vector2(w.x + 55, w.y),
				Vector2(w.x + 95, w.y + 180 * beam_dir),
				Vector2(w.x - 95, w.y + 180 * beam_dir)
			])
			draw_colored_polygon(pts, Color(0.65, 0.85, 1.0, 0.08 * pulse))
			draw_rect(Rect2(w.x - 60, w.y - 8, 120, 16), Color(0.55, 0.85, 1.0, 0.85))
			draw_rect(Rect2(w.x - 60, w.y - 8, 120, 16), Color(0.3, 0.2, 0.1), false, 3.0)
			draw_line(Vector2(w.x, w.y - 8), Vector2(w.x, w.y + 8), Color(0.3, 0.2, 0.1), 3.0)

		# إضاءات دافئة وأباجورات في الغرف
		var lamps = [Vector2(480, 420), Vector2(1400, 420), Vector2(2320, 420), Vector2(480, 1380), Vector2(1400, 1380), Vector2(2320, 1380)]
		for l in lamps:
			draw_circle(l, 150.0 * pulse, Color(1.0, 0.82, 0.45, 0.07))
			draw_circle(l, 85.0 * pulse, Color(1.0, 0.85, 0.5, 0.12))
			draw_circle(l, 16.0, Color(0.4, 0.25, 0.12))
			draw_circle(l, 11.0, Color(1.0, 0.9, 0.6))

		# لوحات فنية على الجدران الداخلية
		var paintings = [Vector2(960, 220), Vector2(1840, 220), Vector2(960, 1580), Vector2(1840, 1580)]
		for p in paintings:
			draw_rect(Rect2(p.x - 8, p.y - 32, 16, 64), Color(0.65, 0.48, 0.18))
			draw_rect(Rect2(p.x - 5, p.y - 28, 10, 56), Color(0.2, 0.45, 0.65))
	else:
		# سجاد ملكي ومشاعل نار حية في القصر
		draw_rect(Rect2(1320, 80, 160, 1640), Color(0.55, 0.10, 0.14, 0.55))
		draw_rect(Rect2(1330, 80, 140, 1640), Color(0.85, 0.68, 0.20, 0.6), false, 3.0)
		var torches = [Vector2(1300, 300), Vector2(1500, 300), Vector2(1300, 900), Vector2(1500, 900), Vector2(1300, 1500), Vector2(1500, 1500)]
		for t in torches:
			var flicker = 0.8 + sin(time_passed * 12.0 + t.y) * 0.2
			draw_circle(t, 120.0 * flicker, Color(1.0, 0.45, 0.1, 0.12))
			draw_circle(t, 14.0, Color(0.25, 0.22, 0.2))
			draw_circle(t, 9.0 * flicker, Color(1.0, 0.65, 0.15))
			draw_circle(t, 5.0 * flicker, Color(1.0, 0.95, 0.6))
