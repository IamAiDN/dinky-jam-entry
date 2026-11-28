extends Node2D

@export var lil_guy: PackedScene

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("now_bullets"):
		var saved_guy = lil_guy.instantiate()
		saved_guy.global_position = global_position
		get_parent().add_child(saved_guy)
		area.get_parent().queue_free()
		self.queue_free()
