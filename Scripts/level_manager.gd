extends Node

@onready var crosshair = $"../../UI Stuff/Crosshair"

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	crosshair.global_position = crosshair.get_global_mouse_position()
