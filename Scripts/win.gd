extends Control

@export var title_scene: PackedScene

var easter_egg_is_winner: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	easter_egg_is_winner = true


func _on_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_packed", title_scene)
