extends Node2D

@export var player: Node2D
@export var queue_index: int = 0 # 0 = auto-assign; 1+ = manual slot
@export var spacing: float = 24.0
@export var y_offset: float = -16.0
@export var follow_smoothness: float = 12.0
@export var stop_deadzone: float = 1.5 # Stops tiny 1px jitter near target
@export var hue_step: float = 0.06 # Noticeable hue shift per follower
@export var brightness_step: float = -0.12 # Slight brightness difference per follower
@export var firing_speed: float = 300.0

var facing_dir: int = -1
var _last_player_x: float
var _resolved_index: int = 1
var _smooth_pos: Vector2
var have_i_been_shot: bool = false
var velocity: Vector2 = Vector2(100, 0)
var shot_elapsed: float = 0.0
var returning: bool = false

@onready var _anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

func _ready() -> void:
	add_to_group("followers")

	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node2D
	if is_instance_valid(player):
		_last_player_x = player.global_position.x

	_resolved_index = _get_queue_index()
	_smooth_pos = global_position.round()
	global_position = _smooth_pos
	_apply_color_variation()

	if _anim != null:
		_anim.play("g_idle")

func _get_queue_index() -> int:
	if queue_index > 0:
		return queue_index
	var followers: Array[Node] = get_tree().get_nodes_in_group("followers")
	var idx: int = followers.find(self)
	return idx + 1 if idx >= 0 else 1

func _apply_color_variation() -> void:
	var slot: int = max(0, _resolved_index - 1)
	var hue: float = fmod(0.75 + float(slot) * hue_step, 1.0)
	var val: float = clampf(1.0 + float(slot) * brightness_step, 0.45, 1.0)
	var tint: Color = Color.from_hsv(hue, 0.65, val)

	modulate = tint
	if _anim != null:
		_anim.modulate = Color.WHITE

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
		
	if have_i_been_shot == true:
		global_position += velocity * delta
		shot_elapsed += delta
		if shot_elapsed >= 1.0:
			_start_return()
		return

	if queue_index <= 0:
		var new_index: int = _get_queue_index()
		if new_index != _resolved_index:
			_resolved_index = new_index
			_apply_color_variation()

	var dx: float = player.global_position.x - _last_player_x
	if abs(dx) > 0.25:
		facing_dir = 1 if dx > 0.0 else -1
	_last_player_x = player.global_position.x

	var behind_dir: int = -facing_dir
	var target_pos: Vector2 = Vector2(
		player.global_position.x + float(behind_dir) * spacing * float(_resolved_index),
		player.global_position.y + y_offset
	)

	if _smooth_pos.distance_to(target_pos) > stop_deadzone:
		var weight: float = 1.0 - exp(-follow_smoothness * delta)
		_smooth_pos = _smooth_pos.lerp(target_pos, weight)

	global_position = _smooth_pos.round()
	
	if returning and _smooth_pos.distance_to(target_pos) < 8.0:
		returning = false
		remove_from_group("now_bullets")
		if is_instance_valid(player):
			player.reclaim_follower(self)

	if _anim != null:
		_anim.flip_h = facing_dir < 0

func _start_return() -> void:
	have_i_been_shot = false
	returning = true
	_smooth_pos = global_position
	add_to_group("followers")
