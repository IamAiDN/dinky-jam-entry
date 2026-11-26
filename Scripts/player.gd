extends CharacterBody2D

@export var suck_strength: float = 100.0
@export var follower_scene: PackedScene
@export var follow_spacing: int = 10

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var suck_zone: Area2D = $Suck_Area
@onready var mouth_point: Marker2D = $MouthPoint

var coyote_time_activated: bool = false

const JUMP_VELOCITY: float = -320.0
const GRAVITY: float = 900.0
const FALL_GRAVITY_MULTIPLIER: float = 1.35

const MAX_SPEED: float = 140.0
const ACCELERATION: float = 12.0
const FRICTION: float = 14.0

var is_sucking: bool = false
var collective_count: int = 0

var position_history: Array[Vector2] = []
var followers: Array[Node2D] = []

func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	
	is_sucking = Input.is_action_pressed("suck_attack")
	
	if x_input > 0.0:
		anim_sprite.flip_h = false
		suck_zone.scale.x = 1.0
		mouth_point.position.x = abs(mouth_point.position.x)
	elif x_input < 0.0:
		anim_sprite.flip_h = true
		suck_zone.scale.x = -1.0
		mouth_point.position.x = -abs(mouth_point.position.x)

	var velocity_weight: float = delta * (ACCELERATION if x_input != 0.0 else FRICTION)
	velocity.x = lerp(velocity.x, x_input * MAX_SPEED, velocity_weight)

	if is_on_floor():
		coyote_time_activated = false
		coyote_timer.stop()
	else:
		if coyote_timer.is_stopped() and not coyote_time_activated:
			coyote_timer.start()
			coyote_time_activated = true

		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= 0.5
		if is_on_ceiling() and velocity.y < 0.0:
			velocity.y = 0.0

		var current_gravity: float = GRAVITY * FALL_GRAVITY_MULTIPLIER if velocity.y > 0.0 else GRAVITY
		velocity.y += current_gravity * delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()

	if not jump_buffer_timer.is_stopped() and (not coyote_timer.is_stopped() or is_on_floor()):
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer.stop()
		coyote_timer.stop()
		coyote_time_activated = true

	move_and_slide()
	update_animations(x_input)
	
	if is_sucking:
		for body in suck_zone.get_overlapping_bodies():
			if body.is_in_group("enemy"):
				var direction = (mouth_point.global_position - body.global_position).normalized()
				body.global_position += direction * suck_strength * delta
				
				if body.global_position.distance_to(mouth_point.global_position) < 16.0:
					absorb_enemy(body)
					
	if position_history.is_empty() or global_position.distance_to(position_history[0]) > 1.0:
		position_history.push_front(global_position)
		
		var max_history = (followers.size() + 1) * follow_spacing + 10
		if position_history.size() > max_history:
			position_history.pop_back()
			
	for i in range(followers.size()):
		var target_index = min((i + 1) * follow_spacing, position_history.size() - 1)
		var target_pos = position_history[target_index]
		
		if target_pos.x < followers[i].global_position.x - 0.5:
			followers[i].get_node("Sprite2D").flip_h = true
		elif target_pos.x > followers[i].global_position.x + 0.5:
			followers[i].get_node("Sprite2D").flip_h = false
			
		followers[i].global_position = followers[i].global_position.lerp(target_pos, 20.0 * delta)
		
func update_animations(x_input: float) -> void:
	if not is_on_floor():
		if velocity.y < 0.0:
			anim_sprite.play("jump")
			pass
		else:
			anim_sprite.play("fall")
			pass
	elif abs(x_input) > 0.0:
		anim_sprite.play("walk")
	else:
		anim_sprite.play("idle")

func absorb_enemy(enemy: Node2D) -> void:
	collective_count += 1
	enemy.queue_free()
	
	if follower_scene:
		var new_follower = follower_scene.instantiate()
		new_follower.global_position = global_position
		new_follower.modulate = Color.from_hsv(randf(), 0.4, 1.0)
		get_parent().add_child(new_follower)
		followers.append(new_follower)
