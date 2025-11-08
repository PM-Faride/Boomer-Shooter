extends Node3D

class_name WeaponManagerA

@onready var allow_shoot : bool = true

@onready var current_weapon : WeaponResource = load("res://system/weapon_manager/weapon_resources/gun1.tres"):
	set(v):
		if v != current_weapon:
			if current_weapon:
				current_weapon.is_equipt = false
			current_weapon = v
			if is_inside_tree():
				update_weapon()
			
@onready var equipt_weapons : Array[WeaponResource] = [current_weapon]

@onready var bullet_raycast : RayCast3D = get_tree().get_first_node_in_group("bulletraycast")
@onready var player : CharacterBody3D   = get_tree().get_first_node_in_group("player")


# The models added in the resource will be spawned here in the containers
@onready var weapon_container : Node3D = get_tree().get_first_node_in_group("weaponcontainer")

@onready var gun_audioplayer: AudioStreamPlayer3D = AudioStreamPlayer3D.new()

var current_weapon_node : Node3D

var last_played_anim : String = ""
var current_anime_finished_callback
var current_anime_cancelled_callback

func _ready() -> void:
	weapon_container.add_child(gun_audioplayer)
	gun_audioplayer.volume_db = -6
	
	
	update_weapon()

func _process(delta: float) -> void:
	if current_weapon:
		current_weapon.on_process(delta)

## Update Weapon
func update_weapon():
	if current_weapon_node != null and is_instance_valid(current_weapon_node):
		current_weapon_node.queue_free()
		current_weapon_node.get_parent().remove_child(current_weapon_node)
		
	if current_weapon != null:
		if 	weapon_container and current_weapon.weapon:
			current_weapon_node = current_weapon.weapon.instantiate()
			weapon_container.add_child(current_weapon_node)
			current_weapon_node.position = current_weapon.weapon_pos
			current_weapon_node.rotation = current_weapon.weapon_rot
			current_weapon_node.scale = current_weapon.weapon_scale
			if current_weapon_node.get_node_or_null("AnimatedSprite3D"):
				current_weapon_node.get_node_or_null("AnimatedSprite3D").animation_changed.connect(current_anim_changed)

		current_weapon.is_equipt = true
		
## Play Sound
func play_sound(sound : AudioStream):
	if sound:
		if gun_audioplayer.stream != sound:
			gun_audioplayer.stream = sound
		gun_audioplayer.play()
		
func stop_sounds():
	gun_audioplayer.stop()

func queue_anim(name : String):
	var animated_Sprite : AnimatedSprite3D = current_weapon_node.get_node_or_null("AnimatedSprite3D")
	if not animated_Sprite: 
		return
		

func get_anim() -> String:
	var animated_Sprite : AnimatedSprite3D = current_weapon_node.get_node_or_null("AnimatedSprite3D")
	if not animated_Sprite :
		return ""
	return animated_Sprite.animation

#will hook it to the animation player signal when the animation changes
func current_anim_changed(new_anim : StringName):
	var animated_Sprite : AnimatedSprite3D = current_weapon_node.get_node_or_null("AnimatedSprite3D")
	if current_anime_finished_callback is Callable:
		current_anime_finished_callback.call()
	last_played_anim = animated_Sprite.current_animation
	if last_played_anim != animated_Sprite.current_animation:
		current_anime_finished_callback = null
		current_anime_cancelled_callback = null 
	
## Play Animation
func play_anim(name : String, finished_callback = null, cancelled_callback = null):
	#if you shoot in the middle of reloading it will cancel the reload 
	var animated_sprite : AnimatedSprite3D = current_weapon_node.get_node_or_null("AnimatedSprite3D")
	
	if last_played_anim and get_anim() == last_played_anim and current_anime_cancelled_callback is Callable:
		current_anime_cancelled_callback.call()  # last anim didint finished yet
		
	#maybe the model does not have animation or not for the given name
	if not animated_sprite or not animated_sprite.sprite_frames.has_animation(name):
		if finished_callback is Callable:
			finished_callback.call() # treat empty animation as finishing immidiately
		return
	
	current_anime_finished_callback = finished_callback
	current_anime_cancelled_callback = cancelled_callback
	last_played_anim = name
	animated_sprite.play(name)

func _unhandled_input(event: InputEvent) -> void:
	##Shoot
	if Input.is_action_just_pressed("shoot") and allow_shoot:
		current_weapon.trigger_down = true
	elif Input.is_action_just_released("shoot"):
		current_weapon.trigger_down = false
		
	##Reload
	if Input.is_action_just_pressed("reload"):
		current_weapon.reload_pressed()
		
	### Pick up weaponss
