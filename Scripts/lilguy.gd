extends Node2D

@onready var ui_icon: TextureRect = get_parent().get_node("UI Stuff/MainUI/lilguys_freed_counter/TextureRect")
var alt_stream := preload("res://Asset/lilguy_alt_thanks.wav")
var default_stream := preload("res://Asset/lilguy_thanks.wav")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var rect := ui_icon.get_global_rect()
	var screen_centre := rect.position + rect.size * 0.5
	var world_target := get_viewport().get_canvas_transform().affine_inverse() * screen_centre
	var dice_roll: int = randi() % 20
	
	if dice_roll == 5:
		$AudioStreamPlayer2D.stream = alt_stream
	else: 
		$AudioStreamPlayer2D.stream = default_stream
		
	$AudioStreamPlayer2D.play()
		
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "global_position", world_target, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "scale", Vector2(2.0, 2.0), 0.5)
	tween.chain().tween_callback(queue_free)
