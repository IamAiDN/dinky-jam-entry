extends CharacterBody2D

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

var coyote_time_activated: bool = false

const JUMP_VELOCITY: float = -320.0
const GRAVITY: float = 900.0
const FALL_GRAVITY_MULTIPLIER: float = 1.35

const MAX_SPEED: float = 140.0
const ACCELERATION: float = 12.0
const FRICTION: float = 14.0

func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")

	if x_input > 0.0:
		anim_sprite.flip_h = false
	elif x_input < 0.0:
		anim_sprite.flip_h = true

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
