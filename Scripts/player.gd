extends CharacterBody2D

@export var speed: float = 100.0
@export var accel: int = 10
@export var jump_speed: int = int(-speed * 2)
@export var gravity: int = int(speed * 5)
@export var down_gravity_factor: float = 3.0
@export var suck_speed: float = 100.0
@export var follower_scene: PackedScene

@onready var animations: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_buffer_timer: Timer = $Timers/JumpBufferTimer
@onready var coyote_timer: Timer = $Timers/CoyoteTime
@onready var suck_pivot: Node2D = $SuckPivot
@onready var suck_zone: Area2D = $SuckPivot/SuckArea
@onready var mount_point: Node2D = $SuckPivot/MountPoint

enum State { IDLE, WALKING, JUMP, DOWN }

var current_state: State = State.IDLE
var current_follower_count: int = 0
var followers: Array[Node2D] = []
var facing_dir: float = 1.0

func _physics_process(delta: float) -> void:
	_get_input()
	_update_movement(delta)
	_update_states()
	_update_animation()
	move_and_slide()

	if Input.is_action_pressed("suck_attack"):
		suck_enemies(delta)

func _get_input() -> void:
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
	
	if Input.is_action_just_pressed("fire_attack"):
		if followers.size() <= 0:
			print("Uh oh out of ammo")
		else:
			print("Player is firing")
			var current_shot = followers.pop_back()
			current_shot.have_i_been_shot = true
			var arrow = current_shot.get_global_mouse_position() - current_shot.global_position
			var direction = arrow.normalized()
			current_shot.velocity = direction * current_shot.firing_speed
			print(current_shot.firing_speed)
			print(current_shot.velocity)
			#current_shot.global_position = current_shot.get_global_mouse_position()
			print("Current folower count: ", followers.size(), " + " , "Current shot: ", current_shot)
		
	var direction: float = Input.get_axis("move_left", "move_right")

	if direction != 0.0:
		facing_dir = sign(direction)
		velocity.x = move_toward(velocity.x, speed * direction, accel)
	else:
		velocity.x = move_toward(velocity.x, 0.0, accel)

func _update_movement(delta: float) -> void:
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
	match current_state:
		State.IDLE when velocity.x != 0.0:
			current_state = State.WALKING

		State.WALKING:
			if velocity.x == 0.0:
				current_state = State.IDLE
			if not is_on_floor() && velocity.y > 0.0:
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
	if velocity.x != 0.0:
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

func suck_enemies(delta: float) -> void:
	for body: Node2D in suck_zone.get_overlapping_bodies():
		if body.is_in_group("enemy"):
			body.global_position = body.global_position.move_toward(mount_point.global_position, suck_speed * delta)
			body.scale = body.scale.lerp(Vector2.ZERO, 1.0 * delta)
			if body.global_position.distance_to(mount_point.global_position) <= 15.0:
				generate_followers()
				body.queue_free()

func generate_followers() -> void:
	if follower_scene == null:
		return
		
	var follower: Node2D = follower_scene.instantiate()
	followers.append(follower)
	get_parent().add_child(follower)
	var behind_offset: Vector2 = Vector2(-20.0 * facing_dir, 0.0)
	follower.global_position = global_position + behind_offset
	print("Current Length of followers array is: ", followers.size())
