extends CharacterBody3D

class_name Enemy

@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

##jsut to test
@onready var enemy_health : Label3D = $Label3D

const ENEMY_SCENE : PackedScene = preload("res://scenes/enemy.tscn")

var hit_damage : float = 10
var attack_range : float = 1
var wait_before_melee_attack : float = 1
var health : float = 100

var dist_to_player : float
var eye_line : Vector3
var can_hurt : bool = true
var can_patrol : bool = false
var can_dodge : bool = false
var can_chase : bool = false
var patrol_points : Array = []
var with_bullet : bool = false

static func spawn_enemy(enemy_rsc : EnemeyResource, display_name: String) -> Enemy:
	var find_item = func find_state(state, state_name):
		return state.name == state_name
		
	var all_enemy_states : Array = []
	var enemy : Enemy = ENEMY_SCENE.instantiate()
	enemy.hit_damage = enemy_rsc.damage
	enemy.attack_range = enemy_rsc.attack_range
	enemy.health = enemy_rsc.health
	enemy.wait_before_melee_attack = enemy_rsc.wait_before_melee_attack
	enemy.with_bullet = enemy_rsc.with_bullet
	enemy.patrol_points = enemy_rsc.patrol_points

	var state_machine = enemy.get_node("EnemyStateMachine")
	if state_machine:
		all_enemy_states = state_machine.get_children()
		var active_enemy_states : Dictionary = enemy_rsc.states
		for state in active_enemy_states:
			if active_enemy_states[state]:
				if state == "ChasingState":
					enemy.can_chase = true
				elif state == "DodgingState":
					enemy.can_dodge = true
				elif state == "PatrolState":
					enemy.can_patrol = true
				
	enemy.name = display_name
	return enemy

func _physics_process(delta: float) -> void:
	if can_hurt and player:
		_attempt_to_hurt_player()
	enemy_health.text = str(health)

func _attempt_to_hurt_player():
	
	dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player > attack_range:
		return
		
	eye_line = Vector3.UP * 1.5
	var query = PhysicsRayQueryParameters3D.create(global_position * eye_line, player.global_position * eye_line, 1)
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		player.apply_damage(hit_damage)
		_attack_cooldown()

func _attack_cooldown():
	can_hurt = false
	await get_tree().create_timer(wait_before_melee_attack).timeout
	can_hurt = true

func take_damage(amount : float):
	health -= amount
	if health <= 0:
		kill()
	
func kill() -> void:
	print("SIGNAL DEAD")
	$EnemyStateMachine.current_state.transitioned.emit($EnemyStateMachine.current_state, "DeadState")
