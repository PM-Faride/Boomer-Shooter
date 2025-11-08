extends Node3D

@export var key_sprite : Texture2D
@export var rotation_speed : float = 8

@onready var key_image = $KeyImage
@onready var label : Label3D = $KeyImage/Label3D
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

var direction : Vector3
var player_rotation : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	key_image.texture = key_sprite


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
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
	Global.keys.append(self)
	queue_free()


func _on_interactable_unfocused(interactor: Interactor) -> void:
	if label:
		label.hide() # Replace with function body.
