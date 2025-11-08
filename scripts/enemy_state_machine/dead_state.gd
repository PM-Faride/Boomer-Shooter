extends IntermediateState

class_name DeadState

@export var leave_corpse_timer : float = 2

@onready var collision_shape: CollisionShape3D = $"../../CollisionShape3D"

func enter() -> void:
	sprite.play("death")
	collision_shape.disabled = true
	agent.set_velocity_forced(Vector3.ZERO)
	agent.set_target_position(enemy.global_position)     #
	await sprite.animation_finished
	get_parent().get_parent().queue_free()

func exit() -> void:
	pass
