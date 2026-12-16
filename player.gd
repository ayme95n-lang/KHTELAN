extends CharacterBody2D

const SPEED = 330.0
const MAX_ALLOWED_SPEED = 380.0

@export var player_name: String = "لاعب"
@export var is_seeker: bool = false
@export var is_hidden: bool = false
@export var score: int = 0

@onready var name_label = $NameLabel
@onready var cam = $Camera2D

var last_valid_pos: Vector2
var nearby_spots: Array = []
var active_spot: Node2D = null
var facing_dir: Vector2 = Vector2.RIGHT
var walk_phase: float = 0.0
var stun_timer: float = 0.0

func _enter_tree():
	set_multiplayer_authority(name.to_int())

func _ready():
	if not InputMap.has_action("hide_action"):
		InputMap.add_action("hide_action")
	last_valid_pos = position
	cam.enabled = is_multiplayer_authority()
	if is_multiplayer_authority():
		cam.make_current()
	queue_redraw()

func enter_hiding_spot(spot: Node2D):
	if not nearby_spots.has(spot):
		nearby_spots.append(spot)

func exit_hiding_spot(spot: Node2D):
	nearby_spots.erase(spot)
	if active_spot == spot:
		release_current_spot()

func release_current_spot():
	if active_spot and active_spot.has_method("clear_occupant"):
		active_spot.clear_occupant(name.to_int())
	active_spot = null
	is_hidden = false

func _get_free_nearby_spot() -> Node2D:
	var my_id = name.to_int()
	for s in nearby_spots:
		if is_instance_valid(s) and s.has_method("can_hide") and s.can_hide(my_id):
			return s
	return null

func _get_any_nearby_spot() -> Node2D:
	for s in nearby_spots:
		if is_instance_valid(s):
			return s
	return null

func _has_decoy_nearby_spot() -> bool:
	for s in nearby_spots:
		if is_instance_valid(s) and "is_decoy" in s and s.is_decoy:
			return true
	return false

func _has_occupied_nearby_spot() -> bool:
	var my_id = name.to_int()
	for s in nearby_spots:
		if is_instance_valid(s) and s.has_method("can_hide") and not s.is_decoy and not s.can_hide(my_id):
			return true
	return false

func _draw():
	var alpha = 1.0
	if is_hidden:
		alpha = 0.32 if is_multiplayer_authority() else 0.0
		if alpha <= 0.01:
			return
	
	if is_seeker:
		var ang = facing_dir.angle()
		var cone = PackedVector2Array([
			Vector2.ZERO,
			Vector2.from_angle(ang - 0.48) * 280.0,
			Vector2.from_angle(ang + 0.48) * 280.0
		])
		draw_colored_polygon(cone, Color(1.0, 0.92, 0.35, 0.28))
	
	draw_circle(Vector2(0, 20), 18.0, Color(0, 0, 0, 0.35 * alpha))
	
	var swing = sin(walk_phase) * 6.0
	var foot_col = Color(0.15, 0.15, 0.2, alpha)
	draw_circle(Vector2(-9, 18 + swing), 6.0, foot_col)
	draw_circle(Vector2(9, 18 - swing), 6.0, foot_col)
	
	var body_col = Color(0.95, 0.22, 0.22, alpha) if is_seeker else Color(0.2, 0.72, 1.0, alpha)
	if stun_timer > 0.0:
		body_col = Color(0.55, 0.55, 0.6, alpha)
	draw_circle(Vector2.ZERO, 22.0, body_col)
	draw_arc(Vector2.ZERO, 22.0, 0, TAU, 32, Color(1, 1, 1, 0.6 * alpha), 2.5)
	
	if is_seeker:
		draw_rect(Rect2(-16, -24, 32, 8), Color(0.6, 0.05, 0.05, alpha))
		draw_rect(Rect2(-10, -32, 20, 10), Color(0.75, 0.1, 0.1, alpha))
	
	var eye_offset = facing_dir.normalized() * 6.0
	draw_circle(Vector2(-7, -4) + eye_offset, 5.0, Color(1, 1, 1, alpha))
	draw_circle(Vector2(7, -4) + eye_offset, 5.0, Color(1, 1, 1, alpha))
	draw_circle(Vector2(-7, -4) + eye_offset * 1.3, 2.5, Color(0.05, 0.05, 0.1, alpha))
	draw_circle(Vector2(7, -4) + eye_offset * 1.3, 2.5, Color(0.05, 0.05, 0.1, alpha))

