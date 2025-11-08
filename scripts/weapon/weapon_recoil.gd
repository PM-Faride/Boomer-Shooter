extends Node3D

var current_rotation : Vector3
var target_rotation : Vector3

var recoil_amount : Vector3 = Vector3.ZERO
var snap_amount : float = 0
var speed : float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	WeaponManager.current_weapon.weapon_fired.connect(add_recoil)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	target_rotation = lerp(target_rotation, Vector3.ZERO, speed * delta)
	current_rotation = lerp(current_rotation, target_rotation, snap_amount * delta)
	basis = Quaternion.from_euler(current_rotation)
	
	
func add_recoil(target : Vector3, return_speed : float, snap_speed : float):
	target_rotation += target
	snap_amount = snap_speed
	speed = return_speed
