extends Node2D

const PORT = 9999
const MAX_PLAYERS = 12
const ROUND_TIME = 150.0
const PREP_TIME = 30.0
const MAP_W = 2800.0
const MAP_H = 1800.0

@onready var menu_panel = $CanvasLayer/MenuPanel
@onready var name_input = $CanvasLayer/MenuPanel/VBoxContainer/NameInput
@onready var ip_input = $CanvasLayer/MenuPanel/VBoxContainer/IPInput
@onready var mode_option = $CanvasLayer/MenuPanel/VBoxContainer/ModeOption
@onready var map_option = $CanvasLayer/MenuPanel/VBoxContainer/MapOption
@onready var host_btn = $CanvasLayer/MenuPanel/VBoxContainer/HostButton
@onready var join_btn = $CanvasLayer/MenuPanel/VBoxContainer/JoinButton
@onready var status_label = $CanvasLayer/MenuPanel/VBoxContainer/StatusLabel

@onready var hud = $CanvasLayer/HUD
@onready var top_info = $CanvasLayer/HUD/TopInfo
@onready var prep_banner = $CanvasLayer/HUD/PrepBanner
@onready var darkness_overlay = $CanvasLayer/HUD/DarknessOverlay
@onready var quest_label = $CanvasLayer/HUD/QuestPanel/QuestLabel
@onready var chat_log = $CanvasLayer/HUD/ChatBox/ChatLog
@onready var chat_input = $CanvasLayer/HUD/ChatBox/HBox/ChatInput
@onready var send_btn = $CanvasLayer/HUD/ChatBox/HBox/SendBtn
@onready var report_btn = $CanvasLayer/HUD/ReportBtn
@onready var voice_btn = $CanvasLayer/HUD/VoiceBtn
@onready var kick_btn = $CanvasLayer/HUD/KickBtn

@onready var kick_panel = $CanvasLayer/KickPanel
@onready var kick_list = $CanvasLayer/KickPanel/VBox/PlayersList
@onready var close_kick_btn = $CanvasLayer/KickPanel/VBox/CloseKickBtn

@onready var report_panel = $CanvasLayer/ReportPanel
@onready var report_target_input = $CanvasLayer/ReportPanel/VBox/TargetInput
@onready var report_reason_input = $CanvasLayer/ReportPanel/VBox/ReasonInput
@onready var submit_report_btn = $CanvasLayer/ReportPanel/VBox/SubmitBtn
@onready var close_report_btn = $CanvasLayer/ReportPanel/VBox/CloseBtn

@onready var results_panel = $CanvasLayer/ResultsPanel
@onready var results_label = $CanvasLayer/ResultsPanel/VBox/ResultsLabel
@onready var next_round_btn = $CanvasLayer/ResultsPanel/VBox/NextRoundBtn

@onready var map1 = $MapHouse1
@onready var map2 = $MapHouse2
@onready var mic_player = $MicPlayer
@onready var voice_output = $VoiceOutput
@onready var sfx_player = $SFXPlayer

var player_scene = preload("res://player.tscn")
var hiding_spot_script = preload("res://hiding_spot.gd")
var prop_visual_script = preload("res://prop_visual.gd")
var house_decor_script = preload("res://house_decor.gd")

var time_left: float = ROUND_TIME
var prep_left: float = 0.0
var game_mode: int = 0
var current_map: int = 0
var round_active: bool = false
var saved_scores: Dictionary = {}
var reports: Array = []

var quest_hide_time: float = 0.0
var quest_catches: int = 0
var quest_completed: bool = false

var mic_effect: AudioEffectCapture
var voice_playback: AudioStreamGeneratorPlayback
var voice_active: bool = false

