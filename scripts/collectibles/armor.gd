extends Node3D

# Configurable properties for the armor pickup
@export var armor_image : Texture2D
@export var armor_value : float = 10.0
@export var rotation_speed : float = 5.0

#region "Audio-Animation"

##Sound for picking up
#@export var pickup_sound: AudioStream = preload("res://sounds/armor_pickup.wav")  # Optional sound
##Animation
#@export var animation_duration: float = 0.5  # For pickup animation
#@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
#@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Node references
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var label: Label3D = $Armor/Label3D

var direction : Vector3
var player_rotation : float
#var is_picked_up: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Validate node references and setup
	if not player:
		push_warning("Player node not found in group 'player'")
	if not label:
		push_error("Label3D node not found")
		
		## for audio and animation
	#if not audio_player:
		#push_warning("AudioStreamPlayer3D not found for", name)
	#if not animation_player:
		#push_warning("AnimationPlayer not found for", name)
	if armor_image:
		$Armor.texture = armor_image
	else:
		push_warning("Armor image not set for", name)

func _physics_process(delta: float) -> void:
	if player:
		direction = (player.global_position - global_position).normalized()
		
		# Calculate the angle in the XZ plane (yaw)
		player_rotation = atan2(direction.x, direction.z)
		
		# Apply only Y rotation (keep X and Z at 0 to avoid flipping)
		rotation.y = lerp_angle(rotation.y, player_rotation, rotation_speed * delta)

func _on_interactable_focused(interactor: Interactor) -> void:
	if label:
		label.show()
	

func _on_interactable_interacted(interactor: Interactor) -> void:
	if player.armor < player.max_armor:
			player.armor = min(player.armor + armor_value, player.max_armor)
			
			 ## Play pickup effects
			#if audio_player and pickup_sound:
				#audio_player.stream = pickup_sound
				#audio_player.play()
			#if animation_player:
				#animation_player.play("pickup")  # Animation with scale/rotate effect
			#
			# Wait for animation/sound to finish, then remove
			#await get_tree().create_timer(animation_duration).timeout
			
			queue_free()
		
func _on_interactable_unfocused(interactor: Interactor) -> void:
	if label:
		label.hide()
