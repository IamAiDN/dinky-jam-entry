extends Control

@export var first_level: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_packed", first_level)
