extends Node

@export var related_key : Node3D
@export var door_texture : Texture2D
@export var door_label : Label3D

@onready var door_sprite3d : Sprite3D = $DoorImage

func _ready() -> void:
	if not related_key:
		push_error("There is no assigned related key")
	if not door_texture:
		push_error("There is no texture for the door")
	if not door_label:
		push_error("There is no label to show the door instruction")
		
	door_sprite3d.texture = door_texture


func _on_interactable_focused(interactor: Interactor) -> void:
	door_label.text = "Open [E]"
	if is_in_group("LockedDoor") and related_key not in Global.keys:
			door_label.text = "You need to find {key} key for this door".format({"key": related_key.name})
	door_label.show()


func _on_interactable_interacted(interactor: Interactor) -> void:
	if is_in_group("LockedDoor"):
		if related_key in Global.keys:
			self.remove_from_group("LockedDoor")
			Global.keys.erase(related_key)
			door_label.text = "Close [E]"
			print("yepp")
	else:
		door_label.text = "Close [E]"
	

func _on_interactable_unfocused(interactor: Interactor) -> void:
	door_label.hide()
