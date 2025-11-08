@tool
extends Node3D

@export var amount : int = 7
@export var related_gun_resource : WeaponResource:
	set(value):
			related_gun_resource = value
			
@export var rotation_speed :float = 5

@onready var pick_label: Label3D = $Label3D
@onready var bullets_number : Label3D = $Sprite3D/Label3D
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var sprite: Sprite3D = $Sprite3D

#region "Audio Animation"

#@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
#@onready var animation_player: AnimationPlayer = $AnimationPlayer

var direction : Vector3
var player_rotation : float
var is_picked_up: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	if not player:
		push_warning("Player node not found in group 'player'")
	if not sprite:
		push_error("Sprite3D node not found")
	if not related_gun_resource:
		push_error("The related resource for the gun is not assinged")
		
## animation audio
	#if not audio_player:
		#push_warning("AudioStreamPlayer3D not found for", name)
	#if not animation_player:
		#push_warning("AnimationPlayer not found for", name)
	update_sprite()
	update_label()


func _physics_process(delta: float) -> void:
	if player:
		direction = (player.global_position - global_position).normalized()
		
		# Calculate the angle in the XZ plane (yaw)
		player_rotation = atan2(direction.x, direction.z)
		
		# Apply only Y rotation (keep X and Z at 0 to avoid flipping)
		rotation.y = lerp_angle(rotation.y, player_rotation, rotation_speed * delta)
		

func update_sprite() -> void:
	if related_gun_resource and related_gun_resource.ammo_icon and sprite:
		sprite.texture = related_gun_resource.ammo_icon
	elif sprite:
		sprite.texture = null
		push_warning("No ammo_icon set for", name)

func update_label() -> void:
	if bullets_number:
		bullets_number.text = str(amount)
	
func _on_interactable_focused(interactor: Interactor) -> void:
	if is_picked_up or not pick_label:
		return
	pick_label.show()

func _on_interactable_interacted(interactor: Interactor) -> void:
	if is_picked_up or not player or not related_gun_resource:
		return
		
	if WeaponManager and related_gun_resource in WeaponManager.equipt_weapons:
		var reserved_ammo : int = related_gun_resource.reserve_ammo + amount
		related_gun_resource.reserve_ammo = min(reserved_ammo, related_gun_resource.max_reserve_ammo)

		is_picked_up = true
		
		##Audio animation
		#if audio_player and pickup_sound:
			#audio_player.stream = pickup_sound
			#audio_player.play()
		#if animation_player:
			#animation_player.play("pickup")  # Animation with scale/rotate effect
		#
		## Wait for effects, then remove
		#await get_tree().create_timer(animation_duration).timeout
		
		queue_free()
			
	else:
		print("Weapon not equipped: ", related_gun_resource.resource_path.get_file())

func _on_interactable_unfocused(interactor: Interactor) -> void:
	if pick_label:
		pick_label.hide()
