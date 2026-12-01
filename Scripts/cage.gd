extends Node2D

@export var lil_guy: PackedScene

@onready var level_manager = get_parent().get_node("Managers/level_manager")

var brek_sound:= preload("res://Asset/break.wav")

func _on_area_2d_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion() or area.get_parent().is_queued_for_deletion():
		return
		
	if area.get_parent().is_in_group("now_bullets"):
		Sfx.play(brek_sound)
		_spawn_break_pop()
		level_manager.lilguys_freed_from_cages()
		var saved_guy = lil_guy.instantiate()
		saved_guy.global_position = global_position
		get_parent().add_child(saved_guy)
		area.get_parent().queue_free()
		self.queue_free()

func _spawn_break_pop() -> void:
	var pop: Sprite2D = Sprite2D.new()
	pop.texture = $Sprite2D.texture
	get_parent().add_child(pop)
	pop.global_position = global_position
	pop.rotation = randf_range(-0.25, 0.25)
	
	var tween := pop.create_tween().set_parallel(true)
	tween.tween_property(pop, "scale", Vector2(2.0, 2.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(pop, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(pop.queue_free)
