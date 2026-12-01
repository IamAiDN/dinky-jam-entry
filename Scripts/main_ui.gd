extends CanvasLayer

@onready var heart_one: TextureRect = $HeartBox/Heart1
@onready var heart_two: TextureRect = $HeartBox/Heart2
@onready var heart_three: TextureRect = $HeartBox/Heart3
@onready var lil_counter: RichTextLabel = $lilguys_freed_counter/lilcounter
@onready var exit_hint: RichTextLabel = $RichTextLabel
@onready var damage_flash: ColorRect = $ColorRect

@onready var player = get_tree().get_first_node_in_group("player")
@onready var level_manager = get_parent().get_parent().get_node("Managers/level_manager")
@export var alt_heart: Texture2D

var _damage_tween: Tween

func _ready() -> void:
	if level_manager:
		level_manager.lilguys_freed_changed.connect(_on_lilguys_freed_changed)
		level_manager.exit_door_opened.connect(_on_exit_door_opened)
		lil_counter.text = str(" - 0 / ", level_manager.total_lilguys_in_level)
	if player:
		player.damaged.connect(_on_player_damaged)
	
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

func _on_exit_door_opened() -> void:
	exit_hint.visible = true
	exit_hint.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(exit_hint, "modulate:a", 1.0, 0.3)
	tween.tween_interval(2.5)
	tween.tween_property(exit_hint, "modulate:a", 0.0, 0.5)
	tween.tween_callback(exit_hint.hide)

func _on_player_damaged() -> void:
	if _damage_tween and _damage_tween.is_valid():
		_damage_tween.kill()
	damage_flash.modulate.a = 0.45
	_damage_tween = create_tween()
	_damage_tween.tween_property(damage_flash, "modulate:a", 0.0, 0.4)
