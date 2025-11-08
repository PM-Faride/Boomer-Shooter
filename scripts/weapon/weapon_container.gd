extends Node3D

# ───── head-bob / FOV tweak ─────
const BOB_FREQ  = 2.3
const BOB_AMP   = 0.005
var   t_bob     = 0.0
const BASE_FOV  = 75.0
const FOV_CHANGE= 0.5

var pos: Vector3 = Vector3(0.346,-0.195,-0.556)

var player : CharacterBody3D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
func _process(delta: float) -> void:
	t_bob += delta * player.velocity.length() * float(player.is_on_floor())
	position = _headbob(t_bob)


func _headbob(time: float) -> Vector3:
	pos.y = sin(time * BOB_FREQ) * BOB_AMP - 0.195
	pos.x = sin(time * BOB_FREQ / 2.0) * BOB_AMP + 0.346
	return pos