func _ready():
	Engine.max_fps = 60
	OS.low_processor_usage_mode = true
	
	if has_node("CanvasLayer/MenuPanel/VBoxContainer/BotOption"):
		get_node("CanvasLayer/MenuPanel/VBoxContainer/BotOption").visible = false
	
	host_btn.pressed.connect(_on_host_pressed)
	join_btn.pressed.connect(_on_join_pressed)
	send_btn.pressed.connect(_on_send_chat)
	next_round_btn.pressed.connect(_on_next_round_pressed)
	report_btn.pressed.connect(func(): report_panel.show())
	close_report_btn.pressed.connect(func(): report_panel.hide())
	submit_report_btn.pressed.connect(_on_submit_report)
	voice_btn.toggled.connect(_on_voice_toggled)
	kick_btn.pressed.connect(_open_kick_panel)
	close_kick_btn.pressed.connect(func(): kick_panel.hide())
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	_build_large_maps()
	_setup_voice()
	_select_map(0)

func _build_large_maps():
	for m in [map1, map2]:
		for c in m.get_children():
			c.queue_free()
			
	# --- الخريطة 1: البيت الكبير ---
	_add_house_floor(map1, Color(0.24, 0.18, 0.14, 1), Color(0.29, 0.22, 0.17, 1))
	_add_room_carpets(map1, [
		[Rect2(80, 70, 740, 410), Color(0.42, 0.18, 0.22, 0.45), "غرفة النوم"],
		[Rect2(920, 70, 780, 410), Color(0.18, 0.35, 0.45, 0.45), "الصالة الرئيسية"],
		[Rect2(1800, 70, 920, 410), Color(0.22, 0.40, 0.25, 0.45), "المطبخ والمخزن"],
		[Rect2(80, 1320, 740, 410), Color(0.38, 0.25, 0.15, 0.45), "المكتبة"],
		[Rect2(920, 1320, 780, 410), Color(0.35, 0.18, 0.42, 0.45), "غرفة الضيوف"],
		[Rect2(1800, 1320, 920, 410), Color(0.25, 0.32, 0.38, 0.45), "القبو"]
	])
	_add_outer_walls(map1, Color(0.32, 0.37, 0.45, 1))
	
	var walls_m1 = [
		[Vector2(450, 520), Vector2(820, 30)],
		[Vector2(860, 210), Vector2(30, 380)],
		[Vector2(1400, 520), Vector2(680, 30)],
		[Vector2(1740, 210), Vector2(30, 380)],
		[Vector2(2350, 520), Vector2(820, 30)],
		[Vector2(450, 1280), Vector2(820, 30)],
		[Vector2(860, 1590), Vector2(30, 380)],
		[Vector2(1400, 1280), Vector2(680, 30)],
		[Vector2(1740, 1590), Vector2(30, 380)],
		[Vector2(2350, 1280), Vector2(820, 30)],
		[Vector2(520, 900), Vector2(280, 30)],
		[Vector2(2280, 900), Vector2(280, 30)]
	]
	for w in walls_m1:
		_add_wall(map1, w[0], w[1], Color(0.52, 0.42, 0.32, 1))
	
	_add_house_decor(map1, 0)
	
	var props_m1 = [
		[Vector2(130, 120), "bed", "سرير", false],
		[Vector2(280, 110), "closet", "خزانة", false],
		[Vector2(440, 110), "closet", "خزانة", true],
		[Vector2(600, 110), "crate", "صندوق", false],
		[Vector2(760, 110), "plant", "نبتة", true],
		[Vector2(130, 280), "sofa", "أريكة", false],
		[Vector2(130, 420), "barrel", "برميل", true],
		[Vector2(450, 320), "table", "طاولة", false],
		[Vector2(960, 110), "sofa", "أريكة", false],
		[Vector2(1140, 110), "closet", "خزانة", true],
		[Vector2(1320, 110), "closet", "خزانة", false],
		[Vector2(1500, 110), "plant", "نبتة", true],
		[Vector2(1660, 110), "crate", "صندوق", false],
		[Vector2(1150, 320), "table", "طاولة", true],
		[Vector2(1480, 320), "sofa", "أريكة", false],
		[Vector2(1860, 110), "crate", "صندوق", false],
		[Vector2(2020, 110), "barrel", "برميل", false],
		[Vector2(2180, 110), "barrel", "برميل", true],
		[Vector2(2360, 110), "closet", "خزانة", false],
		[Vector2(2540, 110), "crate", "صندوق", true],
		[Vector2(2680, 130), "barrel", "برميل", false],
		[Vector2(2680, 300), "crate", "صندوق", false],
		[Vector2(2200, 320), "table", "طاولة", true],
		[Vector2(120, 680), "plant", "نبتة", true],
		[Vector2(120, 900), "barrel", "برميل", false],
		[Vector2(120, 1120), "crate", "صندوق", true],
		[Vector2(520, 810), "sofa", "أريكة", false],
		[Vector2(520, 990), "table", "طاولة", true],
		[Vector2(1100, 720), "barrel", "برميل", false],
		[Vector2(1700, 720), "crate", "صندوق", true],
		[Vector2(1100, 1080), "crate", "صندوق", false],
		[Vector2(1700, 1080), "barrel", "برميل", true],
		[Vector2(2280, 810), "sofa", "أريكة", true],
		[Vector2(2280, 990), "closet", "خزانة", false],
		[Vector2(2680, 680), "barrel", "برميل", false],
		[Vector2(2680, 900), "plant", "نبتة", true],
		[Vector2(2680, 1120), "crate", "صندوق", false],
		[Vector2(130, 1660), "closet", "خزانة", false],
		[Vector2(300, 1660), "closet", "خزانة", true],
		[Vector2(480, 1660), "table", "طاولة", false],
		[Vector2(660, 1660), "sofa", "أريكة", true],
		[Vector2(130, 1450), "crate", "صندوق", false],
		[Vector2(460, 1470), "table", "طاولة", false],
		[Vector2(960, 1660), "bed", "سرير", false],
		[Vector2(1160, 1660), "closet", "خزانة", true],
		[Vector2(1360, 1660), "sofa", "أريكة", false],
		[Vector2(1560, 1660), "plant", "نبتة", true],
		[Vector2(1660, 1450), "crate", "صندوق", false],
		[Vector2(1860, 1660), "barrel", "برميل", false],
		[Vector2(2040, 1660), "crate", "صندوق", true],
		[Vector2(2220, 1660), "barrel", "برميل", false],
		[Vector2(2400, 1660), "closet", "خزانة", false],
		[Vector2(2620, 1660), "crate", "صندوق", true],
		[Vector2(2660, 1450), "barrel", "برميل", false]
	]
	_populate_props(map1, props_m1)

	# --- الخريطة 2: القصر المغلق ---
	_add_house_floor(map2, Color(0.18, 0.14, 0.22, 1), Color(0.23, 0.18, 0.28, 1))
	_add_room_carpets(map2, [
		[Rect2(60, 60, 600, 800), Color(0.45, 0.15, 0.35, 0.4), "الجناح الغربي"],
		[Rect2(60, 940, 600, 800), Color(0.20, 0.28, 0.48, 0.4), "قاعة الحرس"],
		[Rect2(740, 60, 1320, 1680), Color(0.48, 0.32, 0.15, 0.35), "البهو الملكي"],
		[Rect2(2140, 60, 600, 800), Color(0.18, 0.42, 0.32, 0.4), "الجناح الشرقي"],
		[Rect2(2140, 940, 600, 800), Color(0.42, 0.22, 0.18, 0.4), "خزينة القصر"]
	])
	_add_outer_walls(map2, Color(0.42, 0.32, 0.48, 1))
	
	var walls_m2 = [
		[Vector2(700, 450), Vector2(30, 650)],
		[Vector2(700, 1350), Vector2(30, 650)],
		[Vector2(2100, 450), Vector2(30, 650)],
		[Vector2(2100, 1350), Vector2(30, 650)],
		[Vector2(1400, 380), Vector2(720, 30)],
		[Vector2(1400, 1420), Vector2(720, 30)],
		[Vector2(360, 900), Vector2(460, 30)],
		[Vector2(2440, 900), Vector2(460, 30)],
		[Vector2(1400, 720), Vector2(320, 30)],
		[Vector2(1400, 1080), Vector2(320, 30)]
	]
	for w in walls_m2:
		_add_wall(map2, w[0], w[1], Color(0.58, 0.48, 0.38, 1))
		
	_add_house_decor(map2, 1)
		
	var props_m2 = [
		[Vector2(130, 120), "bed", "سرير ملكي", false],
		[Vector2(320, 110), "closet", "خزانة", false],
		[Vector2(500, 110), "armor", "درع", true],
		[Vector2(130, 350), "sofa", "أريكة", false],
		[Vector2(130, 600), "plant", "نبتة", true],
		[Vector2(520, 780), "crate", "صندوق", false],
		[Vector2(130, 1050), "armor", "درع", false],
		[Vector2(130, 1320), "barrel", "برميل", true],
		[Vector2(130, 1650), "closet", "خزانة", false],
		[Vector2(340, 1650), "crate", "صندوق", true],
		[Vector2(540, 1650), "sofa", "أريكة", false],
		[Vector2(880, 110), "armor", "درع", false],
		[Vector2(1120, 110), "closet", "خزانة", true],
		[Vector2(1400, 110), "sofa", "أريكة", false],
		[Vector2(1680, 110), "closet", "خزانة", false],
		[Vector2(1920, 110), "armor", "درع", true],
		[Vector2(1150, 280), "table", "طاولة", false],
		[Vector2(1650, 280), "plant", "نبتة", true],
		[Vector2(1400, 610), "table", "طاولة", false],
		[Vector2(1400, 1190), "sofa", "أريكة", true],
		[Vector2(920, 900), "armor", "درع", false],
		[Vector2(1880, 900), "armor", "درع", true],
		[Vector2(880, 1660), "crate", "صندوق", false],
		[Vector2(1140, 1660), "barrel", "برميل", true],
		[Vector2(1400, 1660), "closet", "خزانة", false],
		[Vector2(1660, 1660), "crate", "صندوق", false],
		[Vector2(1920, 1660), "plant", "نبتة", true],
		[Vector2(2260, 110), "closet", "خزانة", false],
		[Vector2(2460, 110), "bed", "سرير ملكي", true],
		[Vector2(2660, 120), "armor", "درع", false],
		[Vector2(2660, 420), "sofa", "أريكة", false],
		[Vector2(2280, 780), "barrel", "برميل", true],
		[Vector2(2660, 1050), "crate", "صندوق", false],
		[Vector2(2660, 1350), "barrel", "برميل", false],
		[Vector2(2260, 1650), "closet", "خزانة", true],
		[Vector2(2460, 1650), "crate", "صندوق", false],
		[Vector2(2660, 1650), "armor", "درع", false]
	]
	_populate_props(map2, props_m2)

