extends Node

@export var enemy_positions : Array[Node3D]= []
@export var enemy_resources : Array[EnemeyResource] = []
var enemy : CharacterBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if enemy_positions and enemy_resources:
		for i in range(0, len(enemy_positions)):
			enemy = Enemy.spawn_enemy(enemy_resources[i % len(enemy_resources)],"Enemy " + str(i))
			enemy.global_position = enemy_positions[i].global_position
			add_child(enemy)
	else:
		push_error("There is no position for enemies or there is no enemy resource.")