func _physics_process(delta):
	var status_tag = ""
	if is_seeker:
		if stun_timer > 0.0:
			status_tag = " [متجمد " + str(snapped(stun_timer, 0.1)) + "ث]"
		elif _get_any_nearby_spot() != null:
			status_tag = " [اضغط تفتيش]"
		else:
			status_tag = " [باحث]"
	elif not is_hidden:
		if _get_free_nearby_spot() != null:
			status_tag = " [مخبأ صالح]"
		elif _has_occupied_nearby_spot():
			status_tag = " [مخبأ محجوز!]"
		elif _has_decoy_nearby_spot():
			status_tag = " [مكان وهمي لا يصلح!]"
	name_label.text = player_name + status_tag
	name_label.visible = (not is_hidden) or is_multiplayer_authority()
	
	var main = get_parent()
	var is_prep = ("prep_left" in main and main.prep_left > 0.0)
	
	if stun_timer > 0.0:
		stun_timer = max(0.0, stun_timer - delta)
	
	if is_multiplayer_authority():
		var action_lbl = main.get_node_or_null("CanvasLayer/HUD/TouchControls/BtnHide/LabelHide")
		if action_lbl:
			if is_seeker:
				action_lbl.text = "تفتيش"
			else:
				action_lbl.text = "خروج" if is_hidden else "اختباء"
				
		if Input.is_action_just_pressed("hide_action"):
			if is_seeker:
				if stun_timer <= 0.0:
					_seeker_inspect_spot(main)
			else:
				if is_hidden:
					release_current_spot()
					if main.has_method("play_tone"):
						main.play_tone(440.0, 0.1)
				else:
					var free_spot = _get_free_nearby_spot()
					if free_spot:
						active_spot = free_spot
						active_spot.set_occupant(name.to_int())
						is_hidden = true
						if main.has_method("play_tone"):
							main.play_tone(660.0, 0.1)
					elif _has_decoy_nearby_spot():
						if main.has_method("play_tone"):
							main.play_tone(200.0, 0.15)
						main._add_chat_msg("النظام", "هذا جماد وهمي للتمويه ولا يمكنك الاختباء بداخله!")
				
		if is_seeker and stun_timer > 0.0:
			velocity = Vector2.ZERO
		elif not is_hidden:
			var dir = Vector2.ZERO
			var joy = main.get_node_or_null("CanvasLayer/HUD/TouchControls/VirtualJoystick")
			if joy and joy.output_vector.length() > 0.1:
				dir = joy.output_vector
			else:
				dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			velocity = dir * SPEED
			if dir.length() > 0.1:
				facing_dir = dir.normalized()
				walk_phase += delta * 14.0
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			
		if is_seeker and not is_prep and stun_timer <= 0.0:
			_check_catch_players()
			
	if multiplayer.is_server():
		var dist = position.distance_to(last_valid_pos)
		if dist > MAX_ALLOWED_SPEED * delta * 2.5:
			position = last_valid_pos
		else:
			last_valid_pos = position
			
	queue_redraw()

func _seeker_inspect_spot(main):
	var spot = _get_any_nearby_spot()
	if spot == null:
		return
	var found_target = null
	for p in main.get_children():
		if p is CharacterBody2D and p != self and not p.is_seeker and p.is_hidden and p.position.x > -500:
			if p.position.distance_to(spot.global_position) < 80.0:
				found_target = p
				break
	if found_target != null:
		_request_catch.rpc_id(1, found_target.name.to_int())
	else:
		stun_timer = 3.0
		if main.has_method("play_tone"):
			main.play_tone(180.0, 0.3)
		main._add_chat_msg("النظام", "المكان فارغ أو وهمي! تجمدت 3 ثوانٍ.")

func _check_catch_players():
	for p in get_parent().get_children():
		if p is CharacterBody2D and p != self and not p.is_seeker and not p.is_hidden and p.position.x > -500:
			if position.distance_to(p.position) < 55.0:
				_request_catch.rpc_id(1, p.name.to_int())

@rpc("any_peer", "call_local", "reliable")
func _request_catch(target_id: int):
	if not multiplayer.is_server():
		return
	var target = get_parent().get_node_or_null(str(target_id))
	if target and not target.is_seeker:
		if target.has_method("release_current_spot"):
			target.release_current_spot()
		score += 25
		var main = get_parent()
		if main.has_method("play_tone"):
			main.play_tone(220.0, 0.25)
		if is_multiplayer_authority():
			main.quest_catches += 1
		if main.game_mode == 1:
			target.is_seeker = true
			main._receive_chat.rpc("النظام", target.player_name + " تم كشفه وتحول إلى باحث!")
		else:
			target.position = Vector2(-1000, -1000)
			main._receive_chat.rpc("النظام", "تم الإمساك بـ " + target.player_name + "!")
		_check_all_caught()

func _check_all_caught():
	var main = get_parent()
	for p in main.get_children():
		if p is CharacterBody2D and not p.is_seeker and p.position.x > -500:
			return
	main._end_round.rpc("تم الإمساك بالجميع! فاز الباحثون.")
