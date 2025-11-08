extends WeaponResource 

class_name ProjectileWeaponResource

@export var projectile : PackedScene
@export var projectile_relative_velocity : Vector3 = Vector3(0, 0, -15)
@export var projectile_relative_spawn_pos : Vector3 = Vector3(0, 0, -3)
@export var projectile_relative_spawn_rotation : Vector3 = Vector3.ZERO

func fire_shot():
	WeaponManager.play_anim(weapon_shoot_anim)
	WeaponManager.play_sound(shoot_sound)
	WeaponManager.queue_anim(weapon_idle_anim)
	
	# here we will use raycast to check if the in front of player is a safe place to throw
	var raycast = WeaponManager.bullet_raycast
	raycast.target_position =  projectile_relative_spawn_pos
	raycast.force_raycast_update()
	
	var rel_spawn_pos = projectile_relative_spawn_pos

	if raycast.is_colliding():
		#make sure it wont spawn in walls
		# it will return the raycast point related to the collison point
		#the aim is so that the spawn pos does not pass th e  collision point
		rel_spawn_pos = raycast.global_transform.affine_inverse() * raycast.get_collision_point()
		
		rel_spawn_pos = rel_spawn_pos.limit_length(rel_spawn_pos.length() - 0.5)
	
	var rocket = projectile.instantiate()
	WeaponManager.player.add_sibling(rocket)
	
	rocket.global_transform = raycast.global_transform * Transform3D(
		Basis.from_euler(projectile_relative_spawn_rotation), rel_spawn_pos)
	rocket.linear_velocity = WeaponManager.player.velocity + raycast.global_transform.basis * projectile_relative_velocity

	last_fire_time = Time.get_ticks_msec()
