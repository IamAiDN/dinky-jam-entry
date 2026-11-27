extends CharacterBody2D

@export var speed: float = 100.0
@export var accel: int = 10
@export var jump_speed: int = -speed * 2
@export var gravity: int = speed * 5
@export var down_gravity_factor: float = 3.0

@onready var animations: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var coyote_timer: Timer = $CoyoteTime

enum State{IDLE, WALKING, JUMP, DOWN}
var current_state: State = State.IDLE


func _physics_process(delta: float) -> void:
	_get_input()
	_update_movement(delta)
	_update_states()
	_update_animtation()
	move_and_slide()
	
func _get_input():
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
		
	var direction = Input.get_axis("move_left", "move_right")
	
	if direction == 0:
		velocity.x = move_toward(velocity.x, 0, accel)
	else:
		velocity.x = move_toward(velocity.x, speed * direction, accel)
	
func _update_movement(delta: float) -> void:
	if (is_on_floor() || coyote_timer.time_left > 0) && jump_buffer_timer.time_left > 0:
		velocity.y = jump_speed
		current_state = State.JUMP
		jump_buffer_timer.stop()
		coyote_timer.stop()
		
	if current_state == State.JUMP:
		velocity.y += gravity * delta
	else:
		velocity.y += gravity * down_gravity_factor * delta
	
func _update_states() -> void:
	match current_state:
		State.IDLE when velocity.x != 0:
			current_state = State.WALKING
			
		State.WALKING:
			if velocity.x == 0:
				current_state = State.IDLE
			if not is_on_floor() && velocity.y > 0:
				current_state = State.DOWN
				coyote_timer.start()
		
		State.JUMP when velocity.y > 0:
			current_state = State.DOWN
		
		State.DOWN when is_on_floor():
			if velocity.x == 0:
				current_state = State.IDLE
			else:
				current_state = State.WALKING

func _update_animtation() -> void:
	if velocity.x != 0:
		animations.scale.x = sign(velocity.x)
		
	match current_state:
		State.IDLE: 
			animations.play("idle")
		State.WALKING:
			animations.play("walking")
		State.JUMP: 
			animations.play("jump_up")
		State.DOWN: 
			animations.play("jump_down")
