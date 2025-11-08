extends State

class_name IntermediateState

@export var view_range : float = 10.0
@export var view_angle : float = 60.0      
@export var dodge_range : float = 10.0
#@export var dodge_cooldown: float = 0.5

@export var shoot_cooldown     : float = 1.2
@export var projectile_scene   : PackedScene    # drag Projectile.tscn here
@export var muzzle_offset      : Vector3 = Vector3(0,1.4,0.2)  # from origin
#@export var stand_threshold : float = 5
#@export var with_bullet : bool = true

@onready var raycast : RayCast3D = %DetectPlayer
@onready var enemy : CharacterBody3D = $"../.."
@onready var agent : NavigationAgent3D = $"../../NavigationAgent3D"
@onready var sprite : AnimatedSprite3D = $"../../AnimatedSprite3D"

@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

var with_bullet : bool = true
var _cooldown_t  : float = 0.0
var distance : float = 0
var direction_to_player : Vector3


func _ready() -> void:
	if not projectile_scene:
		push_error("There is no associated projectile.")
	if not player:
		push_error("There is no associated player.")
	if not enemy:
		push_error("There is no associated enemy.")
	if not sprite:
		push_error("There is no associated sprite for this enemy.")
		
	with_bullet = enemy.with_bullet
	raycast.enabled = true

func _physics_process(delta: float) -> void:
	#dodge
	if _can_see_player():
		if with_bullet:
			_shoot(delta)

func _move_along_path(delta: float, speed: float) -> void:
	if agent.is_navigation_finished():
		enemy.velocity = Vector3.ZERO
	else:
		var next_pos = agent.get_next_path_position()
		var dir      = (next_pos - enemy.global_transform.origin).normalized()
		enemy.velocity     = dir * speed

	enemy.move_and_slide()   # always slide so gravity/etc. keep working

func _can_see_player() -> bool:
	if not player:
		return false

	var to_player = player.global_position - enemy.global_position
	if to_player.length() > view_range:
		return false

	var eye    = enemy.global_position + Vector3.UP * 1.5
	var target = player.global_position + Vector3.UP * 1.5
	var query  = PhysicsRayQueryParameters3D.create(eye, target)
	query.exclude = [enemy.get_rid()]

	var hit = enemy.get_world_3d().direct_space_state.intersect_ray(query)
	if Global.debug:
		DebugDraw3D.draw_line(eye, target, Color.GREEN)

	return hit.is_empty() or hit.collider == player

func _shoot(delta: float) -> void:
	# Face the player on the Y-plane
	var look_at_pos = Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z)
	enemy.look_at(look_at_pos)

	_cooldown_t -= delta
	if _cooldown_t <= 0.0:
		_spawn_projectile()
		_cooldown_t = shoot_cooldown

# ────────── FIRE A PROJECTILE ──────────
func _spawn_projectile() -> void:
	if not projectile_scene:
		push_warning("Projectile scene not set")
		return
	var proj : Node = projectile_scene.instantiate()
	var muzzle : Vector3 = enemy.global_transform.origin + enemy.global_transform.basis * muzzle_offset
	var dir : Vector3 = (player.global_position - muzzle + Vector3(randf_range(-2,2),randf_range(-2,2),randf_range(-2,2))).normalized()

	get_parent().add_child(proj)
	proj.global_position = muzzle
	proj.init(dir)


func _can_dodge():
	if WeaponManager.current_weapon and WeaponManager.current_weapon.trigger_down:
		direction_to_player = (player.global_position - enemy.global_position).normalized()	# Set the raycast's target position (direction * length)
		raycast.target_position = direction_to_player * dodge_range
		raycast.force_raycast_update()
		if raycast.is_colliding():
			var obj = raycast.get_collider()
			if obj:
				return true

	else:
		return false