func _add_house_decor(parent_map: Node2D, m_type: int):
	var decor = Node2D.new()
	decor.set_script(house_decor_script)
	decor.map_type = m_type
	parent_map.add_child(decor)

func _add_house_floor(parent_map: Node2D, col1: Color, col2: Color):
	var base = ColorRect.new()
	base.offset_right = MAP_W
	base.offset_bottom = MAP_H
	base.color = col1
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_map.add_child(base)
	
	for x in range(0, int(MAP_W), 140):
		var stripe = ColorRect.new()
		stripe.offset_left = x
		stripe.offset_top = 0
		stripe.offset_right = x + 70
		stripe.offset_bottom = MAP_H
		stripe.color = col2
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent_map.add_child(stripe)

func _add_room_carpets(parent_map: Node2D, rooms: Array):
	for r in rooms:
		var rect_area: Rect2 = r[0]
		var carpet = ColorRect.new()
		carpet.offset_left = rect_area.position.x
		carpet.offset_top = rect_area.position.y
		carpet.offset_right = rect_area.end.x
		carpet.offset_bottom = rect_area.end.y
		carpet.color = r[1]
		carpet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent_map.add_child(carpet)
		
		var room_lbl = Label.new()
		room_lbl.offset_left = rect_area.position.x + 20
		room_lbl.offset_top = rect_area.end.y - 45
		room_lbl.offset_right = rect_area.end.x - 20
		room_lbl.offset_bottom = rect_area.end.y - 10
		room_lbl.text = r[2]
		room_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		room_lbl.modulate = Color(1, 1, 1, 0.45)
		room_lbl.add_theme_font_size_override("font_size", 22)
		parent_map.add_child(room_lbl)

