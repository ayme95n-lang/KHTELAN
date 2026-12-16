extends Node2D

var map_type: int = 0

func _draw():
	# رسم ألواح الأرضية الخشبية
	var plank_col = Color(0.12, 0.09, 0.06, 0.35) if map_type == 0 else Color(0.14, 0.1, 0.18, 0.35)
	for y in range(0, 1800, 64):
		draw_line(Vector2(0, y), Vector2(2800, y), plank_col, 2.0)
	for x in range(0, 2800, 180):
		for y in range(0, 1800, 128):
			draw_line(Vector2(x, y), Vector2(x, y + 64), plank_col, 2.0)
			draw_line(Vector2(x + 90, y + 64), Vector2(x + 90, y + 128), plank_col, 2.0)

	if map_type == 0:
		# إطارات أبواب الغرف في البيت الكبير
		var doors = [
			Vector2(860, 460), Vector2(1740, 460), Vector2(860, 1340), Vector2(1740, 1340),
			Vector2(90, 520), Vector2(930, 520), Vector2(1820, 520),
			Vector2(90, 1280), Vector2(930, 1280), Vector2(1820, 1280)
		]
		for d in doors:
			draw_rect(Rect2(d.x - 36, d.y - 10, 72, 20), Color(0.75, 0.55, 0.3, 0.85))
			draw_rect(Rect2(d.x - 36, d.y - 10, 72, 20), Color(0.35, 0.2, 0.08), false, 2.0)

		# نوافذ مضيئة على الجدران الخارجية
		var top_windows = [300, 650, 1150, 1550, 2050, 2450]
		for wx in top_windows:
			draw_rect(Rect2(wx - 55, 6, 110, 28), Color(0.45, 0.82, 1.0, 0.9))
			draw_rect(Rect2(wx - 55, 6, 110, 28), Color(0.2, 0.15, 0.1), false, 3.0)
			draw_line(Vector2(wx, 6), Vector2(wx, 34), Color(0.2, 0.15, 0.1), 3.0)

		# أباجورات وأضواء دافئة داخل الغرف
		var lamps = [
			Vector2(450, 260), Vector2(1320, 260), Vector2(2250, 260),
			Vector2(450, 1520), Vector2(1320, 1520), Vector2(2250, 1520),
			Vector2(1400, 900)
		]
		for lp in lamps:
			draw_circle(lp, 110.0, Color(1.0, 0.88, 0.55, 0.12))
			draw_circle(lp, 55.0, Color(1.0, 0.92, 0.65, 0.18))
			draw_circle(lp, 10.0, Color(1.0, 0.95, 0.7, 0.9))

		# لوحات فنية معلقة على الجدران الداخلية
		var paintings = [Vector2(300, 502), Vector2(1300, 502), Vector2(2300, 502), Vector2(300, 1262), Vector2(1300, 1262)]
		for pt in paintings:
			draw_rect(Rect2(pt.x - 28, pt.y - 6, 56, 12), Color(0.85, 0.65, 0.2))
			draw_rect(Rect2(pt.x - 22, pt.y - 4, 44, 8), Color(0.2, 0.5, 0.7))
	else:
		# مشاعل وسجاد ملكي للقصر
		draw_rect(Rect2(1330, 60, 140, 1680), Color(0.65, 0.12, 0.18, 0.45))
		draw_rect(Rect2(1340, 60, 120, 1680), Color(0.9, 0.72, 0.2, 0.6), false, 3.0)
		var torches = [
			Vector2(700, 140), Vector2(700, 760), Vector2(700, 1040), Vector2(700, 1660),
			Vector2(2100, 140), Vector2(2100, 760), Vector2(2100, 1040), Vector2(2100, 1660)
		]
		for tc in torches:
			draw_circle(tc, 95.0, Color(1.0, 0.55, 0.15, 0.18))
			draw_circle(tc, 14.0, Color(1.0, 0.75, 0.2, 0.95))
