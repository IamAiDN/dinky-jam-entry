extends CanvasLayer

@onready var heart_one: TextureRect = $HeartBox/Heart1
@onready var heart_two: TextureRect = $HeartBox/Heart2
@onready var heart_three: TextureRect = $HeartBox/Heart3
@onready var lil_counter: RichTextLabel = $lilguys_freed_counter/lilcounter
@onready var player = get_tree().get_first_node_in_group("player")
@onready var level_manager = get_parent().get_parent().get_node("Managers/level_manager")

@export var alt_heart: Texture2D

func _ready() -> void:
	if level_manager:
		level_manager.lilguys_freed_changed.connect(_on_lilguys_freed_changed)
		lil_counter.text = str(" - 0 / ", level_manager.total_lilguys_in_level)

func _process(delta: float) -> void:
	if player == null:
		return
		
	var lives: int = player.lives
	
	if lives == 3:
		pass
	elif lives == 2:
		heart_three.texture = alt_heart
	elif lives == 1:
		heart_three.texture = alt_heart
		heart_two.texture = alt_heart

func _on_lilguys_freed_changed(new_count: int) -> void:
	lil_counter.text = str(" - ", new_count, " / ", level_manager.total_lilguys_in_level)
