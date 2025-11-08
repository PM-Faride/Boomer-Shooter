extends IntermediateState
class_name DodgingState

@export var dodge_speed: float = 8.0
@export var dodge_time: float = 0.3
@export var dodge_cooldown : float = 5.0

var time_counter: float = 0
var dodge_dir: Vector3 = Vector3.ZERO

var timer : Timer
func _ready() -> void:
	timer = Timer.new()
	
func enter() -> void:
	if player and timer.time_left <= 0:
		timer.wait_time = dodge_cooldown
		var player_facing: Vector3 = -player.get_node("Head").global_transform.basis.z.normalized()
		var to_enemy: Vector3 = (enemy.global_position - player.global_position).normalized()
		var right_dir: Vector3 = player_facing.cross(Vector3.UP).normalized()
		var dot: float = right_dir.dot(to_enemy)
		dodge_dir = right_dir if dot > 0 else -right_dir
		timer.start()
		
	var tween = create_tween()
	var dodge_position = enemy.global_position + dodge_dir * dodge_speed
	tween.tween_property(enemy, "global_position", dodge_position, dodge_time)
	#enemy.global_position += dodge_dir * dodge_speed

func physics_update(delta: float) -> void:
	time_counter += delta
	if time_counter > dodge_time:
		if enemy.can_chase:
			transitioned.emit(self, "ChasingState")
		elif enemy.can_patrol:
			transitioned.emit(self, "PatrolState")
		else:
			transitioned.emit(self, "IdleState")
			
func exit() -> void:
	pass
	
