extends CharacterBody2D

@onready var animations: AnimatedSprite2D = $AnimatedSprite2D

var gravity: float = 1000.0

func _ready() -> void:
	animations.play("idle")
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = velocity.y + gravity * delta

	move_and_slide()
