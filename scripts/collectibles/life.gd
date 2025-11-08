extends Node3D

@export var rotation_speed : float = 5.0
@export var life_potion_value : float = 20.0
@export var life_potion_image : Texture2D

#region "Audio Animation"

#@export var pickup_sound: AudioStream = preload("res://sounds/life_potion_pickup.wav")  # Optional sound
#@export var animation_duration: float = 0.5  # For pickup animation
#@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
#@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Node references
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var life_potion: Sprite3D = $LifePotion
@onready var label: Label3D = $LifePotion/Label3D

var direction : Vector3
var player_rotation : float

func _ready() -> void:
	if not player:
		push_warning("Player node not found in group 'player'")
	if not life_potion:
		push_error("Sprite3D node not found")
	if not label:
		push_error("Label3D node not found")
	
	if life_potion_image and life_potion:
		life_potion.texture = life_potion_image
	else:
		push_warning("Life potion image not set")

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

	if player.health < player.max_health:
		player.health = min(player.health + life_potion_value, player.max_health)
		
		##Audio Animation
		#if audio_player and pickup_sound:
			#audio_player.stream = pickup_sound
			#audio_player.play()
		#if animation_player:
			#animation_player.play("pickup")  # Animation with scale/rotate effect
	#
	## Wait for animation/sound to finish, then remove
		#await get_tree().create_timer(animation_duration).timeout
		queue_free()


func _on_interactable_unfocused(interactor: Interactor) -> void:
	if label:
		label.hide()
