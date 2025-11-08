@tool

extends Node3D

@onready var gun_sprite : Sprite3D = $OnFloorWeapon
@onready var gun_label : Label3D = $OnFloorWeapon/Label3D

@export var weapon_resource : WeaponResource:
	set(value):
		weapon_resource = value
		update_node_name()
		
@export var rotation_speed : float = 8

@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")
var direction : Vector3
var player_rotation : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	gun_sprite.texture = weapon_resource.icon


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player:
		direction = (player.global_position - global_position).normalized()
		
		# Calculate the angle in the XZ plane (yaw)
		player_rotation = atan2(direction.x, direction.z)
		
		# Apply only Y rotation (keep X and Z at 0 to avoid flipping)
		rotation.y = lerp_angle(rotation.y, player_rotation, rotation_speed * delta)
		
func _on_interactable_focused(interactor: Interactor) -> void:
	gun_label.show()

func _on_interactable_interacted(interactor: Interactor) -> void:
	#check if the weapon is already in does not take it
	if weapon_resource not in WeaponManager.equipt_weapons:
		WeaponManager.current_weapon = weapon_resource
		WeaponManager.equipt_weapons.append(weapon_resource)
		queue_free()

func _on_interactable_unfocused(interactor: Interactor) -> void:
	gun_label.hide()


func update_node_name():
	if weapon_resource:
		name = weapon_resource.resource_path.get_file().get_basename()
