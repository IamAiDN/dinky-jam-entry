extends Node

signal lilguys_freed_changed(new_count: int)

@onready var crosshair = $"../../UI Stuff/Crosshair"

var lilguys_freed_count: int = 0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	crosshair.global_position = crosshair.get_global_mouse_position()
	
func lilguys_freed_from_cages(amount: int = 1) -> void:
	lilguys_freed_count += amount
	lilguys_freed_changed.emit(lilguys_freed_count)