func _add_outer_walls(parent_map: Node2D, col: Color):
	_add_wall(parent_map, Vector2(MAP_W * 0.5, 20), Vector2(MAP_W, 40), col)
	_add_wall(parent_map, Vector2(MAP_W * 0.5, MAP_H - 20), Vector2(MAP_W, 40), col)
	_add_wall(parent_map, Vector2(20, MAP_H * 0.5), Vector2(40, MAP_H), col)
	_add_wall(parent_map, Vector2(MAP_W - 20, MAP_H * 0.5), Vector2(40, MAP_H), col)

func _add_wall(parent_map: Node2D, pos: Vector2, wall_size: Vector2, col: Color):
	var body = StaticBody2D.new()
	body.position = pos
	var rect = ColorRect.new()
	rect.offset_left = -wall_size.x * 0.5
	rect.offset_top = -wall_size.y * 0.5
	rect.offset_right = wall_size.x * 0.5
	rect.offset_bottom = wall_size.y * 0.5
	rect.color = col
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(rect)
	
	var shape = CollisionShape2D.new()
	var box = RectangleShape2D.new()
	box.size = wall_size
	shape.shape = box
	body.add_child(shape)
	parent_map.add_child(body)

func _populate_props(parent_map: Node2D, list: Array):
	for i in range(list.size()):
		var item = list[i]
		var area = Area2D.new()
		area.name = "Prop_" + str(i)
		area.position = item[0]
		area.set_script(hiding_spot_script)
		area.is_decoy = item[3]
		
		var vis = Node2D.new()
		vis.set_script(prop_visual_script)
		vis.prop_type = item[1]
		vis.is_decoy = item[3]
		area.add_child(vis)
		
		var lbl = Label.new()
		lbl.offset_left = -55.0
		lbl.offset_top = 30.0
		lbl.offset_right = 55.0
		lbl.offset_bottom = 52.0
		lbl.text = item[2]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 12)
		area.add_child(lbl)
		
		var shape = CollisionShape2D.new()
		var rect_shape = RectangleShape2D.new()
		rect_shape.size = Vector2(92, 68)
		shape.shape = rect_shape
		area.add_child(shape)
		
		parent_map.add_child(area)

