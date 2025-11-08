extends IntermediateState

class_name PatrolState

@export var walk_speed : float = 2.0

var patrol_index : int = 0
var patrol_points : Array = []   # fill in editor

func _patrol(delta: float) -> void:
	sprite.play("walk")

	if agent.is_navigation_finished() or agent.is_target_reached():
		patrol_index = (patrol_index + 1) % patrol_points.size()
		agent.set_target_position(patrol_points[patrol_index])

	_move_along_path(delta, walk_speed)


func enter() -> void:
	#print("enter patrol")
	patrol_points = enemy.patrol_points
	if patrol_points.size() > 0:
		agent.set_target_position(patrol_points[patrol_index])
		
		
func physics_update(delta : float) -> void:
	if _can_see_player() and enemy.can_chase:
		transitioned.emit(self, "ChasingState")
	elif _can_dodge() and enemy.can_dodge:
		transitioned.emit(self, "DodgingState")
	else:
		_patrol(delta)
	

func exit() -> void:
	pass
	
