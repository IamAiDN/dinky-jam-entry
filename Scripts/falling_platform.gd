extends StaticBody2D

@export var fall_distance: float = 400.0
@export var fall_time: float = 0.8
@export var respawn_delay: float = 2.0

signal platform_dropped
signal platform_reset

var busy: bool = false
var start_position: Vector2
var falling: bool = false
var rumble_id: int = 0

@onready var detector: Area2D = $Detector
@onready var drop_timer: Timer = $Drop_timer
@onready var tile_map_layer: TileMapLayer = $TileMapLayer

func _ready() -> void:
	falling = false
	start_position = position
	detector.body_entered.connect(_on_detector_body_entered)
	drop_timer.timeout.connect(_on_drop_timer_timeout)
	detector.body_exited.connect(_on_detector_body_exited)

func _on_detector_body_entered(body: Node2D) -> void:
	if busy or not body.is_in_group("player"):
		return
	busy = true
	drop_timer.start()
	_rumble()

func _on_drop_timer_timeout() -> void:
	drop_timer.stop()
	falling = true
	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position:y", start_position.y + fall_distance, fall_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	platform_dropped.emit()

	await get_tree().create_timer(respawn_delay).timeout
	queue_free()

func _rumble() -> void:
	rumble_id += 1
	var my_id := rumble_id
	var base_pos := tile_map_layer.position
	var wait := drop_timer.wait_time

	await get_tree().create_timer(wait * 0.5).timeout
	if my_id != rumble_id:
		return

	var shake_time := wait * 0.5
	var elapsed := 0.0
	while elapsed < shake_time:
		if my_id != rumble_id:
			return
		var strength := lerpf(0.5, 3.0, elapsed / shake_time)
		tile_map_layer.position = base_pos + Vector2(
			randf_range(-strength, strength),
			randf_range(-strength, strength)
		)
		await get_tree().create_timer(0.03).timeout
		elapsed += 0.03

	tile_map_layer.position = base_pos

func _on_detector_body_exited(body: Node2D) -> void:
	if falling or not body.is_in_group("player"):
		return
	drop_timer.stop()
	rumble_id += 1
	tile_map_layer.position = Vector2.ZERO
	busy = false
	
func reset() -> void:
	position = start_position
	busy = false
	falling = false
	platform_reset.emit()
