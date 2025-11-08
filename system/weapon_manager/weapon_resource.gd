extends Resource

class_name WeaponResource

signal weapon_fired(recoil_amoun, speed, snap)

## Weapon Menu Elements
@export var name : String
@export var icon : Texture2D
@export var ammo_icon : Texture2D

@export_range(1, 9) var slot : int = 1
@export_range(1, 10) var slot_priority : int = 1

@export var weapon : PackedScene

## Transform
@export_group("Weapon Transform")
@export var weapon_pos : Vector3
@export var weapon_rot : Vector3
@export var weapon_scale : Vector3 = Vector3(1, 1, 1)

## Animation
@export_group("Weapon Animation")
@export var weapon_idle_anim : String
@export var weapon_equipt_anim : String
@export var weapon_shoot_anim : String
@export var weapon_reload_anim : String

## Sounds
@export_group("Weapon Sounds")
@export var shoot_sound : AudioStream
@export var reload_sound : AudioStream
@export var unholster_sound : AudioStream


@export_group("Weapon Features")
## Weapon Logic
@export var damage : float = 10

@export var current_ammo := INF
@export var magazine_capazity := INF
@export var reserve_ammo := INF
@export var max_reserve_ammo := INF

@export var auto_fire : bool = true
@export var max_fire_rate_ms : int = 50

@export_group("Recoil")
##recoil values
@export var recoil_amount : Vector3
@export var snap_amount : float
@export var return_speed : float

const RAYCAST_DIST : float = 10000 

var last_fire_time : int = -99999
var passed_time : int = 0

var recoil_values : Vector3
var noise = FastNoiseLite.new()

func _ready():
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH

var trigger_down : bool = false :
	set(v):
		if trigger_down != v:
			trigger_down = v
			if trigger_down:
				on_trigger_down()
			else:
				on_trigger_up()

func on_trigger_down(): 
	passed_time = Time.get_ticks_msec() - last_fire_time
	if passed_time > max_fire_rate_ms and current_ammo > 0:
		fire_shot() 
	elif current_ammo <= 0:
		reload_pressed()
	
func on_trigger_up():
	pass

var is_equipt: bool = false :
	set(v):
		if is_equipt != v:
			is_equipt = v
			if is_equipt:
				on_equip()
			else:
				on_unequip()
			
			
func on_equip():
	WeaponManager.play_anim(weapon_equipt_anim)
	WeaponManager.queue_anim(weapon_idle_anim)
		
func on_unequip():
	pass
	
## Calculate Reload Amount
func get_amount_can_reload() -> int:
	var wish_reload = magazine_capazity - current_ammo
	var can_reload = min(wish_reload, reserve_ammo)
	return can_reload
	
## Preparation for the Reload
func reload_pressed():
	if weapon_reload_anim and WeaponManager.get_anim() == weapon_reload_anim:
		return
		
	var reload_amound = get_amount_can_reload()
	if reload_amound <= 0:
		return
	var cancel_cb = (func():
		WeaponManager.stop_sounds())
	
	WeaponManager.play_anim(weapon_reload_anim, reload, cancel_cb)
	WeaponManager.queue_anim(weapon_idle_anim)
	WeaponManager.play_sound(reload_sound)

## Roloading the Weapon	
func reload():
	var can_reload_amount = get_amount_can_reload()
	if can_reload_amount < 0:
		return
	elif magazine_capazity == INF or current_ammo == INF:
		current_ammo = magazine_capazity
	else:
		current_ammo += can_reload_amount
		reserve_ammo -= can_reload_amount 
	
## Fire Shoot	
func fire_shot():
	calculate_recoil()
	weapon_fired.emit(recoil_values, return_speed, snap_amount)
	WeaponManager.play_anim(weapon_shoot_anim)
	WeaponManager.play_sound(shoot_sound)
	WeaponManager.queue_anim(weapon_idle_anim)
	
	var raycast = WeaponManager.bullet_raycast
	raycast.target_position = Vector3(0, 0, -abs(RAYCAST_DIST))  
	raycast.force_raycast_update()
	
	current_ammo -= 1

	if current_ammo == 0:
		reload_pressed()
	if raycast.is_colliding():
		var obj = raycast.get_collider() #whatever physics body that you are colliding with
		var nrml = raycast.get_collision_normal()
		var pt = raycast.get_collision_point()
		BulletDecalPool.spawn_bullet_decal(pt, nrml, obj)
			
		if obj and obj.has_method("break_stuff"):
			obj.break_stuff()
			
		## for rigidbody enemy
		if obj is RigidBody3D:
			#changing 5 to higher number will increase the force
			obj.apply_impulse(-nrml * 5.0 / obj.mass, pt - obj.global_position)
			if obj.has_method("take_damage"):
				obj.take_damage(self.damage)
		if obj is CharacterBody3D:
			##mishe in has_method ro khali dash
			if obj.has_method("take_damage"):
				obj.take_damage(self.damage)
		last_fire_time = Time.get_ticks_msec()

func calculate_recoil():
	noise.seed = randi()
	noise.fractal_octaves = 4
	noise.frequency = 0.05
	recoil_values.x = abs(noise.get_noise_1d(recoil_amount.x) * recoil_amount.x)
	recoil_values.y = noise.get_noise_1d(recoil_amount.y) * recoil_amount.y
	recoil_values.z = noise.get_noise_1d(recoil_amount.z) * recoil_amount.z
	
## Process
func on_process(delta):
	if trigger_down and auto_fire and (Time.get_ticks_msec() - last_fire_time)  >= max_fire_rate_ms:
		if current_ammo > 0:
			fire_shot()
		else:
			reload_pressed()
