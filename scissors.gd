extends Node2D
var direction = 1
func _ready() -> void:
	update()
func _physics_process(delta: float) -> void:
	position.x += 8*direction
	if direction == -1:
		if position.x < -600:
			position.x = 1800
	else:
		if position.x > 1800:
			position.x = -600

func update():
	if direction == -1:
		scale.x = -1
