extends CharacterBody2D

const SPEED = 320.0
const MAX_ALLOWED_SPEED = 360.0

@export var is_seeker: bool = false
@export var is_hidden: bool = false
@export var player_name: String = "لاعب"
@export var score: int = 0

var current_hiding_spot: Area2D = null
var look_dir: Vector2 = Vector2.DOWN
var walk_cycle: float = 0.0
var blink_timer: float = 0.0
var is_blinking: bool = false
var freeze_timer: float = 0.0
var last_valid_pos: Vector2 = Vector2.ZERO
var speed_violations: int = 0

@onready var name_label = $NameLabel
@onready var cam = get_node_or_null("Camera2D")

func _enter_tree():
	set_multiplayer_authority(name.to_int())

func _ready():
	last_valid_pos = position
	if has_node("BodyVisual"):
		$BodyVisual.visible = false
	if cam:
		cam.enabled = is_multiplayer_authority()
		if is_multiplayer_authority():
			cam.make_current()

func _physics_process(delta):
	blink_timer += delta
	if blink_timer > 3.5:
		is_blinking = true
		if blink_timer > 3.68:
			is_blinking = false
			blink_timer = 0.0

	if freeze_timer > 0.0:
		freeze_timer -= delta

	if is_multiplayer_authority():
		_handle_local_input(delta)
	
	if multiplayer.is_server():
		_server_anti_cheat_and_catch(delta)

	_update_visuals(delta)

func _handle_local_input(delta):
	var main_node = get_parent()
	
	if freeze_timer > 0.0:
		velocity = Vector2.ZERO
		if main_node and main_node.has_method("show_local_hint"):
			main_node.show_local_hint("تجميد عقوبة التفتيش: " + str(ceili(freeze_timer)) + " ث")
		return

	if Input.is_action_just_pressed("hide_action"):
		if is_seeker:
			if main_node and main_node.get("prep_time") != null and main_node.prep_time > 0:
				if main_node.has_method("show_local_hint"):
					main_node.show_local_hint("انتظر انتهاء وقت الاختباء للتفتيش!")
			elif current_hiding_spot != null:
				rpc_id(1, "request_search_spot", current_hiding_spot.get_path())
		else:
			if current_hiding_spot != null:
				rpc_id(1, "request_toggle_hide", current_hiding_spot.get_path())
			elif main_node and main_node.has_method("show_local_hint"):
				main_node.show_local_hint("اقترب من خزانة أو سرير للاختباء!")

	if is_hidden and not is_seeker:
		velocity = Vector2.ZERO
		return

	var input_dir = Vector2.ZERO
	var joy = get_node_or_null("/root/Main/CanvasLayer/HUD/TouchControls/VirtualJoystick")
	if joy and joy.get("output") != null and joy.output.length() > 0.05:
		input_dir = joy.output
	else:
		input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if input_dir.length() > 0.05:
		look_dir = input_dir.normalized()
		walk_cycle += delta * 14.0
		velocity = input_dir.normalized() * SPEED
	else:
		walk_cycle = 0.0
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)

	move_and_slide()

@rpc("any_peer", "call_local", "reliable")
func request_toggle_hide(spot_path: NodePath):
	if not multiplayer.is_server() or is_seeker:
		return
	var spot = get_node_or_null(spot_path)
	if spot == null:
		return
	if not spot.get("is_valid_hiding"):
		rpc_id(name.to_int(), "notify_spot_status", "مكان وهمي لا يصلح للاختباء!")
		return
	if not is_hidden:
		if spot.has_method("try_occupy") and spot.try_occupy(name):
			is_hidden = true
			position = spot.global_position
	else:
		if spot.has_method("release"):
			spot.release(name)
		is_hidden = false

@rpc("any_peer", "call_local", "reliable")
func request_search_spot(spot_path: NodePath):
	if not multiplayer.is_server() or not is_seeker:
		return
	var main_node = get_parent()
	if main_node and main_node.get("prep_time") != null and main_node.prep_time > 0:
		return
	var spot = get_node_or_null(spot_path)
	if spot == null:
		return
	var occupant = spot.get("occupant_name")
	if occupant != null and occupant != "":
		var target = get_parent().get_node_or_null(str(occupant))
		if target and not target.is_seeker:
			spot.release(occupant)
			target.is_hidden = false
			score += 100
			if main_node and main_node.has_method("on_player_caught"):
				main_node.on_player_caught(self, target)
			return
	rpc_id(name.to_int(), "apply_search_penalty", 3.0)

@rpc("authority", "call_local", "reliable")
func apply_search_penalty(duration: float):
	freeze_timer = duration

@rpc("authority", "call_local", "reliable")
func notify_spot_status(msg: String):
	var main_node = get_parent()
	if main_node and main_node.has_method("show_local_hint"):
		main_node.show_local_hint(msg)

