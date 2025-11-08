extends Node3D

@export var footstep_sounds : Array[AudioStreamMP3]
@export var footstep_inside : Array[AudioStreamMP3]
@onready var current_footstep : Array[AudioStreamMP3] = footstep_sounds
@export var ground_pos : Marker3D
@onready var player : CharacterBody3D = get_parent()
var db = -28

# Called when the node enters the scene tree for the first time.
func _ready():
	player.step.connect(play_sound)

func play_sound():
	var audio_player : AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	var random_index : int = randi_range(0, current_footstep.size() - 1)
	audio_player.stream = current_footstep[random_index]
	audio_player.pitch_scale = randf_range(0.8,1.2)
	ground_pos.add_child (audio_player)
	audio_player.volume_db = db
	audio_player.play()
	audio_player.finished.connect (func destory(): audio_player.queue_free())
	pass
	
	
func set_current_footstep_to_inside():
	current_footstep = footstep_inside
	db = - 15

func set_current_footstep_to_outside():
	current_footstep = footstep_sounds
	db = -28
	
