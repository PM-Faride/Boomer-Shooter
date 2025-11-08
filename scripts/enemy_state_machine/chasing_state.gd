extends IntermediateState

class_name ChasingState

@export var run_speed : float = 2.0
@export var stand_threshold : float = 5


func enter() -> void:
	sprite.play("run")

func physics_update(delta : float) -> void:
	if _can_dodge() and enemy.can_dodge:
		transitioned.emit(self, "DodgingState")
		return		
		
	if not _can_see_player():
		if enemy.can_patrol:
			transitioned.emit(self, "PatrolState")
		else:
			transitioned.emit(self, "IdleState")
		return
			
	distance = enemy.global_position.distance_to(player.global_position)
	if distance <= stand_threshold:
		enemy.velocity = Vector3.ZERO  # stand still
		enemy.move_and_slide()
	else:
		agent.set_target_position(player.global_position)
		_move_along_path(delta, run_speed)

func exit() -> void:
	sprite.play("idle")