func _clear_all_hiding_spots():
	for m in [map1, map2]:
		for c in m.get_children():
			if c is Area2D and "occupant_id" in c:
				c.occupant_id = 0

func play_tone(freq: float, dur: float = 0.12):
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	sfx_player.stream = gen
	sfx_player.play()
	var pb = sfx_player.get_stream_playback()
	if pb:
		var frames = int(22050.0 * dur)
		for i in range(frames):
			var t = float(i) / 22050.0
			var env = 1.0 - (float(i) / float(frames))
			var s = sin(TAU * freq * t) * 0.25 * env
			pb.push_frame(Vector2(s, s))

func _setup_voice():
	var idx = AudioServer.get_bus_index("Record")
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, "Record")
		AudioServer.set_bus_mute(idx, true)
		var eff = AudioEffectCapture.new()
		AudioServer.add_bus_effect(idx, eff)
	mic_effect = AudioServer.get_bus_effect(idx, 0)
	mic_player.bus = "Record"
	
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 16000.0
	gen.buffer_length = 0.5
	voice_output.stream = gen
	voice_output.play()
	voice_playback = voice_output.get_stream_playback()

func _on_voice_toggled(pressed: bool):
	voice_active = pressed
	voice_btn.text = "الميكروفون: يعمل" if pressed else "الميكروفون: مغلق"
	if pressed and not mic_player.playing:
		mic_player.play()
	elif not pressed and mic_player.playing:
		mic_player.stop()

