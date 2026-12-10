extends Node2D
var chosen_prop

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	chosen_prop = get_children().pick_random()
	for i in get_children():
		if i != chosen_prop:
			i.queue_free()
