extends Sprite2D

@export var next_level: PackedScene

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("player") and next_level != null:
		get_tree().call_deferred("change_scene_to_packed", next_level)
