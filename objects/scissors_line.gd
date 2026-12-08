extends Node2D
@export var direction = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var random_offset = randi_range(0,600)
	for i in $Scissors.get_children():
		i.position.x += random_offset
		i.direction = direction
		i.update()
