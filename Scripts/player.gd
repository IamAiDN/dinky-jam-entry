extends CharacterBody2D

@export var speed: float = 100.0
@export var accel: int = 10
@export var jump_speed: int = int(-speed * 2)
@export var gravity: int = int(speed * 5)
@export var down_gravity_factor: float = 3.0
@export var suck_speed: float = 100.0
@export var follower_scene: PackedScene
@export var knockback_force: Vector2 = Vector2(120.0, -120.0)

@onready var animations: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_buffer_timer: Timer = $Timers/JumpBufferTimer
@onready var coyote_timer: Timer = $Timers/CoyoteTime
@onready var suck_pivot: Node2D = $SuckPivot
@onready var suck_zone: Area2D = $SuckPivot/SuckArea
@onready var mount_point: Node2D = $SuckPivot/MountPoint
@onready var wind_mask: Polygon2D = $SuckPivot/SuckArea/WindMask
@onready var camera: Camera2D = $Camera2D

signal follower_count_changed(count: int)
signal damaged

enum State { IDLE, WALKING, JUMP, DOWN, DAMAGE }

var current_state: State = State.IDLE
var current_follower_count: int = 0
var followers: Array[Node2D] = []
var facing_dir: float = 1.0
var lives: int = 3
var eat_sound = preload("res://Asset/eaten.wav")
var hurt_sound = preload("res://Asset/hurt.wav")
var fire_sound = preload("res://Asset/fire.wav")

func _ready() -> void:
	lives = 3
	wind_mask.visible = false
	animations.animation_finished.connect(_on_animation_finished)
	follower_count_changed.emit(followers.size())
	_apply_camera_limits()

func _physics_process(delta: float) -> void:
	var is_sucking := Input.is_action_pressed("suck_attack") and current_state != State.DAMAGE
	wind_mask.visible = is_sucking
	
	_get_input()
	_update_movement(delta)
	_update_states()
	_update_animation()
	move_and_slide()

	if is_sucking:
		suck_enemies(delta)

func _get_input() -> void:
	if current_state == State.DAMAGE:
		velocity.x = move_toward(velocity.x, 0.0, 5.0)
		return
		
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
	
	if Input.is_action_just_pressed("fire_attack"):
		if followers.size() <= 0:
			return
		else:
			var current_shot = followers.pop_back()
			follower_count_changed.emit(followers.size())
			current_shot.have_i_been_shot = true
			current_shot.shot_elapsed = 0.0
			current_shot.returning = false
			var arrow = current_shot.get_global_mouse_position() - current_shot.global_position
			var direction = arrow.normalized()
			current_shot.velocity = direction * current_shot.firing_speed
			current_shot.add_to_group("now_bullets")
			Sfx.play(fire_sound)
			current_shot.remove_from_group("followers")
			
	var direction: float = Input.get_axis("move_left", "move_right")

	if direction != 0.0:
		facing_dir = sign(direction)
		velocity.x = move_toward(velocity.x, speed * direction, accel)
	else:
		velocity.x = move_toward(velocity.x, 0.0, accel)

func _update_movement(delta: float) -> void:
	if current_state != State.DAMAGE:
		if (is_on_floor() || coyote_timer.time_left > 0.0) && jump_buffer_timer.time_left > 0.0:
			velocity.y = float(jump_speed)
			current_state = State.JUMP
			jump_buffer_timer.stop()
			coyote_timer.stop()

	if current_state == State.JUMP:
		velocity.y += float(gravity) * delta
	else:
		velocity.y += float(gravity) * down_gravity_factor * delta

func _update_states() -> void:
	if current_state == State.DAMAGE:
		return
		
	match current_state:
		State.IDLE:
			if velocity.x != 0.0:
				current_state = State.WALKING
			elif not is_on_floor() and velocity.y > 0.0:
				current_state = State.DOWN
				coyote_timer.start()

		State.WALKING:
			if velocity.x == 0.0:
				current_state = State.IDLE
			elif not is_on_floor() && velocity.y > 0.0:
				current_state = State.DOWN
				coyote_timer.start()

		State.JUMP when velocity.y > 0.0:
			current_state = State.DOWN

		State.DOWN when is_on_floor():
			if velocity.x == 0.0:
				current_state = State.IDLE
			else:
				current_state = State.WALKING

func _update_animation() -> void:
	if velocity.x != 0.0 and current_state != State.DAMAGE:
		facing_dir = sign(velocity.x)

	animations.scale.x = facing_dir
	if suck_pivot != null:
		suck_pivot.scale.x = facing_dir

	match current_state:
		State.IDLE:
			animations.play("idle")
		State.WALKING:
			animations.play("walking")
		State.JUMP:
			animations.play("jump_up")
		State.DOWN:
			animations.play("jump_down")
		State.DAMAGE:
			animations.play("take_damage")

func _on_animation_finished() -> void:
	if current_state == State.DAMAGE:
		if not is_on_floor() && velocity.y > 0.0:
			current_state = State.DOWN
		elif abs(velocity.x) > 0.0:
			current_state = State.WALKING
		else: 
			current_state = State.IDLE

func suck_enemies(delta: float) -> void:
	for body: Node2D in suck_zone.get_overlapping_bodies():
		if body.is_in_group("enemy"):
			body.suck_timer = 0.25
			body.global_position = body.global_position.move_toward(mount_point.global_position, suck_speed * delta)
			body.scale = body.scale.lerp(Vector2.ZERO, 5.0 * delta)
			if body.global_position.distance_to(mount_point.global_position) <= 15.0:
				$AudioStreamPlayer2D.stream = eat_sound
				$AudioStreamPlayer2D.play()
				generate_followers()
				body.queue_free()

func generate_followers() -> void:
	if follower_scene == null:
		return
		
	var follower: Node2D = follower_scene.instantiate()
	followers.append(follower)
	follower_count_changed.emit(followers.size())
	var spawn_pos := global_position + Vector2(-20.0 * facing_dir, 0.0)
	follower.global_position = spawn_pos
	get_parent().add_child(follower)

func _on_hit_box_area_entered(area: Area2D) -> void:
	if current_state == State.DAMAGE:
		return
		
	var enemy := area.get_parent()
	
	if enemy.is_in_group("enemy"):
		print("suck_timer=", enemy.suck_timer)
	
	if enemy.is_in_group("enemy") and enemy.suck_timer <= 0.0:
		lives -= 1
		Sfx.play(hurt_sound)
		damaged.emit()
		if lives <= 0:
			get_tree().call_deferred("reload_current_scene")
			return
			
		current_state = State.DAMAGE
		var knock_dir = sign(global_position.x - area.global_position.x)
		velocity.x = knock_dir * knockback_force.x
		velocity.y = knockback_force.y

func reclaim_follower(follower: Node2D) -> void:
	if not followers.has(follower):
		followers.append(follower)
		follower_count_changed.emit(followers.size())

func _apply_camera_limits() -> void:
	var ground := get_parent().find_child("Ground", true, false) as TileMapLayer
	if ground == null or ground.tile_set == null:
		return
	var used := ground.get_used_rect()
	var tile := ground.tile_set.tile_size
	var left := ground.to_global(Vector2(used.position) * Vector2(tile))
	var right := ground.to_global(Vector2(used.position + used.size) * Vector2(tile))
	camera.limit_left = int(left.x)
	camera.limit_right = int(right.x)
