extends Resource

class_name EnemeyResource

@export var states : Dictionary = {	
	"PatrolState" : false,
	"DodgingState" : false,
	"ChasingState" : false
}

@export var patrol_points : Array

@export var with_bullet : bool = false
@export var damage : float = 10
@export var health : float = 30
@export var attack_range : float = 1
@export var wait_before_melee_attack : float = 1
##we can add animation, speed, images and ,... here
