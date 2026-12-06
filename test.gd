extends Node2D
var camvelocity = 0.0
# Called when the node enters the scene tree for the first time.
var boxvel: Vector2
var boxprev: Vector2
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	$Rope.position = get_global_mouse_position()

	if Input.is_action_just_pressed("up"):
		camvelocity -= 4
	elif Input.is_action_just_pressed("down"):
		camvelocity += 4
	$Camera2D.position.y += camvelocity
	camvelocity = lerp(camvelocity,0.0,0.03)
	boxvel = $RopeAnchor.position - boxprev
	if $Rope.get_contact_points():
		if boxvel.length_squared() > 2500:
			$Ow.play()
	boxprev = $RopeAnchor.position
func check() -> void:
	print("H")
