extends Node2D
var camvelocity = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Rope.position = get_global_mouse_position()
	
	if Input.is_action_just_pressed("up"):
		camvelocity -= 4
	elif Input.is_action_just_pressed("down"):
		camvelocity += 4
	$Camera2D.position.y += camvelocity
	camvelocity = lerp(camvelocity,0.0,0.03)
