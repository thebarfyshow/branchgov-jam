extends Node2D
@export var direction = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var random_offset = randi_range(0,600)
	for i in $Scissors.get_children():
		i.position.x += random_offset
		i.direction = direction
		i.update()
		i.modulate = [
			Color(1.0, 0.629, 0.629, 1.0),
			Color(1.0, 0.986, 0.629, 1.0),
			Color(0.629, 1.0, 0.67, 1.0),
			Color(0.629, 0.957, 1.0, 1.0),
			Color(0.632, 0.629, 1.0, 1.0),
			Color(0.954, 0.629, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 1.0)
		].pick_random()
