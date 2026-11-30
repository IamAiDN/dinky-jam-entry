extends CharacterBody2D

@onready var animations: AnimatedSprite2D = $AnimatedSprite2D

@export var move_speed: float = 15.0
@export var hop_velocity: float = -180.0
@export var min_move_time: float = 0.1
@export var max_move_time: float = 0.3
@export var min_idle_time: float = 0.1
@export var max_idle_time: float = 0.3

var gravity: float = 1000.0
var move_dir: int = 0 # -1 = left, 0 = idle, 1 = right
var state_timer: float = 0.0
var suck_timer: float = 0.0

func _ready() -> void:
	animations.play("idle")
	_pick_next_state()

func _physics_process(delta: float) -> void:
	if suck_timer > 0.0:
		suck_timer -= delta
		velocity = Vector2.ZERO
		return
	
	scale = scale.lerp(Vector2.ONE, 8.0 * delta)
	
	state_timer -= delta
	if state_timer <= 0.0:
		_pick_next_state()

	if not is_on_floor():
		velocity.y += gravity * delta

	velocity.x = move_dir * move_speed
	if move_dir != 0:
		animations.flip_h = move_dir < 0

	move_and_slide()

func _pick_next_state() -> void:
	var roll := randi() % 4
	if roll == 0:
		move_dir = 0
		state_timer = randf_range(min_idle_time, max_idle_time)
	elif roll == 1:
		move_dir = -1
		state_timer = randf_range(min_move_time, max_move_time)
	else:
		move_dir = 1
		state_timer = randf_range(min_move_time, max_move_time)

	if move_dir != 0 and is_on_floor():
		velocity.y = hop_velocity
