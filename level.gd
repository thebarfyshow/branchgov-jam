extends Node2D
var camvelocity = 0.0
# Called when the node enters the scene tree for the first time.
var box_vel: Vector2
var box_prev: Vector2
var box_sound_cooldown := 0
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if box_sound_cooldown > 0:
		box_sound_cooldown -= 1
	$Player/Rope.position = get_global_mouse_position()

	if Input.is_action_just_pressed("up"):
		camvelocity -= 8
	elif Input.is_action_just_pressed("down"):
		camvelocity += 8
		
	camvelocity = lerp(camvelocity,0.0,0.06)
	$Camera2D.position.y += camvelocity
	
	$Camera2D.position.y = clamp($Camera2D.position.y,-INF,360.0)
	if $Camera2D.position.y == 360:
		if camvelocity > 0.0:
			camvelocity = 0.0
	
func _process(delta: float) -> void:
	box_vel = $Player/Box.position - box_prev
	if box_sound_cooldown == 0:
		if $Player/Rope.get_contact_points():
			if box_vel.length_squared() > 1000:
				$Player/Box/Hit.stream = [preload("res://sounds/box/hit1.wav"),preload("res://sounds/box/hit2.wav")].pick_random()
				$Player/Box/Hit.pitch_scale = randf_range(0.8,1.4)
				$Player/Box/Hit.play()
				box_sound_cooldown = 20
	box_prev = $Player/Box.position
func check() -> void:
	print("H")