func _process(delta):
	_process_voice()
	
	if not round_active:
		return
		
	var local_p = get_node_or_null(str(multiplayer.get_unique_id()))
	if local_p:
		_update_quests(local_p, delta)
		if darkness_overlay:
			darkness_overlay.visible = local_p.is_seeker
		
	if multiplayer.is_server():
		if prep_left > 0.0:
			prep_left = max(0.0, prep_left - delta)
		else:
			time_left -= delta
			if time_left <= 0.0:
				time_left = 0.0
				_end_round.rpc("انتهى الوقت! فاز المختبئون.")
				return
		_sync_state.rpc(int(ceil(time_left)), int(ceil(prep_left)), game_mode, current_map)

func _process_voice():
	if voice_active and mic_effect and mic_effect.get_frames_available() > 512:
		var frames = mic_effect.get_buffer(512)
		var data = PackedByteArray()
		for f in frames:
			var sample = int(clamp((f.x + f.y) * 0.5, -1.0, 1.0) * 127.0) + 128
			data.append(sample)
		_send_voice_packet.rpc(data)

@rpc("any_peer", "unreliable")
func _send_voice_packet(data: PackedByteArray):
	if voice_playback and data.size() > 0:
		for b in data:
			var s = (float(b) - 128.0) / 127.0
			voice_playback.push_frame(Vector2(s, s))

func _update_quests(p, delta):
	if quest_completed:
		return
	if not p.is_seeker:
		if p.is_hidden:
			quest_hide_time += delta
		quest_label.text = "المهمة: اختبئ 25 ثانية (" + str(int(quest_hide_time)) + "/25)"
		if quest_hide_time >= 25.0:
			quest_completed = true
			quest_label.text = "المهمة: مكتملة! (+100 نقطة)"
			play_tone(880.0, 0.25)
			_award_quest_bonus.rpc_id(1)
	else:
		quest_label.text = "المهمة: أمسك بلاعب واحد (" + str(quest_catches) + "/1)"
		if quest_catches >= 1:
			quest_completed = true
			quest_label.text = "المهمة: مكتملة! (+100 نقطة)"
			play_tone(880.0, 0.25)
			_award_quest_bonus.rpc_id(1)

@rpc("any_peer", "call_local", "reliable")
func _award_quest_bonus():
	if not multiplayer.is_server():
		return
	var id = multiplayer.get_remote_sender_id()
	var p = get_node_or_null(str(id))
	if p:
		p.score += 100

@rpc("authority", "call_local", "unreliable")
func _sync_state(t: int, prep: int, m: int, map_idx: int):
	prep_left = float(prep)
	var mode_str = "العادي" if m == 0 else "حي الجميع"
	var map_str = "البيت الكبير" if map_idx == 0 else "القصر المغلق"
	top_info.text = "الوقت: " + str(t) + " | النمط: " + mode_str + " | الخريطة: " + map_str
	if prep > 0:
		prep_banner.visible = true
		prep_banner.text = "فترة الاختباء والانتظار! يبدأ الإمساك بعد: " + str(prep) + " ثانية"
	else:
		prep_banner.visible = false
	if current_map != map_idx:
		_select_map(map_idx)

func _select_map(idx: int):
	current_map = idx
	map1.visible = (idx == 0)
	map2.visible = (idx == 1)
	_toggle_map_collisions(map1, idx == 0)
	_toggle_map_collisions(map2, idx == 1)

