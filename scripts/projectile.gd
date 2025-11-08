extends Area3D
"""
Bullet that moves forward, hurts anything that has `apply-damage`, then dies.
"""

@export var speed    : float = 25.0       # m/s
@export var max_life : float = 5.0        # seconds
@export var damage   : int   = 10

var _vel : Vector3

func init(dir: Vector3) -> void:
	_vel = dir.normalized() * speed
	look_at(global_position + dir)

func _physics_process(delta: float) -> void:
	global_translate(_vel * delta)
	max_life -= delta
	if max_life <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.has_method("apply_damage"):
		body.apply_damage(damage)
