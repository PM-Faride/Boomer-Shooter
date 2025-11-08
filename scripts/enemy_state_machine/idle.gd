extends IntermediateState

class_name IdleState

func enter():
	enemy = get_parent().get_parent()
	enemy.velocity = Vector3.ZERO

func exit():
	pass

func physics_update(delta: float):
	if enemy.can_patrol:
		transitioned.emit(self, "PatrolState")
	elif enemy.can_chase:
		transitioned.emit(self, "ChasingState")
	elif enemy.can_dodge and _can_dodge():
		transitioned.emit(self, "DodgingState")
					