func _toggle_map_collisions(map_node: Node, active: bool):
	for child in map_node.get_children():
		if child is StaticBody2D:
			for sub in child.get_children():
				if sub is CollisionShape2D:
					sub.disabled = not active
		elif child is Area2D:
			child.monitoring = active

func _on_host_pressed():
	var peer = ENetMultiplayerPeer.new()
	var err = peer.create_server(PORT, MAX_PLAYERS)
	if err != OK:
		status_label.text = "فشل إنشاء الغرفة: " + str(err)
		return
	multiplayer.multiplayer_peer = peer
	game_mode = mode_option.selected
	_clear_all_hiding_spots()
	_select_map(map_option.selected)
	menu_panel.hide()
	hud.show()
	kick_btn.visible = true
	results_panel.hide()
	round_active = true
	time_left = ROUND_TIME
	prep_left = PREP_TIME
	_reset_local_quest()
	play_tone(520.0, 0.2)
	
	_spawn_player(1, name_input.text, true)
	_add_chat_msg("النظام", "بدأت فترة الـ 30 ثانية! تحرك بحرية وانتبه للجمادات الوهمية.")

func _on_join_pressed():
	var ip = ip_input.text.strip_edges()
	if ip == "":
		status_label.text = "أدخل عنوان IP أولاً"
		return
	var peer = ENetMultiplayerPeer.new()
	var err = peer.create_client(ip, PORT)
	if err != OK:
		status_label.text = "خطأ في الاتصال: " + str(err)
		return
	multiplayer.multiplayer_peer = peer
	status_label.text = "جاري الاتصال عبر الإنترنت..."

func _on_connected_ok():
	menu_panel.hide()
	hud.show()
	kick_btn.visible = false
	results_panel.hide()
	_reset_local_quest()
	play_tone(600.0, 0.2)
	_register_player.rpc_id(1, name_input.text)

func _on_connected_fail():
	status_label.text = "فشل الاتصال، تأكد من IP السيرفر"
	multiplayer.multiplayer_peer = null

func _on_server_disconnected():
	hud.hide()
	results_panel.hide()
	kick_panel.hide()
	menu_panel.show()
	status_label.text = "انقطع الاتصال أو تم إخراجك من الغرفة"
	multiplayer.multiplayer_peer = null

func _on_peer_connected(id: int):
	if multiplayer.is_server():
		_add_chat_msg("النظام", "انضم لاعب جديد (" + str(id) + ")")

func _on_peer_disconnected(id: int):
	_remove_player_node(id, "غادر اللاعب أو انقطع اتصاله.")

func _remove_player_node(id: int, reason: String):
	if has_node(str(id)):
		var p = get_node(str(id))
		var pname = p.player_name
		if p.has_method("release_current_spot"):
			p.release_current_spot()
		if multiplayer.is_server():
			saved_scores[pname] = p.score
		p.queue_free()
		if multiplayer.is_server():
			_receive_chat.rpc("النظام", pname + " - " + reason)
			call_deferred("_verify_round_after_leave")

func _verify_round_after_leave():
	if not round_active or not multiplayer.is_server():
		return
	var active_hiders = 0
	var active_seekers = 0
	var total_players = 0
	for p in get_children():
		if p is CharacterBody2D and not p.is_queued_for_deletion():
			total_players += 1
			if p.is_seeker:
				active_seekers += 1
			elif p.position.x > -500:
				active_hiders += 1
	if total_players <= 1:
		return
	if active_seekers == 0:
		_end_round.rpc("غادر الباحث! انتهت الجولة.")
	elif active_hiders == 0:
		_end_round.rpc("لم يتبقَّ مختبئون! فاز الباحثون.")

