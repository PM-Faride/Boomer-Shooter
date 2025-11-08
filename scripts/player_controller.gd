extends CharacterBody3D

#────────────── HEALTH ──────────────

@export var max_health : float = 100
#@export var testt : Node3D
@export var max_armor : float = 100
var health : float
var armor : int = 0

#────────────── NODE REFERENCES ──────────────

@onready var ray_cast_3d        : RayCast3D        = $Head/Camera3D/BulletRayCast3D
@onready var animated_sprite_2d : AnimatedSprite3D = $CanvasLayer/GunBase/AnimatedSprite3D
@onready var head               : Node3D           = $Head
@onready var camera             : Camera3D         = $Head/Recoil/Camera3D
@onready var health_label       : Label            = $CanvasLayer/PlayerHealth  # create in UI!

# Configurable properties for player
@export var jump_strength: float = 5.0
@export var gravity: float = 9.8
@export var walk_speed: float = 10.0
@export var sprint_speed: float = 4.0
@export var sensitivity: float = 0.004
@export var bob_freq: float = 2.3
@export var bob_amp: float = 0.08
@export var base_fov: float = 75.0
@export var fov_change: float = 0.0
@export var footstep_distance: float = 4.1
@export var audio_players: Array[AudioStreamPlayer] = []  # Footstep pool

# ────────────── FLAGS / STATE ──────────────
var can_shoot        : bool = true
var loading          : bool = false
var can_player_look  : bool = true

# ────────────── MOVEMENT CONSTANTS ──────────────
var speed : float
var   t_bob     = 0.0

# ───── footsteps ─────
signal step
var distance_traveled : float = 0.0
const FOOTSTEP_DISTANCE = 4.1
var can_play          : bool  = true

# ───── misc ─────
var was_on_floor : bool = true
var random_rotation_y : float = 0.002
var random_rotation_x : float = 0.002

#var res : EnemeyResource = load("res://resources/test.tres")
# ────────────── READY ──────────────
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	health = max_health

# ────────────── INPUT (LOOK) ──────────────
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and can_player_look:
		head.rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		var look_limit: float = deg_to_rad(-20 if Global.can_player_move else -60)
		camera.rotation.x = clamp(camera.rotation.x, look_limit, deg_to_rad(60))

			
	## Mouse Capture and Release
	if event.is_action_pressed("shoot"):
		Input.mouse_mode= Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ────────────── MAIN PHYSICS LOOP ──────────────
func _physics_process(delta: float) -> void:
	# Optional loading spin
	if loading:
		global_position += Vector3.ZERO
		head.global_rotation += Vector3(0, 10.0 * delta, 0)
		return

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Sprint-toggle
	speed = sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	
	# Movement vector
	var input_dir : Vector2  = Input.get_vector("left", "right", "up", "down")
	var direction : Vector3  = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if Global.can_player_move:
		if is_on_floor():
			if direction != Vector3.ZERO:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
			else:
				velocity.x = lerp(velocity.x, 0.0, delta * 10.0)
				velocity.z = lerp(velocity.z, 0.0, delta * 10.0)
		else:
			velocity.x = lerp(velocity.x, direction.x * speed, delta * 3.0)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * 3.0)
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_strength
	# Head-bob and FOV kick
	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(t_bob)
	var velocity_clamped = clamp(velocity.length(), 0.5, sprint_speed * 2.0)
	camera.fov = lerp(camera.fov,
					  base_fov + fov_change * velocity_clamped,
					  delta * 8.0)

	# Footstep distance tracking
	if is_on_floor():
		distance_traveled += velocity.length() * delta
		if distance_traveled > FOOTSTEP_DISTANCE:
			emit_signal("step")
			distance_traveled = 0.0
	was_on_floor = is_on_floor()

	# Slide movement
	move_and_slide()

	# RigidBody nudge & random footstep
	for i in get_slide_collision_count():
		var c : KinematicCollision3D = get_slide_collision(i)
		if c.get_collider() is RigidBody3D:
			c.get_collider().apply_central_impulse(Vector3(-1.3, 0, 0))
			if randf() < 0.008 and direction != Vector3.ZERO and audio_players.size() > 0:
				var idx := randi_range(0, audio_players.size() - 1)
				if not audio_players[idx].is_playing():
					audio_players[idx].play()


func _on_animated_sprite_2d_animation_finished() -> void:
	can_shoot = true

# ────────────── HEAD BOB ──────────────
func _headbob(time: float) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * bob_freq) * bob_amp
	pos.x = sin(time * bob_freq / 2.0) * bob_amp
	var low_pos = -bob_amp / 20.0
	if pos.y > -low_pos:
		can_play = true
	if pos.y < -low_pos and can_play:
		can_play = false
		emit_signal("step")
	return pos

# ────────────── HEALTH SYSTEM ──────────────
func apply_damage(amount: int) -> void:
	if health <= 0:
		return
	if armor > 0:
		armor -= amount
		if armor < 0:
			amount = abs(armor)
			health = clamp(health - amount, 0, max_health)
			armor = 0
	else:
		health = clamp(health - amount, 0, max_health)
		
	if health <= 0:
		_die()
		

func _die() -> void:
	can_shoot        = false
	can_player_look  = false
	Global.can_player_move = false
	print("Player Mold!")   # swap for death screen / respawn
	#queue_free()

# ────────────── OPTIONAL LOAD ANIMATION ──────────────
func start_moving() -> void:
	loading = true