func _server_anti_cheat_and_catch(delta):
	var dist = position.distance_to(last_valid_pos)
	if dist > MAX_ALLOWED_SPEED * delta * 2.5 and dist < 800.0:
		speed_violations += 1
		if speed_violations > 6:
			position = last_valid_pos
			speed_violations = 0
	else:
		last_valid_pos = position
		speed_violations = max(0, speed_violations - 1)

	var main_node = get_parent()
	if is_seeker and (main_node == null or main_node.get("prep_time") == null or main_node.prep_time <= 0):
		for sibling in get_parent().get_children():
			if sibling is CharacterBody2D and sibling != self and not sibling.is_seeker and not sibling.is_hidden:
				if position.distance_to(sibling.position) < 52.0:
					score += 100
					if main_node and main_node.has_method("on_player_caught"):
						main_node.on_player_caught(self, sibling)

func _update_visuals(delta):
	if not is_multiplayer_authority() and velocity.length() > 5.0:
		walk_cycle += delta * 14.0
		look_dir = velocity.normalized()

	if is_hidden and not is_seeker:
		visible = is_multiplayer_authority()
		modulate.a = 0.45
	else:
		visible = true
		modulate.a = 1.0

	if name_label:
		var role_tag = " [باحث]" if is_seeker else (" [مختبئ]" if is_hidden else "")
		name_label.text = player_name + role_tag + " (" + str(score) + ")"

	queue_redraw()

func _draw():
	var bob = abs(sin(walk_cycle)) * 4.0
	var foot_offset = sin(walk_cycle) * 7.0
	var body_color = Color(0.92, 0.22, 0.25) if is_seeker else Color(0.18, 0.68, 0.96)
	var dark_color = body_color.darkened(0.35)

	# كشاف الباحث الضوئي المتوهج
	if is_seeker:
		var angle = look_dir.angle()
		var cone_pts = PackedVector2Array([
			Vector2.ZERO,
			Vector2.from_angle(angle - 0.42) * 260.0,
			Vector2.from_angle(angle) * 290.0,
			Vector2.from_angle(angle + 0.42) * 260.0
		])
		draw_colored_polygon(cone_pts, Color(1.0, 0.94, 0.65, 0.20))

	# ظل الشخصية على الأرض
	draw_ellipse(Vector2(0, 22), 20.0, 8.0, Color(0, 0, 0, 0.35))

	# الأقدام المتحركة
	draw_circle(Vector2(-10, 20 + foot_offset), 7.0, dark_color)
	draw_circle(Vector2(10, 20 - foot_offset), 7.0, dark_color)

	# الجسم مع حركة التنفس والمشي
	draw_circle(Vector2(0, -bob), 21.0, body_color)
	draw_arc(Vector2(0, -bob), 21.0, 0, TAU, 32, Color(1, 1, 1, 0.35), 2.5)

	# العيون التي ترمش وتنظر لاتجاه الحركة
	var eye_shift = look_dir * 5.0
	if is_blinking:
		draw_line(Vector2(-11, -5 - bob) + eye_shift, Vector2(-3, -5 - bob) + eye_shift, Color(0.1, 0.1, 0.15), 2.5)
		draw_line(Vector2(3, -5 - bob) + eye_shift, Vector2(11, -5 - bob) + eye_shift, Color(0.1, 0.1, 0.15), 2.5)
	else:
		draw_circle(Vector2(-7, -5 - bob) + eye_shift, 5.2, Color(1, 1, 1))
		draw_circle(Vector2(7, -5 - bob) + eye_shift, 5.2, Color(1, 1, 1))
		draw_circle(Vector2(-7, -5 - bob) + eye_shift * 1.25, 2.5, Color(0.08, 0.08, 0.12))
		draw_circle(Vector2(7, -5 - bob) + eye_shift * 1.25, 2.5, Color(0.08, 0.08, 0.12))

	# تاج وحواجب غاضبة للباحث
	if is_seeker:
		draw_line(Vector2(-12, -12 - bob) + eye_shift, Vector2(-3, -9 - bob) + eye_shift, Color(0.15, 0.05, 0.05), 3.0)
		draw_line(Vector2(12, -12 - bob) + eye_shift, Vector2(3, -9 - bob) + eye_shift, Color(0.15, 0.05, 0.05), 3.0)
		var crown = PackedVector2Array([
			Vector2(-13, -19 - bob),
			Vector2(-9, -30 - bob),
			Vector2(0, -23 - bob),
			Vector2(9, -30 - bob),
			Vector2(13, -19 - bob)
		])
		draw_colored_polygon(crown, Color(1.0, 0.82, 0.18))

	# علامة تعجب عند القرب من مخبأ
	if current_hiding_spot != null and not is_hidden:
		draw_circle(Vector2(0, -38 - bob), 9.0, Color(1.0, 0.85, 0.2, 0.9))
		draw_line(Vector2(0, -43 - bob), Vector2(0, -37 - bob), Color(0.15, 0.1, 0.05), 2.5)
		draw_circle(Vector2(0, -34 - bob), 1.5, Color(0.15, 0.1, 0.05))

func draw_ellipse(center: Vector2, rx: float, ry: float, col: Color):
	var pts = PackedVector2Array()
	for i in range(24):
		var a = (float(i) / 24.0) * TAU
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