func _open_kick_panel():
	if not multiplayer.is_server():
		return
	for c in kick_list.get_children():
		c.queue_free()
	var count = 0
	for p in get_children():
		if p is CharacterBody2D and p.name != "1":
			count += 1
			var btn = Button.new()
			btn.text = "طرد: " + p.player_name
			btn.pressed.connect(_kick_target.bind(p.name.to_int()))
			kick_list.add_child(btn)
	if count == 0:
		var lbl = Label.new()
		lbl.text = "لا يوجد لاعبون آخرون في الغرفة حالياً."
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kick_list.add_child(lbl)
	kick_panel.show()

func _kick_target(target_id: int):
	if not multiplayer.is_server():
		return
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.disconnect_peer(target_id)
	_remove_player_node(target_id, "تم إخراجه من الغرفة.")
	kick_panel.hide()

@rpc("any_peer", "reliable")
func _register_player(p_name: String):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	_spawn_player(sender_id, p_name, false)

func _spawn_player(id: int, p_name: String, seeker: bool):
	if has_node(str(id)):
		return
	var p = player_scene.instantiate()
	p.name = str(id)
	p.player_name = p_name if p_name != "" else "لاعب " + str(id)
	p.is_seeker = seeker
	p.score = saved_scores.get(p.player_name, 0)
	if seeker:
		p.position = Vector2(1400, 900)
	else:
		p.position = Vector2(1400 + randf_range(-200, 200), 900 + randf_range(-140, 140))
	add_child(p, true)

@rpc("authority", "call_local", "reliable")
func _end_round(reason: String):
	round_active = false
	play_tone(320.0, 0.35)
	var summary = reason + "\n\n--- النتائج والإحصائيات ---\n"
	for child in get_children():
		if child is CharacterBody2D:
			if not child.is_seeker and child.position.x > -500:
				child.score += 50
			var role = "باحث" if child.is_seeker else "مختبئ"
			summary += child.player_name + " (" + role + ") : " + str(child.score) + " نقطة\n"
	results_label.text = summary
	results_panel.show()
	next_round_btn.visible = multiplayer.is_server()

func _on_next_round_pressed():
	if multiplayer.is_server():
		var next_map = (current_map + 1) % 2
		_restart_round.rpc(next_map)

@rpc("authority", "call_local", "reliable")
func _restart_round(next_map: int):
	results_panel.hide()
	_clear_all_hiding_spots()
	_select_map(next_map)
	time_left = ROUND_TIME
	prep_left = PREP_TIME
	round_active = true
	_reset_local_quest()
	var players = []
	for child in get_children():
		if child is CharacterBody2D:
			players.append(child)
	if players.size() > 0:
		var new_seeker = players[randi() % players.size()]
		for p in players:
			p.is_seeker = (p == new_seeker)
			p.is_hidden = false
			p.stun_timer = 0.0
			p.nearby_spots.clear()
			p.active_spot = null
			if p.is_seeker:
				p.position = Vector2(1400, 900)
			else:
				p.position = Vector2(1400 + randf_range(-200, 200), 900 + randf_range(-140, 140))

func _reset_local_quest():
	quest_hide_time = 0.0
	quest_catches = 0
	quest_completed = false

func _on_send_chat():
	var msg = chat_input.text.strip_edges()
	if msg == "":
		return
	chat_input.text = ""
	_receive_chat.rpc(name_input.text, msg)

@rpc("any_peer", "call_local", "reliable")
func _receive_chat(sender: String, msg: String):
	_add_chat_msg(sender, msg)

func _add_chat_msg(sender: String, msg: String):
	chat_log.append_text("[b]" + sender + ":[/b] " + msg + "\n")

func _on_submit_report():
	var target = report_target_input.text.strip_edges()
	var reason = report_reason_input.text.strip_edges()
	if target != "":
		_send_report.rpc_id(1, target, reason)
		report_target_input.text = ""
		report_reason_input.text = ""
		report_panel.hide()
		_add_chat_msg("النظام", "تم إرسال البلاغ بنجاح.")

@rpc("any_peer", "reliable")
func _send_report(target_name: String, reason: String):
	if multiplayer.is_server():
		reports.append({"target": target_name, "reason": reason})
