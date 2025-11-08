extends WeaponResource

class_name MeleeWeaponResource

@export var max_hit_dist :float = 2.3

@export var miss_sound : AudioStream


func fire_shot() :
	WeaponManager.play_anim(weapon_shoot_anim)
	WeaponManager.queue_anim(weapon_idle_anim)
	
	var raycast = WeaponManager.bullet_raycast
	raycast.target_position = Vector3(0, 0, -abs(max_hit_dist))  
	raycast.force_raycast_update()
	var bullet_target_pos = raycast.global_transform * raycast.target_position
	var raycast_dir = (bullet_target_pos - raycast.global_position).normalized()
	if raycast.is_colliding():
		WeaponManager.play_sound(shoot_sound)
		var obj = raycast.get_collider() #whatever physics body that you are colliding with
		var nrml = raycast.get_collision_normal()
		var pt = raycast.get_collision_point()
		if obj is RigidBody3D:
			#changing 5 to higher number will increase the force
			obj.apply_impulse(-nrml * 5.0 / obj.mass, pt - obj.global_position)
			#region Backstab structure
			
			## backstab
		#if obj.has_method("take_backstab_damage") and raycast_dir.dot(obj.global_basis.z) > 0.4:
			##var blood_splatter = preload("res://system/weapon_manager/knife/blood_splatter.tscn").instantiate()
			##obj.add_sibling(blood_splatter)
			##blood_splatter.global_position = pt
			#obj.take_backstab_damage(self.damage)
		#elif obj.has_method("take_damage"):
		
		if obj.has_method("take_damage"):
			obj.take_damage(self.damage)
		last_fire_time = Time.get_ticks_msec()
	else:
		WeaponManager.play_sound(miss_sound)
