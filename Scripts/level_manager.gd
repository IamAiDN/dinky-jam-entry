extends Node

signal lilguys_freed_changed(new_count: int)
signal exit_door_opened

@onready var player = $"../../Player"
@onready var crosshair = $"../../UI Stuff/Crosshair"
@onready var exit_door = $"../../exit_door"
@onready var exit_area = $"../../exit_door/Area2D/CollisionShape2D"

@export var total_lilguys_in_level: int
@export var kill_plane: Node2D

var lilguys_freed_count: int = 0

var exit_opened: bool = false
var alt_door_sprite = preload("res://Asset/door_open.png")
var exit_sound := preload("res://Asset/exit_open.wav")

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	crosshair.visible = false
	player.follower_count_changed.connect(_on_follower_count_changed)
	exit_area.disabled = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	crosshair.global_position = crosshair.get_global_mouse_position()
	
	if player.global_position.y >= kill_plane.global_position.y:
		get_tree().call_deferred("reload_current_scene")
	
func lilguys_freed_from_cages(amount: int = 1) -> void:
	lilguys_freed_count += amount
	lilguys_freed_changed.emit(lilguys_freed_count)
	
	if lilguys_freed_count >= total_lilguys_in_level:
		exit_opened = true
		open_exit()

func open_exit() -> void:
	exit_door.texture = alt_door_sprite
	Sfx.play(exit_sound)
	exit_area.set_deferred("disabled", false)
	exit_door_opened.emit()

func _on_follower_count_changed(count: int) -> void:
	crosshair.visible = count > 0
