extends Area2D

var occupant_id: int = 0
var is_decoy: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func can_hide(player_id: int) -> bool:
	if is_decoy:
		return false
	return occupant_id == 0 or occupant_id == player_id

func set_occupant(player_id: int):
	if not is_decoy:
		occupant_id = player_id

func clear_occupant(player_id: int):
	if occupant_id == player_id:
		occupant_id = 0

func _on_body_entered(body):
	if body.has_method("enter_hiding_spot"):
		body.enter_hiding_spot(self)

func _on_body_exited(body):
	if body.has_method("exit_hiding_spot"):
		body.exit_hiding_spot(self)
