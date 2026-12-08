extends Node2D
var direction: int = 1
func _ready() -> void:
	update()

func _physics_process(_delta: float) -> void:
	position.x = wrapf(position.x + direction * 8, -600, 1800)

func update():
	if direction == -1:
		scale.x = -1
